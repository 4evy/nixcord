#!/usr/bin/env -S uv run --python 3.14 --script
# /// script
# requires-python = "==3.14.*"
# dependencies = ["msgspec==0.23.0", "python-rapidjson==1.26"]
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
from collections.abc import Collection, Iterable, Iterator, Mapping, Sequence
from enum import IntEnum, auto
from heapq import nsmallest
from itertools import batched, chain
from operator import attrgetter
from pathlib import Path
from textwrap import TextWrapper
from typing import Literal, NamedTuple, TypedDict, get_args

import msgspec
import rapidjson

HEADLINE_WIDTH = 72
REVISION_LENGTH = 12
NAME_LIMIT = 3
BODY = TextWrapper(
    width=80,
    initial_indent="- ",
    subsequent_indent="  ",
    break_long_words=False,
    break_on_hyphens=False,
)
GOOFCORD = "GoofCord Darwin dependencies"
CLIENTS = {
    "pkgs/equicord/default.nix": "Equicord",
    "pkgs/vencord/default.nix": "Vencord",
    "pkgs/goofcord/default.nix": GOOFCORD,
    "pkgs/sunbird/default.nix": "Sunbird",
}
CATALOGS = {
    "pkgs/moonlight/catalog.json": "Moonlight",
    "pkgs/sunbird/plugins/catalog.json": "Sunbird",
}
METADATA_LABELS = {
    "deprecated": "Deprecations",
    "migrations": "Migrations",
    "parse-rules": "Parse rules",
    "shared": "Shared plugin options",
    "equicord": "Equicord options",
    "vencord": "Vencord options",
}
HASH_LABELS = {
    "hash": "source hash",
    "bunDepsHash": "Bun dependency hash",
    "cargoHash": "Cargo dependency hash",
}
PATCH_TOOLS = "pkgs/discord/patching/default.nix"
PATCHER = "pkgs/discord/phoenix/patcher.json"
PHOENIX_PLATFORMS = {
    "aarch64-darwin": "macOS ARM64",
    "aarch64-linux": "Linux ARM64",
    "x86_64-linux": "Linux x86-64",
}
HASH_ASSIGNMENT = re.compile(r'(?<![\w-])([\w-]+)\s*=\s*"(sha256-[^"\n]+)";')
BUN_PARSE_MODE = rapidjson.PM_COMMENTS | rapidjson.PM_TRAILING_COMMAS

type Entries = dict[str, object]
type DiscordKind = Literal["discord", "phoenix-patched"]


class Arguments(argparse.Namespace):
    kind: Literal["plugins"] | DiscordKind
    paths: list[str]


class Change(NamedTuple):
    path: str
    old: str | None
    new: str | None


class Message(TypedDict):
    headline: str
    body: str


class Category(IntEnum):
    PACKAGE = auto()
    CONFIGURATION = auto()
    DEPENDENCIES = auto()
    OTHER = auto()


class Summary(NamedTuple):
    category: Category
    subject: str
    lines: list[str]
    client: str | None = None


class Delta(NamedTuple):
    added: set[str]
    removed: set[str]
    changed: set[str]


class Catalog(TypedDict):
    version: str
    plugins: Entries


class Patcher(TypedDict):
    rev: str


class Download(TypedDict, total=False):
    url: str
    hash: str


class Source(Download, total=False):
    version: str
    distro: Download
    modules: Entries


def changes(paths: Sequence[str]) -> Iterator[Change]:
    """Expand pathspecs once, including additions not yet in the index."""

    def names(*args: str) -> list[str]:
        data = subprocess.check_output(["git", *args, "-z", "--", *paths])
        # Preserve even CR and LF in Git's NUL-delimited paths
        fields = data.decode().split("\0")
        fields.pop()
        return fields

    tracked = names("diff", "--name-status", "--no-renames", "HEAD")
    statuses = {path: status for status, path in batched(tracked, 2, strict=True)}
    for path in names("ls-files", "--others", "--exclude-standard"):
        statuses[path] = "M" if path in statuses else "A"
    for path, status in sorted(statuses.items()):
        old = (
            None
            if status == "A"
            else subprocess.check_output(
                ["git", "show", f"HEAD:{path}"], encoding="utf-8"
            )
        )
        new = None if status == "D" else Path(path).read_text(encoding="utf-8")
        yield Change(path, old, new)


