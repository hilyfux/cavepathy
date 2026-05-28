#!/usr/bin/env python3
"""Sync a skill file into a section of a target file, delimited by markers."""

import argparse
import os
import sys

START_MARKER = "# --- {marker}-start ---"
END_MARKER = "# --- {marker}-end ---"


def sync_section(target_path: str, source_path: str, marker: str, fmt: str) -> None:
    with open(source_path) as f:
        source = f.read()

    start = START_MARKER.format(marker=marker)
    end = END_MARKER.format(marker=marker)

    if fmt == "mdc":
        block = f"---\ndescription: cavepathy skill\n---\n\n{source}"
    else:
        block = source

    synced_section = f"{start}\n{block}\n{end}\n"

    if os.path.exists(target_path):
        with open(target_path) as f:
            existing = f.read()

        if start in existing and end in existing:
            start_idx = existing.index(start)
            end_idx = existing.index(end)
            if end_idx <= start_idx:
                print(
                    f"Error: end marker appears before start marker in {target_path}",
                    file=sys.stderr,
                )
                sys.exit(1)
            before = existing[:start_idx]
            after_start = end_idx + len(end)
            # Skip the newline immediately after the end marker to avoid accumulating blank lines
            if after_start < len(existing) and existing[after_start] == "\n":
                after_start += 1
            after = existing[after_start:]
            new_content = before + synced_section + after
        else:
            new_content = existing.rstrip("\n") + "\n\n" + synced_section
    else:
        new_content = synced_section

    with open(target_path, "w") as f:
        f.write(new_content)

    print(f"Synced {source_path} → {target_path} (format={fmt}, marker={marker})")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", required=True)
    parser.add_argument("--source", required=True)
    parser.add_argument("--marker", required=True)
    parser.add_argument("--format", required=True, choices=["markdown", "mdc"])
    args = parser.parse_args()

    if not os.path.exists(args.source):
        print(f"Error: source not found: {args.source}", file=sys.stderr)
        sys.exit(1)

    sync_section(args.target, args.source, args.marker, args.format)


if __name__ == "__main__":
    main()
