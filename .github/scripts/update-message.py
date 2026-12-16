#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = []
# ///

"""Describe the final workflow payload using short subjects and concrete details.

Lead with package/channel updates, then summarize supporting changes. Name small
changes; count large ones. Never infer an upstream rationale from generated data.
"""

import argparse
import json
import re
import subprocess
from collections import defaultdict
from itertools import chain
from pathlib import Path
from textwrap import TextWrapper

CLIENTS = {
    "equicord": "Equicord",
    "vencord": "Vencord",
    "goofcord": "GoofCord",
    "sunbird": "Sunbird",
}


def before(path):
    entry = subprocess.check_output(
        ["git", "ls-tree", "HEAD", "--", path],
        stderr=subprocess.PIPE,
        text=True,
    )
    if not entry:
        return None
    return subprocess.check_output(
        ["git", "show", f"HEAD:{path}"],
        stderr=subprocess.PIPE,
        text=True,
    )


def assignment(source, name):
    match = re.search(rf'\b{re.escape(name)}\s*=\s*"([^"\n]+)";', source)
    return match[1] if match else None


def join_names(names):
    names = list(names)
    if len(names) < 2:
        return "".join(names)
    return ", ".join(names[:-1]) + " and " + names[-1]


def names_hint(names):
    names = sorted(names)
    shown = ", ".join(names[:3])
    return shown + (f", and {len(names) - 3} more" if len(names) > 3 else "")


def delta(left, right):
    return (
        sorted(right.keys() - left.keys()),
        sorted(left.keys() - right.keys()),
        sorted(key for key in left.keys() & right.keys() if left[key] != right[key]),
    )


def describe_entries(left, right, noun):
    parts = []
    for verb, names in zip(
        ("add", "remove", "update"), delta(left, right), strict=True
    ):
        if names:
            plural = "entries" if noun == "entry" else noun + "s"
            parts.append(
                f"{verb} {len(names)} {noun if len(names) == 1 else plural} "
                f"({names_hint(names)})"
            )
    return "; ".join(parts) or "reformat entries"


def grouped_entries(data):
    """Keep migration/parse-rule records intact instead of counting sections."""
    entries = {}
    for group, records in data.items():
        if isinstance(records, dict):
            items = records.items()
        elif isinstance(records, list):
            items = (
                (
                    record.get("from", record) if isinstance(record, dict) else record,
                    record,
                )
                for record in records
            )
        else:
            items = [(group, records)]
        for key, value in items:
            if not isinstance(key, str):
                key = json.dumps(key, sort_keys=True, separators=(",", ":"))
            entries[f"{group}/{key}"] = value
    return entries


def message(scope, subject, lines):
    # Wrap prose for terminal readers without splitting paths, IDs, or versions
    wrapper = TextWrapper(
        width=80,
        initial_indent="- ",
        subsequent_indent="  ",
        break_long_words=False,
        break_on_hyphens=False,
    )
    body = "\n".join(map(wrapper.fill, lines))
    return {"headline": f"{scope}: {subject}", "body": body}


def metadata_summary(path, old, new):
    label = {
        "deprecated": "Deprecations",
        "migrations": "Migrations",
        "parse-rules": "Parse rules",
        "shared": "Shared plugin options",
        "equicord": "Equicord options",
        "vencord": "Vencord options",
    }.get(Path(path).stem, path)
    left, right = json.loads(old), json.loads(new)
    grouped = Path(path).stem in {"deprecated", "migrations", "parse-rules"}
    if grouped:
        left, right = grouped_entries(left), grouped_entries(right)
    added, removed, changed = delta(left, right)
    if (
        Path(path).stem == "deprecated"
        and changed
        and not added
        and not removed
        and all(
            isinstance(left[key], dict)
            and isinstance(right[key], dict)
            and left[key].get("date") != right[key].get("date")
            and {k: v for k, v in left[key].items() if k != "date"}
            == {k: v for k, v in right[key].items() if k != "date"}
            for key in changed
        )
    ):
        count = len(changed)
        subject = f"refresh {count} deprecation date{'s' if count != 1 else ''}"
        lines = []
        dates = defaultdict(list)
        for key in changed:
            dates[str(left[key].get("date")), str(right[key].get("date"))].append(key)
        for (old_date, new_date), names in sorted(dates.items()):
            lines.append(
                f"Deprecation dates: {old_date} -> {new_date} ({names_hint(names)})"
            )
        return subject, lines
    noun = "entry" if grouped else "plugin"
    detail = describe_entries(left, right, noun)
    subject = f"refresh {label[0].lower() + label[1:]}"
    if label.startswith(("Equicord", "Vencord")):
        subject = f"refresh {label}"
    return subject, [f"{label}: {detail}"]


