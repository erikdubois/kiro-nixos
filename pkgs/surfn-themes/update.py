#!/usr/bin/env python3
"""Write the sources.json of an icon family from local clones of its repositories; needs git, not Nix.

Usage: update.py FOLDER_WITH_THE_CLONES [surfn|neo-candy]
"""

import base64
import hashlib
import io
import json
import subprocess
import sys
import tarfile
from pathlib import Path

ICONS = "usr/share/icons"


def _git(repo, *args):
    return subprocess.run(["git", "-C", str(repo), *args], check=True, capture_output=True).stdout


def _string(data):
    return len(data).to_bytes(8, "little") + data + b"\0" * (-len(data) % 8)


def _dump(node, write):
    """Write one file, link or folder in the NAR format, which is what Nix hashes."""

    def put(*words):
        for word in words:
            write(_string(word))

    put(b"(", b"type")
    if isinstance(node, dict):
        put(b"directory")
        for name in sorted(node):
            put(b"entry", b"(", b"name", name, b"node")
            _dump(node[name], write)
            put(b")")
    else:
        kind, data = node
        if kind == "link":
            put(b"symlink", b"target", data)
        else:
            put(b"regular")
            if kind == "executable":
                put(b"executable", b"")
            put(b"contents", data)
    put(b")")


def nix_hash(repo, rev):
    """Return the hash fetchFromGitHub expects for this commit."""
    root = {}
    with tarfile.open(fileobj=io.BytesIO(_git(repo, "archive", "--format=tar", rev))) as tar:
        for member in tar:
            *folders, name = member.name.encode().split(b"/")
            node = root
            for folder in folders:
                node = node.setdefault(folder, {})
            if member.isdir():
                node.setdefault(name, {})
            elif member.issym():
                node[name] = ("link", member.linkname.encode())
            else:
                kind = "executable" if member.mode & 0o100 else "file"
                node[name] = (kind, tar.extractfile(member).read())
    digest = hashlib.sha256()
    digest.update(_string(b"nix-archive-1"))
    _dump(root, digest.update)
    return "sha256-" + base64.b64encode(digest.digest()).decode()


def describe(repo):
    """Return the entry of one theme, from the commit that is on GitHub."""
    rev = _git(repo, "rev-parse", "@{upstream}").decode().strip()
    folders = _git(repo, "ls-tree", "--name-only", f"{rev}:{ICONS}").decode().split()
    theme = folders[0] if len(folders) == 1 else next((f for f in folders if f.lower() == repo.name), None)
    if theme is None:
        sys.exit(f"{repo.name}: no folder with its name in {folders}")
    index = _git(repo, "show", f"{rev}:{ICONS}/{theme}/index.theme").decode().splitlines()
    inherits = next(line for line in index if line.startswith("Inherits=")).split("=", 1)[1]
    licence = _git(repo, "show", f"{rev}:LICENSE").decode(errors="replace").splitlines()[0]
    bundled = [f for f in folders if f != theme]
    return {
        "theme": theme,
        **({"bundled": bundled} if bundled else {}),
        "rev": rev,
        "date": _git(repo, "log", "-1", "--format=%cs", rev).decode().strip(),
        "hash": nix_hash(repo, rev),
        "license": "gpl3Only" if "GNU GENERAL PUBLIC" in licence else "cc-by-nc-sa-40",
        "inherits": [name.strip() for name in inherits.split(",")],
    }


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    family = sys.argv[2] if len(sys.argv) == 3 else "surfn"
    repos = sorted(path for path in Path(sys.argv[1]).glob(f"{family}*") if (path / ICONS).is_dir())
    sources = {repo.name: describe(repo) for repo in repos}
    target = Path(__file__).resolve().parents[1] / f"{family}-themes" / "sources.json"
    target.write_text(json.dumps(sources, indent=2) + "\n")
    print(f"{len(sources)} themes written to {target}")


if __name__ == "__main__":
    main()