def assignment(source: str, name: str) -> str | None:
    match = re.search(rf'\b{re.escape(name)}\s*=\s*"([^"\n]+)";', source)
    return match[1] if match else None


def join_names(names: Sequence[str]) -> str:
    if len(names) < 2:
        return "".join(names)
    return ", ".join(names[:-1]) + " and " + names[-1]


def names_hint(names: Collection[str]) -> str:
    shown = ", ".join(nsmallest(NAME_LIMIT, names))
    remaining = len(names) - NAME_LIMIT
    return shown + (f", and {remaining} more" if remaining > 0 else "")


def delta(left: Mapping[str, object], right: Mapping[str, object]) -> Delta:
    return Delta(
        right.keys() - left.keys(),
        left.keys() - right.keys(),
        {key for key in left if key in right and left[key] != right[key]},
    )


def describe_entries(changes: Delta, noun: str) -> str:
    parts = []
    for verb, names in zip(("add", "remove", "update"), changes, strict=True):
        if names:
            plural = "entries" if noun == "entry" else noun + "s"
            parts.append(
                f"{verb} {len(names)} {noun if len(names) == 1 else plural} "
                f"({names_hint(names)})"
            )
    return "; ".join(parts) or "reformat entries"


def grouped_entries(data: Entries) -> Entries:
    """Keep migration/parse-rule records intact instead of counting sections."""
    entries: Entries = {}
    for group, records in data.items():
        if isinstance(records, dict):
            entries.update((f"{group}/{key}", value) for key, value in records.items())
        elif isinstance(records, list):
            for record in records:
                key = record.get("from", record) if isinstance(record, dict) else record
                if not isinstance(key, str):
                    key = json.dumps(key, sort_keys=True, separators=(",", ":"))
                entries[f"{group}/{key}"] = record
        else:
            entries[f"{group}/{group}"] = records
    return entries


def message(scope: str, subject: str, lines: Iterable[str] = ()) -> Message:
    return {
        "headline": f"{scope}: {' '.join(subject.splitlines())}",
        "body": "\n".join(map(BODY.fill, lines)),
    }


def date_summary(left: Entries, right: Entries, changes: Delta) -> Summary | None:
    if changes.added or changes.removed or not changes.changed:
        return None
    dates: defaultdict[tuple[str, str], list[str]] = defaultdict(list)
    for key in changes.changed:
        match left[key], right[key]:
            case {"date": str(old), **before}, {"date": str(new), **after} if (
                before == after
            ):
                dates[old, new].append(key)
            case _:
                return None
    count = len(changes.changed)
    return Summary(
        Category.CONFIGURATION,
        f"refresh {count} deprecation date{'s' if count != 1 else ''}",
        [
            f"Deprecation dates: {old} -> {new} ({names_hint(names)})"
            for (old, new), names in sorted(dates.items())
        ],
    )


def metadata_summary(path: str, old: str, new: str) -> Summary:
    stem = Path(path).stem
    label = METADATA_LABELS.get(stem, path)
    left = msgspec.json.decode(old, type=Entries)
    right = msgspec.json.decode(new, type=Entries)
    grouped = stem in {"deprecated", "migrations", "parse-rules"}
    if grouped:
        left, right = grouped_entries(left), grouped_entries(right)
    changes = delta(left, right)
    if stem == "deprecated" and (summary := date_summary(left, right, changes)):
        return summary
    detail = describe_entries(changes, "entry" if grouped else "plugin")
    name = (
        label
        if label.startswith(("Equicord", "Vencord"))
        else label[0].lower() + label[1:]
    )
    return Summary(Category.CONFIGURATION, f"refresh {name}", [f"{label}: {detail}"])


def object_entries(value: object, field: str) -> Entries:
    if not isinstance(value, dict):
        raise msgspec.ValidationError(f"expected a JSON object for {field}")
    return value


def lock_entries(content: str) -> tuple[Entries, Entries]:
    data = rapidjson.loads(content, parse_mode=BUN_PARSE_MODE, allow_nan=False)
    settings = object_entries(data, "Bun lockfile")
    packages = object_entries(settings.pop("packages", {}), "packages")
    if "" in packages:
        packages["(root)"] = packages.pop("")
    return settings, packages


