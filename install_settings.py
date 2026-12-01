"""Seed Codex settings and add Claude defaults while preserving user values."""

import copy
import json
import os
from pathlib import Path
import sys
import tempfile


def add_defaults(existing, defaults):
    for key, value in defaults.items():
        if key not in existing:
            existing[key] = value
        elif isinstance(existing[key], dict) and isinstance(value, dict):
            add_defaults(existing[key], value)
        elif isinstance(existing[key], list) and isinstance(value, list):
            existing[key].extend(item for item in value if item not in existing[key])


def write_atomic(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as temporary:
        temp_path = Path(temporary.name)
        try:
            temporary.write(content)
            temporary.close()
            os.replace(temp_path, path)
        finally:
            temp_path.unlink(missing_ok=True)


def install_claude(source, target):
    if target.is_symlink() and target.resolve() != source.resolve():
        print(f"Kept externally managed settings at {target}")
        return

    defaults = json.loads(source.read_text(encoding="utf-8"))
    if target.exists():
        original = target.read_bytes()
        current = json.loads(original)
        if not isinstance(current, dict):
            raise ValueError(f"Expected a JSON object in {target}")
        merged = copy.deepcopy(current)
        add_defaults(merged, defaults)
        if merged == current:
            if target.is_symlink():
                write_atomic(target, original)
            return
    else:
        merged = defaults
    write_atomic(target, (json.dumps(merged, indent=2, ensure_ascii=False) + "\n").encode())


def main():
    repo, codex, claude = map(Path, sys.argv[1:])
    install_claude(repo / "claude/settings.json", claude)
    if not codex.exists() and not codex.is_symlink():
        write_atomic(codex, (repo / "codex/config.toml").read_bytes())
    else:
        print(f"Kept existing Codex settings at {codex}")


if __name__ == "__main__":
    main()
