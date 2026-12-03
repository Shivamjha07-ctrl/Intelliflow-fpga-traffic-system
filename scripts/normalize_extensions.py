#!/usr/bin/env python3
'''Non-destructively copy legacy nested .v/*.txt and .xdc/*.txt files
into standard flat Verilog/SystemVerilog/XDC/C paths for Vivado & Icarus Verilog.
'''

import argparse
import shutil
from pathlib import Path


def normalize(repo_root: Path, out_dir: Path) -> int:
    count = 0
    for section in ("src", "constraints", "firmware", "tb"):
        sec_path = repo_root / section
        if not sec_path.exists():
            continue
        for item in sorted(sec_path.rglob("*")):
            if not item.is_file():
                continue
            parent_name = item.parent.name
            if parent_name.endswith((".v", ".sv", ".xdc", ".c")):
                dest_name = parent_name
                if item.name.endswith(".sv.txt"):
                    dest_name = item.name[:-4].replace(" ", "_")
                elif item.name.endswith(".txt") and section == "tb":
                    dest_name = item.name[:-4].replace(" ", "_") + ".v"
                dest = out_dir / section / dest_name
            else:
                dest = out_dir / section / item.name
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(item, dest)
            count += 1
            print(f"[COPY] {item.relative_to(repo_root)} -> {dest.relative_to(repo_root)}")
    return count


def main():
    parser = argparse.ArgumentParser(description="Normalize Intelliflow RTL/XDC/C extensions.")
    parser.add_argument("--repo", default=".", help="Repository root directory")
    parser.add_argument("--out", default="build/rtl_normalized", help="Output directory")
    args = parser.parse_args()
    copied = normalize(Path(args.repo).resolve(), Path(args.out).resolve())
    print(f"Normalized {copied} files.")


if __name__ == "__main__":
    main()