def lock_summary(old: str, new: str) -> Summary:
    subject = "refresh Bun lockfile"
    try:
        left, old_packages = lock_entries(old)
        right, new_packages = lock_entries(new)
    except ValueError, RecursionError:
        return Summary(
            Category.DEPENDENCIES, subject, ["Bun lockfile: update contents"]
        )
    changes = delta(old_packages, new_packages)
    if (
        len(changes.removed) == 1
        and not changes.added
        and not changes.changed
        and left == right
    ):
        (removed,) = changes.removed
        removal = f"remove {removed} from Bun lockfile"
        if len(f"plugins: {removal}") <= HEADLINE_WIDTH:
            return Summary(
                Category.DEPENDENCIES, removal, [f"Bun lockfile: remove {removed}"]
            )
    lines = []
    if any(changes):
        lines.append("Bun lockfile: " + describe_entries(changes, "package"))
    settings = sorted(chain.from_iterable(delta(left, right)))
    if settings:
        lines.append(f"Bun lockfile: update settings ({join_names(settings)})")
    return Summary(
        Category.DEPENDENCIES, subject, lines or ["Bun lockfile: reformat entries"]
    )


def hash_summary(old: str, new: str) -> list[str] | None:
    left, right = dict(HASH_ASSIGNMENT.findall(old)), dict(HASH_ASSIGNMENT.findall(new))
    names = sorted(chain.from_iterable(delta(left, right)))
    if not names or HASH_ASSIGNMENT.sub("HASH", old) != HASH_ASSIGNMENT.sub(
        "HASH", new
    ):
        return None
    return names


def package_summary(label: str, old: str, new: str) -> Summary:
    old_version, new_version = assignment(old, "version"), assignment(new, "version")
    if old_version and new_version and old_version != new_version:
        return Summary(
            Category.PACKAGE,
            f"update {label}",
            [f"{label}: {old_version} -> {new_version}"],
            label,
        )
    old_rev, new_rev = assignment(old, "rev"), assignment(new, "rev")
    if old_rev and new_rev and old_rev != new_rev:
        return Summary(
            Category.PACKAGE,
            f"update {label}",
            [
                f"{label}: revision {old_rev[:REVISION_LENGTH]} -> {new_rev[:REVISION_LENGTH]}"
            ],
            label,
        )
    hashes = hash_summary(old, new)
    if not hashes:
        return Summary(
            Category.DEPENDENCIES,
            f"refresh {label} package definition",
            [f"{label}: refresh package definition"],
        )
    if label == GOOFCORD:
        return Summary(
            Category.DEPENDENCIES,
            "refresh GoofCord Darwin dependency hashes",
            [f"GoofCord Darwin dependency hashes: {join_names(hashes)}"],
        )
    labels = [HASH_LABELS.get(name, name) for name in hashes]
    subject = f"refresh {label} " + (
        labels[0] if len(labels) == 1 else "source and dependency hashes"
    )
    return Summary(
        Category.DEPENDENCIES, subject, [f"{label}: refresh {join_names(labels)}"]
    )


def manifest_summary(old: str, new: str) -> Summary:
    left = msgspec.json.decode(old, type=Entries)
    right = msgspec.json.decode(new, type=Entries)
    lines = []
    for field, label in (
        ("dependencies", "Dependencies"),
        ("devDependencies", "Development dependencies"),
    ):
        present_changed = (field in left) != (field in right)
        before = object_entries(left.pop(field, {}), field)
        after = object_entries(right.pop(field, {}), field)
        if present_changed or before != after:
            lines.append(
                f"{label}: " + describe_entries(delta(before, after), "requirement")
            )
    if left != right:
        lines.append("Package manifest: update workspace settings")
    return Summary(
        Category.DEPENDENCIES,
        "refresh workspace dependencies",
        lines or ["Package manifest: reformat entries"],
    )


