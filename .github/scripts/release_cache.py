"""Access the mutable Nix binary cache release."""

import json
import subprocess
from email import policy
from email.parser import HeaderParser

TAG = "nix-cache"
ROOT = "nix-cache-info"
SUFFIX = ".nar.zst"


def narinfo(cache, name):
    return HeaderParser(policy=policy.compat32).parsestr((cache / name).read_text())


def flatten(cache, directory, archive, info, fields):
    (directory / archive).hardlink_to(cache / fields["URL"])
    # GitHub release assets use a flat namespace; URL is not signed
    fields.replace_header("URL", archive)
    (directory / info).write_text(fields.as_string(maxheaderlen=0).rstrip("\n") + "\n")


def release(repo):
    result = subprocess.run(
        ["gh", "api", f"repos/{repo}/releases/tags/{TAG}"],
        check=False,
        capture_output=True,
        text=True,
    )
    data = json.loads(result.stdout or "{}")
    if result.returncode and data.get("status") == "404":
        return None
    result.check_returncode()
    if not data["prerelease"] or data["draft"] or data["immutable"]:
        raise ValueError(f"Expected a mutable prerelease at {TAG}")
    assets = json.loads(
        subprocess.check_output(
            [
                "gh",
                "api",
                "--paginate",
                "--slurp",
                f"repos/{repo}/releases/{data['id']}/assets?per_page=100",
            ]
        )
    )
    return {asset["name"]: asset for page in assets for asset in page}


def uploaded(assets, name):
    asset = assets.get(name)
    return asset and asset["state"] == "uploaded" and asset["size"] > 0


def upload(repo, files):
    files = list(files)
    if files:
        subprocess.run(
            ["gh", "release", "upload", TAG, "--repo", repo, *files], check=True
        )


def remove(repo, assets, name):
    if asset := assets.get(name):
        url = f"repos/{repo}/releases/assets/{asset['id']}"
        subprocess.run(["gh", "api", "--method", "DELETE", url], check=True)


def main_head(repo):
    return subprocess.check_output(
        ["gh", "api", f"repos/{repo}/git/ref/heads/main", "--jq", ".object.sha"],
        text=True,
    ).strip()
