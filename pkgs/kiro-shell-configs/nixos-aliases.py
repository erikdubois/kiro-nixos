"""Drop the Arch-only aliases and functions from a Kiro shell config; nixos-aliases.sh replaces them."""

import re
import sys
from pathlib import Path

# Arch package tools, Kiro's Arch helpers, and files that NixOS generates or does not have
ARCH_ONLY = re.compile(
    r"\b(pacman|paru|yay|trizen|pamac|expac|reflector|rate-mirrors|localectl|chsh|hblock|vmtoolsd|kiro-probe)\b"
    r"|function_depends|/usr/|/etc/skel|Calamares|/boot/|Xorg\.0|gpg2|neofetch|\bsubl\b"
    r"|\$EDITOR /etc/"
)
ARCH_FUNCTIONS = ("function_depends", "ripp", "nhblockallow", "cleanup")

path, replacements = map(Path, sys.argv[1:])
text = path.read_text()
for name in ARCH_FUNCTIONS:
    text = re.sub(rf"^function {name}\b.*?^end\n", "", text, flags=re.MULTILINE | re.DOTALL)
    text = re.sub(rf"^{name} *\(\) *\{{\n.*?^ *\}}\n", "", text, flags=re.MULTILINE | re.DOTALL)

replaced = set(re.findall(r"^alias ([^=]+)=", replacements.read_text(), flags=re.MULTILINE))
out = []
notes = []  # comments wait here until the line they describe is kept
for line in text.splitlines(keepends=True):
    alias = re.match(r"\s*alias ([^=]+)=", line)
    if alias and (alias[1] in replaced or ARCH_ONLY.search(line.split(" # ")[0])):
        notes = [n for n in notes if n.startswith("# ──")]
    elif line.startswith("# ──"):
        notes = [line]
    elif line.startswith("#"):
        notes.append(line)
    else:
        if line.strip() or not (notes and notes[0].startswith("# ──")):
            out += notes
            notes = []
        out.append(line)
text = "".join(out + notes)

left = [line for line in text.splitlines() if ARCH_ONLY.search(line) and not line.lstrip().startswith("#")]
if left:
    sys.exit(f"{path}: Arch-only lines left:\n" + "\n".join(left))
path.write_text(re.sub(r"\n{3,}", "\n\n", text))