def lock_summary(old, new):
    try:
        left, right = (
            json.loads(
                subprocess.check_output(
                    [
                        "bun",
                        "--eval",
                        "process.stdout.write(JSON.stringify(Bun.JSONC.parse(await Bun.stdin.text())))",
                    ],
                    input=content,
                    text=True,
                )
            )
            for content in (old, new)
        )
    except (json.JSONDecodeError, subprocess.CalledProcessError):
        return "refresh Bun lockfile", ["Bun lockfile: update contents"]
    # Bun records packages separately from workspace manifests
    old_packages, new_packages = (
        {path or "(root)": entry for path, entry in data.pop("packages", {}).items()}
        for data in (left, right)
    )
    added, removed, changed = delta(old_packages, new_packages)
    if len(removed) == 1 and not added and not changed and left == right:
        subject = f"remove {removed[0]} from Bun lockfile"
        if len(f"plugins: {subject}") <= 72:
            return subject, [f"Bun lockfile: remove {removed[0]}"]
    lines = []
    if added or removed or changed:
        lines.append(
            "Bun lockfile: " + describe_entries(old_packages, new_packages, "package")
        )
    settings = sorted(
        k for k in left.keys() | right.keys() if left.get(k) != right.get(k)
    )
    if settings:
        lines.append(f"Bun lockfile: update settings ({join_names(settings)})")
    return "refresh Bun lockfile", lines or ["Bun lockfile: reformat entries"]


def hash_summary(old, new):
    pattern = re.compile(r'([\w-]+)\s*=\s*"(sha256-[^"\n]+)";')
    left, right = dict(pattern.findall(old)), dict(pattern.findall(new))
    names = sorted(chain.from_iterable(delta(left, right)))
    if not names or pattern.sub("HASH", old) != pattern.sub("HASH", new):
        return None
    return names


def package_summary(client, old, new):
    label = CLIENTS[client] + (" Darwin dependencies" if client == "goofcord" else "")
    old_version, new_version = assignment(old, "version"), assignment(new, "version")
    old_rev, new_rev = assignment(old, "rev"), assignment(new, "rev")
    if old_version and new_version and old_version != new_version:
        return (
            "package",
            f"update {label}",
            [f"{label}: {old_version} -> {new_version}"],
        )
    if old_rev and new_rev and old_rev != new_rev:
        return (
            "package",
            f"update {label}",
            [f"{label}: revision {old_rev[:12]} -> {new_rev[:12]}"],
        )
    hashes = hash_summary(old, new)
    if not hashes:
        return (
            "dependencies",
            f"refresh {label} package definition",
            [f"{label}: refresh package definition"],
        )
    if client == "goofcord":
        return (
            "dependencies",
            "refresh GoofCord Darwin dependency hashes",
            [f"GoofCord Darwin dependency hashes: {join_names(hashes)}"],
        )
    fields = {
        "hash": "source hash",
        "bunDepsHash": "Bun dependency hash",
        "cargoHash": "Cargo dependency hash",
    }
    labels = [fields.get(name, name) for name in hashes]
    subject = f"refresh {label} " + (
        labels[0] if len(labels) == 1 else "source and dependency hashes"
    )
    return "dependencies", subject, [f"{label}: refresh {join_names(labels)}"]


