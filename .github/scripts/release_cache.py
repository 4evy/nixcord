"""Access the mutable Nix binary cache release."""

import subprocess
from collections.abc import Iterable
from email import policy
from email.message import Message
from email.parser import HeaderParser
from pathlib import Path
from typing import Final, TypedDict

import msgspec

TAG: Final = "nix-cache"
ROOT: Final = "nix-cache-info"
SUFFIX: Final = ".nar.zst"
STORE_HASH: Final = r"[0-9abcdfghijklmnpqrsvwxyz]{32}"
CACHE_OPTIONS: Final = "?compression=zstd&compression-level=3"
UPLOADED_MANIFEST: Final = "uploaded.json"


class Release(TypedDict):
    id: int
    prerelease: bool
    draft: bool
    immutable: bool


class Asset(TypedDict):
    id: int
    name: str
    state: str
    size: int
    created_at: str


type Assets = dict[str, Asset]


def narinfo(cache: Path, name: str) -> Message:
    with (cache / name).open() as file:
        return HeaderParser(policy=policy.compat32).parse(file)


def flatten(
    cache: Path, directory: Path, archive: str, info: str, fields: Message
) -> None:
    url = fields["URL"]
    if not isinstance(url, str) or not url:
        raise ValueError(f"Missing archive URL in {info}")
    relative = Path(url)
    if relative.is_absolute() or ".." in relative.parts:
        raise ValueError(f"Invalid archive URL in {info}: {url}")
    (directory / archive).hardlink_to(cache / relative)
    # GitHub release assets use a flat namespace; URL is not signed
    fields.replace_header("URL", archive)
    (directory / info).write_text(fields.as_string(maxheaderlen=0).rstrip("\n") + "\n")


def release(repo: str) -> Assets | None:
    result = subprocess.run(
        ["gh", "api", f"repos/{repo}/releases/tags/{TAG}"],
        check=False,
        capture_output=True,
        text=True,
    )
    if result.returncode:
        match msgspec.json.decode(result.stdout or "{}"):
            case {"status": "404"}:
                return None
        result.check_returncode()
    data = msgspec.json.decode(result.stdout, type=Release)
    if not data["prerelease"] or data["draft"] or data["immutable"]:
        raise ValueError(f"Expected a mutable prerelease at {TAG}")
    assets = msgspec.json.decode(
        subprocess.check_output(
            [
                "gh",
                "api",
                "--paginate",
                "--slurp",
                f"repos/{repo}/releases/{data['id']}/assets?per_page=100",
            ]
        ),
        type=list[list[Asset]],
    )
    return {asset["name"]: asset for page in assets for asset in page}


def uploaded(assets: Assets, name: str) -> bool:
    asset = assets.get(name)
    return asset is not None and asset["state"] == "uploaded" and asset["size"] > 0


def upload(repo: str, files: Iterable[Path]) -> None:
    paths = list(files)
    if paths:
        subprocess.run(
            ["gh", "release", "upload", TAG, "--repo", repo, *paths], check=True
        )


def remove(repo: str, assets: Assets, name: str) -> None:
    if asset := assets.get(name):
        url = f"repos/{repo}/releases/assets/{asset['id']}"
        subprocess.run(["gh", "api", "--method", "DELETE", url], check=True)


def main_head(repo: str) -> str:
    return subprocess.check_output(
        ["gh", "api", f"repos/{repo}/git/ref/heads/main", "--jq", ".object.sha"],
        text=True,
    ).strip()
