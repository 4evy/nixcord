//! Read Sunbird's SDK declarations without building or running plugin code

mod manual;

use std::collections::BTreeMap;
use std::env;
use std::path::Path;

use anyhow::{Context, Result, ensure};
use fs_err as fs;
use serde::Serialize;
use serde_json::Value;
use syn::punctuated::Punctuated;
use syn::{Attribute, Expr, Ident, Item, Lit, Meta, Token, Type, UnOp};

#[derive(Clone, Serialize)]
#[serde(tag = "type", rename_all = "lowercase")]
enum Kind {
    Bool,
    Number,
    Str,
    Enum { values: Vec<String> },
}

#[derive(Serialize)]
struct Setting {
    #[serde(flatten)]
    kind: Kind,
    description: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    default: Option<Value>,
}

type Settings = BTreeMap<String, Setting>;

fn literal(expr: &Expr) -> Option<Value> {
    match expr {
        Expr::Lit(expr) => Some(match &expr.lit {
            Lit::Str(s) => s.value().into(),
            Lit::Bool(b) => b.value.into(),
            Lit::Float(f) => f.base10_parse::<f64>().ok()?.into(),
            Lit::Int(i) => i.base10_parse::<i64>().ok()?.into(),
            _ => return None,
        }),
        Expr::Unary(unary) if matches!(unary.op, UnOp::Neg(_)) => {
            let Expr::Lit(inner) = &*unary.expr else {
                return None;
            };
            Some(match &inner.lit {
                Lit::Float(f) => (-f.base10_parse::<f64>().ok()?).into(),
                Lit::Int(i) => {
                    let text = format!("-{}", i.base10_digits());
                    text.parse::<i64>().ok()?.into()
                }
                _ => return None,
            })
        }
        _ => None,
    }
}

fn is_numeric_type(ty: &Ident) -> bool {
    matches!(
        ty.to_string().as_str(),
        "f32"
            | "f64"
            | "i8"
            | "i16"
            | "i32"
            | "i64"
            | "i128"
            | "isize"
            | "u8"
            | "u16"
            | "u32"
            | "u64"
            | "u128"
            | "usize"
    )
}

fn arguments(attrs: &[Attribute], name: &str) -> syn::Result<Vec<Meta>> {
    let mut args = Vec::new();
    for attr in attrs.iter().filter(|a| a.path().is_ident(name)) {
        args.extend(attr.parse_args_with(
            Punctuated::<Meta, Token![,]>::parse_terminated,
        )?);
    }
    Ok(args)
}

fn derives(attrs: &[Attribute], name: &str) -> syn::Result<bool> {
    Ok(arguments(attrs, "derive")?
        .iter()
        .any(|arg| arg.path().segments.last().is_some_and(|s| s.ident == name)))
}

fn argument<'a>(args: &'a [Meta], name: &str) -> Option<&'a Expr> {
    args.iter().find_map(|arg| match arg {
        Meta::NameValue(pair) if pair.path.is_ident(name) => Some(&pair.value),
        _ => None,
    })
}

fn text(args: &[Meta], name: &str) -> Option<String> {
    let Value::String(s) = literal(argument(args, name)?)? else {
        return None;
    };
    Some(s)
}

fn choice(
    items: &[Item],
    ty: &Ident,
    default: &Expr,
) -> Result<(Kind, Option<Value>)> {
    let variant_name = match default {
        Expr::Path(p) => p.path.segments.last().map(|s| &s.ident),
        _ => None,
    };
    let mut values = Vec::new();
    let mut selected = None;
    for item in items {
        let Item::Enum(item) = item else { continue };
        if item.ident != *ty || !derives(&item.attrs, "Choice")? {
            continue;
        }
        for variant in &item.variants {
            let args = arguments(&variant.attrs, "choice")?;
            let value = text(&args, "value").context("missing choice value")?;
            if variant_name == Some(&variant.ident) {
                selected = Some(Value::String(value.clone()));
            }
            values.push(value);
        }
    }
    // Custom choice implementations may provide a changing set of values
    Ok(if values.is_empty() {
        (Kind::Str, None)
    } else {
        (Kind::Enum { values }, selected)
    })
}