def plugin_message(paths):
    summaries, clients = [], []
    for path in paths:
        old = before(path)
        new = Path(path).read_text() if Path(path).is_file() else None
        if old is None or new is None:
            action = "add" if new is not None else "remove"
            summaries.append(
                ("other", f"{action} {path}", [f"{action.capitalize()} {path}"])
            )
            continue
        client = next(
            (name for name in CLIENTS if path == f"pkgs/{name}/default.nix"), None
        )
        if client:
            category, subject, lines = package_summary(client, old, new)
            if category == "package":
                clients.append(
                    CLIENTS[client]
                    + (" Darwin dependencies" if client == "goofcord" else "")
                )
            summaries.append((category, subject, lines))
        elif path.startswith("modules/plugins/") and path.endswith(".json"):
            subject, lines = metadata_summary(path, old, new)
            summaries.append(("configuration", subject, lines))
        elif path.endswith("bun.lock"):
            subject, lines = lock_summary(old, new)
            summaries.append(("dependencies", subject, lines))
        elif path == "package.json":
            left, right = json.loads(old), json.loads(new)
            lines = []
            for field, label in (
                ("dependencies", "Dependencies"),
                ("devDependencies", "Development dependencies"),
            ):
                old_requirements = left.pop(field, None)
                new_requirements = right.pop(field, None)
                if old_requirements != new_requirements:
                    lines.append(
                        f"{label}: "
                        + describe_entries(
                            old_requirements or {},
                            new_requirements or {},
                            "requirement",
                        )
                    )
            if left != right:
                lines.append("Package manifest: update workspace settings")
            summaries.append(
                (
                    "dependencies",
                    "refresh workspace dependencies",
                    lines or ["Package manifest: reformat entries"],
                )
            )
        elif path in ("pkgs/generate-options/node-modules.nix", "docs/site.nix"):
            label = "Generator" if path.startswith("pkgs/") else "Docs"
            hashes = hash_summary(old, new)
            subject = (
                f"refresh {label.lower()} dependency hashes"
                if hashes
                else f"refresh {label.lower()} package definition"
            )
            summaries.append(
                (
                    "dependencies",
                    subject,
                    [
                        f"{label} dependency hashes: {join_names(hashes)}"
                        if hashes
                        else f"{label}: refresh package definition"
                    ],
                )
            )
        elif path in ("pkgs/moonlight/catalog.json", "pkgs/sunbird/plugins/catalog.json"):
            name = "Moonlight" if path.startswith("pkgs/moonlight/") else "Sunbird"
            left, right = json.loads(old), json.loads(new)
            version = right["version"]
            detail = describe_entries(left["plugins"], right["plugins"], "plugin")
            subject = f"refresh {name} plugin catalog v{version}"
            if left["version"] != version:
                subject = f"update {name} plugin catalog to v{version}"
                detail = f"v{left['version']} -> v{version}; {detail}"
            summaries.append(("configuration", subject, [f"{name} catalog: {detail}"]))
        elif path == "pkgs/sunbird/phoenix-sources.json":
            left, right = json.loads(old), json.loads(new)
            subject = "refresh Sunbird's Discord Phoenix hosts"
            detail = describe_entries(left, right, "host")
            summaries.append(("configuration", subject, [f"Sunbird: {detail}"]))
        elif path == "pkgs/sunbird/runtime-version":
            subject = "refresh Sunbird runtime version"
            detail = f"Sunbird runtime: {old.strip()} -> {new.strip()}"
            summaries.append(("configuration", subject, [detail]))
        else:
            summaries.append(("other", f"update {path}", [f"Update {path}"]))
    summaries.sort(
        key=lambda summary: {
            "package": 0,
            "configuration": 1,
            "dependencies": 2,
            "other": 3,
        }[summary[0]]
    )
    if clients:
        subject = "update " + join_names(sorted(clients))
    elif len(summaries) == 1:
        subject = summaries[0][1]
    else:
        categories = {summary[0] for summary in summaries}
        subject = "refresh " + join_names(
            label
            for category, label in (
                ("configuration", "plugin configuration"),
                ("dependencies", "dependencies"),
                ("other", "generated files"),
            )
            if category in categories
        )
    if len(f"plugins: {subject}") > 72:
        subject = "refresh " + ("client packages" if clients else "workflow outputs")
    lines = [line for _, _, details in summaries for line in details]
    if len(summaries) == 1 and (subject.startswith(("remove ", "add "))):
        lines = []
    return message("plugins", subject, lines)


