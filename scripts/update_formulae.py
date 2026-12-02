"""Refresh the organization's release URLs and checksums in the tap."""

import hashlib
import json
import re
import subprocess
from pathlib import Path
from urllib.request import urlopen


FORMULAE = Path(__file__).resolve().parents[1] / "Formula"
VERSION = r"[0-9]+\.[0-9]+\.[0-9]+"
SHA256 = r"[0-9a-f]{64}"


def version_number(version):
    return tuple(map(int, version.split(".")))


def source_checksum(url):
    with urlopen(url, timeout=90) as archive:
        return hashlib.file_digest(archive, "sha256").hexdigest()


def refresh_formula(content, name, release, hash_source=source_checksum):
    tag = release["tag_name"]
    if release["draft"] or release["prerelease"] or not re.fullmatch(f"v{VERSION}", tag):
        raise ValueError(f"{name}: expected a published stable version, received {tag!r}")

    version = tag[1:]
    upstream = f"https://github.com/ctrlaltship/{name}"
    pin = re.compile(
        rf'url "(?P<url>{re.escape(upstream)}/(?:releases/download|archive/refs/tags)/'
        rf'v(?P<old>{VERSION})[^"\n]*)"\n(?P<indent> +)sha256 "(?P<sha>{SHA256})"'
    )
    assets = {asset["browser_download_url"]: asset["digest"] for asset in release["assets"]}

    def update_pin(match):
        old = match["old"]
        if version_number(version) < version_number(old):
            raise ValueError(f"{name}: refusing downgrade from {old} to {version}")
        url = match["url"].replace(old, version)
        if url == f"{upstream}/archive/refs/tags/{tag}.tar.gz":
            checksum = match["sha"] if old == version else hash_source(url)
        else:
            digest = assets.get(url) or ""
            if not re.fullmatch(f"sha256:{SHA256}", digest):
                raise ValueError(f"Missing release asset or SHA-256 for {url}")
            checksum = digest.removeprefix("sha256:")
        if old == version and checksum != match["sha"]:
            raise ValueError(f"Published checksum changed for {url}")
        return f'url "{url}"\n{match["indent"]}sha256 "{checksum}"'

    updated, count = pin.subn(update_pin, content)
    if not count or count != content.count(f'url "{upstream}/'):
        raise ValueError(f"{name}: expected a checksum after every upstream URL")
    return updated


def main():
    updates = {}
    for path in sorted(FORMULAE.glob("*.rb")):
        endpoint = f"repos/ctrlaltship/{path.stem}/releases/latest"
        release = json.loads(subprocess.check_output(["gh", "api", endpoint]))
        content = path.read_text()
        updated = refresh_formula(content, path.stem, release)
        print(f"{path.stem} {release['tag_name']}: {'current' if content == updated else 'updated'}")
        if content != updated:
            updates[path] = updated
    for path, content in updates.items():
        path.write_text(content)


if __name__ == "__main__":
    main()