fn extract(source: &str) -> Result<Settings> {
    let file = syn::parse_file(source)?;
    let mut settings = Settings::new();
    for item in &file.items {
        let Item::Struct(item) = item else { continue };
        if !derives(&item.attrs, "Settings")? {
            continue;
        }
        for field in &item.fields {
            if !field.attrs.iter().any(|a| a.path().is_ident("setting")) {
                continue;
            }
            let args = arguments(&field.attrs, "setting")?;
            if args.iter().any(|arg| arg.path().is_ident("secret")) {
                continue;
            }
            let key = text(&args, "key").context("missing setting key")?;
            let description = text(&args, "description")
                .or_else(|| text(&args, "title"))
                .context("missing setting title")?;
            let default = argument(&args, "default")
                .context("missing setting default")?;
            let Type::Path(path) = &field.ty else {
                continue;
            };
            let ty = &path.path.segments.last().unwrap().ident;
            let (kind, default) = if ty == "bool" {
                (Kind::Bool, literal(default))
            } else if ty == "String" {
                (Kind::Str, literal(default))
            } else if is_numeric_type(ty) {
                (Kind::Number, literal(default))
            } else {
                choice(&file.items, ty, default)?
            };
            settings.insert(
                key,
                Setting {
                    kind,
                    description,
                    default,
                },
            );
        }
    }
    if source.contains("Spec") {
        manual::extract(&file, &mut settings);
    }
    Ok(settings)
}

fn main() -> Result<()> {
    let mut args = env::args_os().skip(1);
    let [Some(catalog), Some(site), Some(registry), None] =
        std::array::from_fn(|_| args.next())
    else {
        anyhow::bail!(
            "usage: sunbird-schema CATALOG SITE_PLUGINS REGISTRY_PLUGINS"
        )
    };
    let catalog: Value = serde_json::from_slice(&fs::read(catalog)?)?;
    let plugins = catalog["plugins"]
        .as_object()
        .context("missing catalog plugins")?;
    ensure!(
        Path::new(&site).is_dir(),
        "missing tagged site's plugins directory"
    );
    let mut schema = BTreeMap::new();
    for (name, plugin) in plugins {
        if plugin["format"] != "wasm" {
            continue;
        }
        let root = if plugin.get("registry").is_some() {
            &registry
        } else {
            &site
        };
        let path = Path::new(root).join(name).join("src/lib.rs");
        let source = match fs::read_to_string(path) {
            Ok(source) => source,
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => {
                eprintln!(
                    "{name}: no matching Rust source; leaving settings freeform"
                );
                continue;
            }
            Err(e) => return Err(e.into()),
        };
        let settings = extract(&source)
            .with_context(|| format!("reading settings for {name}"))?;
        if !settings.is_empty() {
            schema.insert(name, settings);
        }
    }
    ensure!(!schema.is_empty(), "no Sunbird settings found");
    println!("{}", serde_json::to_string_pretty(&schema)?);
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn extracts_derived_primitives_negatives_and_skips_unannotated() {
        let src = r#"
            #[derive(Choice)]
            enum Mode {
                #[choice(value = "fast")]
                Fast,
                #[choice(value = "slow")]
                Slow,
            }

            #[derive(Settings)]
            struct Config {
                #[setting(key = "enabled", title = "Enable", default = true)]
                enabled: bool,
                #[setting(key = "offset", description = "Pixel offset", default = -12)]
                offset: i32,
                #[setting(key = "gain", title = "Gain", default = -0.5)]
                gain: f64,
                #[setting(key = "mode", title = "Mode", default = Mode::Fast)]
                mode: Mode,
                #[setting(key = "token", title = "Token", default = "", secret)]
                token: String,
                internal_cache: u64,
            }
        "#;
        let settings = extract(src).unwrap();
        assert_eq!(settings.len(), 4);
        assert_eq!(settings["enabled"].default, Some(Value::Bool(true)));
        assert!(matches!(settings["offset"].kind, Kind::Number));
        assert_eq!(settings["offset"].default, Some(Value::from(-12)));
        assert!(matches!(settings["gain"].kind, Kind::Number));
        assert_eq!(settings["gain"].default, Some(Value::from(-0.5)));
        assert!(matches!(
            settings["mode"].kind,
            Kind::Enum { ref values } if values == &["fast", "slow"]
        ));
        assert_eq!(
            settings["mode"].default,
            Some(Value::String("fast".to_owned()))
        );
    }

    #[test]
    fn manual_specs_handle_empty_some_and_scope_switches() {
        let src = r#"
            fn first() {
                let switches = [("a", "Alpha")];
                let specs = vec![
                    Spec {
                        key: key,
                        title: Some(),
                        kind: Kind::Switch(SwitchOptions { default: true }),
                    },
                    Spec {
                        key: "neg",
                        title: "Negative",
                        kind: Kind::Number(-3),
                    },
                ];
            }

            fn second() {
                let specs = vec![
                    Spec {
                        key: key,
                        title: "Should not inherit first's switches",
                        kind: Kind::Switch(SwitchOptions { default: false }),
                    },
                ];
            }
        "#;
        let settings = extract(src).unwrap();
        assert_eq!(settings.len(), 2);
        assert!(settings.contains_key("a"));
        assert_eq!(settings["neg"].default, Some(Value::from(-3)));
    }
}