def channel_names(channel, phoenix):
    if phoenix:
        system, _, release = channel.rpartition("-")
        platforms = {
            "aarch64-darwin": "macOS ARM64",
            "aarch64-linux": "Linux ARM64",
            "x86_64-linux": "Linux x86-64",
        }
        if channel in platforms:
            return f"{platforms[channel]} Phoenix", "Phoenix"
        platform = platforms[system]
        release = release.upper() if release == "ptb" else release.capitalize()
        return f"{platform} Phoenix {release}", f"Phoenix {release}"
    platform, _, release = channel.partition("-")
    platform = {"linux": "Linux", "osx": "macOS"}.get(platform, platform)
    release = release.upper() if release == "ptb" else release.capitalize()
    return f"{platform} {release}", release


def discord_message(kind, paths):
    lines, versions, channels = [], [], []
    patch_tools_changed = False
    patcher_changed = False
    for path in paths:
        if path == "pkgs/discord/patching/default.nix":
            patch_tools_changed = True
            hashes = hash_summary(before(path) or "", Path(path).read_text())
            lines.append(
                "Discord patch tools: refresh "
                + ("Bun dependency hash" if hashes else "package definition")
            )
            continue
        if path == "pkgs/discord/phoenix/patcher.json":
            patcher_changed = True
            left, right = json.loads(before(path)), json.loads(Path(path).read_text())
            if left["rev"] != right["rev"]:
                lines.append(
                    f"Phoenix patcher: revision {left['rev'][:12]} -> {right['rev'][:12]}"
                )
            else:
                lines.append("Phoenix patcher: refresh source pin")
            continue
        old = json.loads(before(path) or "{}")
        new = json.loads(Path(path).read_text()) if Path(path).is_file() else {}
        for channel in sorted(old.keys() | new.keys()):
            left, right = old.get(channel), new.get(channel)
            if left == right:
                continue
            label, release = channel_names(channel, "/phoenix/" in path)
            channels.append((label, release))
            if left is None or right is None:
                lines.append(
                    f"{label}: {'add' if right is not None else 'remove'} source"
                )
                continue
            details = []
            if left.get("version") != right.get("version"):
                versions.append((label, right.get("version")))
                details.append(f"{left.get('version')} -> {right.get('version')}")
            else:
                old_download, new_download = left.get("distro", left), right.get("distro", right)
                for key, name in (("url", "URL"), ("hash", "hash")):
                    if old_download.get(key) != new_download.get(key):
                        details.append(f"refresh download {name}")
            old_modules, new_modules = left.get("modules", {}), right.get("modules", {})
            for verb, names in zip(
                ("add", "remove", "refresh"),
                delta(old_modules, new_modules),
                strict=True,
            ):
                if names:
                    detail = f"{verb} {len(names)} module source{'s' if len(names) != 1 else ''}"
                    if len(names) <= 3:
                        detail += f" ({join_names(names)})"
                    details.append(detail)
            lines.append(f"{label}: {'; '.join(details) or 'refresh source metadata'}")
        if old == new:
            lines.append("Reformat Discord source metadata")
    if len(versions) == 1:
        subject = f"update {versions[0][0]} to {versions[0][1]}"
    elif len(channels) == 1:
        subject = f"refresh {channels[0][0]} sources"
    elif channels:
        releases = sorted({release for _, release in channels}, key=str.lower)
        subject = ("update " if versions else "refresh ") + join_names(releases) + " sources"
    elif patcher_changed:
        subject = "refresh Phoenix patcher"
    elif patch_tools_changed:
        subject = "refresh patch tool dependencies"
    else:
        subject = "reformat source metadata"
    if len(f"{kind}: {subject}") > 72:
        subject = "refresh channel sources"
    return message(kind, subject, lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=("plugins", "discord", "phoenix-patched"))
    parser.add_argument("paths", nargs="+")
    args = parser.parse_args()
    # Resolve pathspecs through Git so directory inputs describe only changed
    # files, including additions and deletions, rather than the directory itself
    paths = set()
    for command in (
        ["git", "diff", "--name-only", "--no-renames", "-z", "HEAD", "--"],
        ["git", "ls-files", "--others", "--exclude-standard", "-z", "--"],
    ):
        paths.update(
            path
            for path in subprocess.check_output(command + args.paths, text=True).split(
                "\0"
            )
            if path
        )
    if not paths:
        print(json.dumps({"headline": f"{args.kind}: no changes", "body": ""}))
        return
    result = (
        plugin_message(sorted(paths))
        if args.kind == "plugins"
        else discord_message(args.kind, sorted(paths))
    )
    print(json.dumps(result))


if __name__ == "__main__":
    main()