def plugin_summary(path: str, old: str | None, new: str | None) -> Summary:
    if old is None or new is None:
        action = "add" if new is not None else "remove"
        return Summary(
            Category.OTHER, f"{action} {path}", [f"{action.capitalize()} {path}"]
        )
    if path in CLIENTS:
        return package_summary(CLIENTS[path], old, new)
    if path.startswith("modules/plugins/") and path.endswith(".json"):
        return metadata_summary(path, old, new)
    if path.endswith("bun.lock"):
        return lock_summary(old, new)
    if path == "package.json":
        return manifest_summary(old, new)
    if path in ("pkgs/generate-options/node-modules.nix", "docs/site.nix"):
        label = "Generator" if path.startswith("pkgs/") else "Docs"
        hashes = hash_summary(old, new)
        if hashes:
            return Summary(
                Category.DEPENDENCIES,
                f"refresh {label.lower()} dependency hashes",
                [f"{label} dependency hashes: {join_names(hashes)}"],
            )
        return Summary(
            Category.DEPENDENCIES,
            f"refresh {label.lower()} package definition",
            [f"{label}: refresh package definition"],
        )
    if path in CATALOGS:
        name = CATALOGS[path]
        left = msgspec.json.decode(old, type=Catalog)
        right = msgspec.json.decode(new, type=Catalog)
        version = right["version"]
        detail = describe_entries(delta(left["plugins"], right["plugins"]), "plugin")
        subject = f"refresh {name} plugin catalog v{version}"
        if left["version"] != version:
            subject = f"update {name} plugin catalog to v{version}"
            detail = f"v{left['version']} -> v{version}; {detail}"
        return Summary(Category.CONFIGURATION, subject, [f"{name} catalog: {detail}"])
    if path == "pkgs/sunbird/phoenix-sources.json":
        before = msgspec.json.decode(old, type=Entries)
        after = msgspec.json.decode(new, type=Entries)
        detail = describe_entries(delta(before, after), "host")
        return Summary(
            Category.CONFIGURATION,
            "refresh Sunbird's Discord Phoenix hosts",
            [f"Sunbird: {detail}"],
        )
    if path == "pkgs/sunbird/runtime-version":
        return Summary(
            Category.CONFIGURATION,
            "refresh Sunbird runtime version",
            [f"Sunbird runtime: {old.strip()} -> {new.strip()}"],
        )
    return Summary(Category.OTHER, f"update {path}", [f"Update {path}"])


def plugin_message(files: Iterable[Change]) -> Message:
    summaries: list[Summary] = []
    for path, old, new in files:
        try:
            summaries.append(plugin_summary(path, old, new))
        except (msgspec.DecodeError, RecursionError) as error:
            raise ValueError(f"{path}: {error}") from error
    if not summaries:
        return message("plugins", "no changes")
    summaries.sort(key=attrgetter("category"))
    clients = sorted(summary.client for summary in summaries if summary.client)
    if clients:
        subject = "update " + join_names(clients)
    elif len(summaries) == 1:
        subject = summaries[0].subject
    else:
        categories = {summary.category for summary in summaries}
        subject = "refresh " + join_names(
            [
                label
                for category, label in (
                    (Category.CONFIGURATION, "plugin configuration"),
                    (Category.DEPENDENCIES, "dependencies"),
                    (Category.OTHER, "generated files"),
                )
                if category in categories
            ]
        )
    if len(f"plugins: {subject}") > HEADLINE_WIDTH:
        subject = "refresh " + ("client packages" if clients else "workflow outputs")
    if len(summaries) == 1 and subject.startswith(("remove ", "add ")):
        return message("plugins", subject)
    return message("plugins", subject, chain.from_iterable(s.lines for s in summaries))


def channel_names(channel: str, phoenix: bool) -> tuple[str, str]:
    if phoenix:
        if channel in PHOENIX_PLATFORMS:
            return f"{PHOENIX_PLATFORMS[channel]} Phoenix", "Phoenix"
        system, _, release = channel.rpartition("-")
        if not system:
            return f"{channel} Phoenix", "Phoenix"
        platform = PHOENIX_PLATFORMS.get(system, system)
        release = release.upper() if release == "ptb" else release.capitalize()
        return f"{platform} Phoenix {release}", f"Phoenix {release}"
    platform, _, release = channel.partition("-")
    platform = {"linux": "Linux", "osx": "macOS"}.get(platform, platform)
    release = release.upper() if release == "ptb" else release.capitalize()
    return f"{platform} {release}", release


