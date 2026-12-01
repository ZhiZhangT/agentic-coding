#!/usr/bin/env python3
"""Merge codex/config.toml from this repo into ~/.codex/config.toml.

The Codex app writes its own settings (model, plugins, MCP servers) to that
file, so we must not replace or symlink it. Instead, for each setting in our
file we update the existing line or add it, leaving everything else intact.
Handles only the flat shape our file uses: top-level `key = value` lines and
simple `[table]` sections.
"""

import re
import sys
from pathlib import Path

KEY_RE = re.compile(r"^\s*([A-Za-z0-9_\-]+)\s*=")
TABLE_RE = re.compile(r"^\s*\[([^\]]+)\]\s*$")


def parse(lines):
    """Return {table_name_or_None: [(key, full_line)]} for our source file."""
    out, table = {}, None
    for line in lines:
        stripped = line.split("#", 1)[0].rstrip() if not line.lstrip().startswith("#") else ""
        if not stripped:
            continue
        if m := TABLE_RE.match(stripped):
            table = m.group(1).strip()
        elif m := KEY_RE.match(stripped):
            out.setdefault(table, []).append((m.group(1), line.rstrip("\n")))
    return out


def merge(target_lines, wanted):
    lines = list(target_lines)
    for table, pairs in wanted.items():
        # Locate the section: top level runs until the first [table].
        if table is None:
            start = 0
        else:
            start = next((i + 1 for i, l in enumerate(lines)
                          if (m := TABLE_RE.match(l)) and m.group(1).strip() == table), None)
            if start is None:
                lines += ["", f"[{table}]"] + [l for _, l in pairs]
                continue
        end = next((i for i in range(start, len(lines)) if TABLE_RE.match(lines[i])), len(lines))
        for key, new_line in pairs:
            idx = next((i for i in range(start, end)
                        if (m := KEY_RE.match(lines[i])) and m.group(1) == key), None)
            if idx is not None:
                lines[idx] = new_line
            else:
                lines.insert(end, new_line)
                end += 1
    return lines


def main():
    src, dst = Path(sys.argv[1]), Path(sys.argv[2])
    wanted = parse(src.read_text().splitlines())
    existing = dst.read_text().splitlines() if dst.exists() else []
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_text("\n".join(merge(existing, wanted)) + "\n")
    print(f"merged {src.name} into {dst}")


if __name__ == "__main__":
    main()
