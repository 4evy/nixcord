//! Settings pages built with the SDK's `settings::Spec` instead of a derive

use serde_json::Value;
use syn::punctuated::Punctuated;
use syn::visit::{self, Visit};
use syn::{
    Expr, ExprCall, ExprStruct, File, Ident, Item, ItemFn, Local, Macro,
    Member, Pat, Stmt, Token,
};

use super::{Kind, Setting, Settings, literal};

fn field<'a>(spec: &'a ExprStruct, name: &str) -> Option<&'a Expr> {
    spec.fields.iter().find_map(|f| match &f.member {
        Member::Named(id) if id == name => Some(&f.expr),
        _ => None,
    })
}

fn unwrapped(expr: &Expr) -> &Expr {
    match expr {
        Expr::MethodCall(m) if m.method == "to_owned" || m.method == "into" => {
            unwrapped(&m.receiver)
        }
        Expr::Call(c) if callee(c).is_some_and(|id| id == "Some") => {
            unwrapped(&c.args[0])
        }
        Expr::If(i) => match i.then_branch.stmts.last() {
            Some(Stmt::Expr(value, None)) => unwrapped(value),
            _ => expr,
        },
        _ => expr,
    }
}

fn callee(call: &ExprCall) -> Option<&Ident> {
    let Expr::Path(p) = &*call.func else {
        return None;
    };
    Some(&p.path.segments.last()?.ident)
}

fn string(expr: &Expr) -> Option<String> {
    let Value::String(s) = literal(unwrapped(expr))? else {
        return None;
    };
    Some(s)
}

fn rows(expr: &Expr) -> impl Iterator<Item = &syn::ExprTuple> {
    let elements = match expr {
        Expr::Array(a) => Some(&a.elems),
        _ => None,
    };
    elements.into_iter().flatten().filter_map(|row| match row {
        Expr::Tuple(t) => Some(t),
        _ => None,
    })
}

struct Specs<'a> {
    file: &'a File,
    settings: &'a mut Settings,
    switches: Vec<(String, String)>,
}

impl Specs<'_> {
    fn spec(&mut self, spec: &ExprStruct) -> Option<()> {
        let Expr::Call(call) = field(spec, "kind")? else {
            return None;
        };
        let arg = call.args.first()?;
        let name = callee(call)?;
        let (kind, default) = if name == "Switch" || name == "Select" {
            let Expr::Struct(options) = arg else {
                return None;
            };
            // A dynamic select can include local files, not just presets
            let kind = if name == "Switch" {
                Kind::Bool
            } else {
                Kind::Str
            };
            (kind, literal(unwrapped(field(options, "default")?)))
        } else if name == "Text" || name == "Multiline" {
            let default = match arg {
                Expr::Call(c) if callee(c)? == "new" => {
                    Some(Value::String(String::new()))
                }
                _ => literal(unwrapped(arg)),
            };
            (Kind::Str, default)
        } else if name == "Number" {
            (Kind::Number, literal(arg))
        } else {
            // No buttons, secrets or unknown kinds
            return None;
        };
        let key = unwrapped(field(spec, "key")?);
        let description = field(spec, "description").and_then(string);
        let key = match key {
            // Font slots and notification switches come from tuple tables
            Expr::Path(p) if p.path.is_ident("key") => {
                for (key, title) in &self.switches {
                    self.settings.insert(
                        key.clone(),
                        Setting {
                            kind: kind.clone(),
                            default: default.clone(),
                            description: description
                                .as_ref()
                                .unwrap_or(title)
                                .clone(),
                        },
                    );
                }
                return Some(());
            }
            Expr::Path(p) => {
                self.file.items.iter().find_map(|item| match item {
                    Item::Const(c) if p.path.is_ident(&c.ident) => {
                        string(&c.expr)
                    }
                    _ => None,
                })?
            }
            _ => string(key)?,
        };
        let description =
            description.or_else(|| string(field(spec, "title")?))?;
        // Some plugins also derive a reader for their hand-written page
        self.settings.entry(key).or_insert(Setting {
            kind,
            description,
            default,
        });
        Some(())
    }

    // keyword-notify wraps a switch and a select (first option by default)
    fn helper(&mut self, call: &ExprCall) -> Option<()> {
        let args = &call.args;
        let key = string(args.first()?)?;
        let description = string(args.get(2)?).or_else(|| string(&args[1]))?;
        let name = callee(call)?;
        let (kind, default) = if name == "switch" {
            (Kind::Bool, literal(args.get(3)?))
        } else if name == "select" {
            let Expr::Reference(options) = args.get(3)? else {
                return None;
            };
            let values: Vec<_> = rows(&options.expr)
                .map(|row| string(row.elems.first()?))
                .collect::<Option<_>>()?;
            let default = values.first()?.clone().into();
            (Kind::Enum { values }, Some(default))
        } else {
            return None;
        };
        self.settings.insert(
            key,
            Setting {
                kind,
                description,
                default,
            },
        );
        Some(())
    }

    // syn leaves vec! contents opaque until asked to parse the list
    fn specs(&mut self, mac: &Macro) {
        let Ok(items) = mac
            .parse_body_with(Punctuated::<Expr, Token![,]>::parse_terminated)
        else {
            return;
        };
        for item in items {
            if let Expr::Call(call) = &item {
                self.helper(call);
            }
            self.visit_expr(&item);
        }
    }

    fn table(&mut self, expr: &Expr) {
        self.switches = rows(expr)
            .filter_map(|row| {
                Some((string(row.elems.first()?)?, string(row.elems.last()?)?))
            })
            .collect();
    }
}

impl Visit<'_> for Specs<'_> {
    fn visit_item_fn(&mut self, func: &ItemFn) {
        if func.sig.ident != "define_phone" {
            visit::visit_item_fn(self, func);
        }
    }

    fn visit_expr_struct(&mut self, spec: &ExprStruct) {
        if spec.path.segments.last().is_some_and(|s| s.ident == "Spec") {
            self.spec(spec);
        } else {
            visit::visit_expr_struct(self, spec);
        }
    }

    fn visit_local(&mut self, local: &Local) {
        if let (Pat::Ident(id), Some(init)) = (&local.pat, &local.init) {
            match &*init.expr {
                Expr::Macro(m)
                    if id.ident == "specs" && m.mac.path.is_ident("vec") =>
                {
                    self.specs(&m.mac)
                }
                expr if id.ident == "switches" => self.table(expr),
                _ => {}
            }
        }
        visit::visit_local(self, local);
    }
}

pub(super) fn extract(file: &File, settings: &mut Settings) {
    let mut specs = Specs {
        file,
        settings,
        switches: Vec::new(),
    };
    for item in &file.items {
        if let Item::Const(c) = item {
            if c.ident == "SLOTS" {
                specs.table(&c.expr);
            }
        }
    }
    specs.visit_file(file);
}