def channel_details(left: Source, right: Source) -> tuple[str, str | None]:
    details = []
    version = None
    if "version" in left and "version" in right and left["version"] != right["version"]:
        version = right["version"]
        details.append(f"{left['version']} -> {version}")
    else:
        old_download = left.get("distro", left)
        new_download = right.get("distro", right)
        if old_download.get("url") != new_download.get("url"):
            details.append("refresh download URL")
        if old_download.get("hash") != new_download.get("hash"):
            details.append("refresh download hash")
    modules = delta(left.get("modules", {}), right.get("modules", {}))
    for verb, names in zip(("add", "remove", "refresh"), modules, strict=True):
        if names:
            detail = (
                f"{verb} {len(names)} module source{'s' if len(names) != 1 else ''}"
            )
            if len(names) <= NAME_LIMIT:
                detail += f" ({join_names(sorted(names))})"
            details.append(detail)
    return "; ".join(details) or "refresh source metadata", version


def patcher_summary(before: str | None, after: str | None) -> tuple[str, str]:
    if before is None or after is None:
        action = "add" if after is not None else "remove"
        return f"{action} Phoenix patcher", f"{action.capitalize()} Phoenix patcher"
    old_rev = msgspec.json.decode(before, type=Patcher)["rev"]
    new_rev = msgspec.json.decode(after, type=Patcher)["rev"]
    detail = (
        f"revision {old_rev[:REVISION_LENGTH]} -> {new_rev[:REVISION_LENGTH]}"
        if old_rev != new_rev
        else "refresh source pin"
    )
    return "refresh Phoenix patcher", f"Phoenix patcher: {detail}"


def discord_message(kind: DiscordKind, files: Iterable[Change]) -> Message:
    lines: list[str] = []
    versions: list[tuple[str, str]] = []
    channels: list[tuple[str, str]] = []
    tools_subject = patcher_subject = None
    for path, before, after in files:
        if path == PATCH_TOOLS:
            if after is None:
                tools_subject = "remove Discord patch tools"
                lines.append("Remove Discord patch tools")
            else:
                tools_subject = "refresh patch tool dependencies"
                hashes = hash_summary(before or "", after)
                lines.append(
                    "Discord patch tools: refresh "
                    + ("Bun dependency hash" if hashes else "package definition")
                )
            continue
        try:
            if path == PATCHER:
                patcher_subject, line = patcher_summary(before, after)
                lines.append(line)
                continue
            # Compare entire records, including fields the summary doesn't name
            old = (
                msgspec.json.decode(before, type=dict[str, Entries])
                if before is not None
                else {}
            )
            new = (
                msgspec.json.decode(after, type=dict[str, Entries])
                if after is not None
                else {}
            )
            previous_count = len(channels)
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
                detail, version = channel_details(
                    msgspec.convert(left, type=Source),
                    msgspec.convert(right, type=Source),
                )
                if version is not None:
                    versions.append((label, version))
                lines.append(f"{label}: {detail}")
            if len(channels) == previous_count:
                lines.append("Reformat Discord source metadata")
        except (msgspec.DecodeError, RecursionError) as error:
            raise ValueError(f"{path}: {error}") from error
    if not lines:
        return message(kind, "no changes")
    if len(versions) == 1:
        subject = f"update {versions[0][0]} to {versions[0][1]}"
    elif len(channels) == 1:
        subject = f"refresh {channels[0][0]} sources"
    elif channels:
        releases = sorted({release for _, release in channels}, key=str.lower)
        subject = (
            ("update " if versions else "refresh ") + join_names(releases) + " sources"
        )
    else:
        subject = patcher_subject or tools_subject or "reformat source metadata"
    if len(f"{kind}: {subject}") > HEADLINE_WIDTH:
        subject = "refresh channel sources"
    return message(kind, subject, lines)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, suggest_on_error=True)
    parser.add_argument("kind", choices=("plugins", *get_args(DiscordKind.__value__)))
    parser.add_argument("paths", nargs="+")
    args = parser.parse_args(namespace=Arguments())
    files = changes(args.paths)
    try:
        result = (
            plugin_message(files)
            if args.kind == "plugins"
            else discord_message(args.kind, files)
        )
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        parser.error(str(error))
    print(json.dumps(result))


if __name__ == "__main__":
    main()
