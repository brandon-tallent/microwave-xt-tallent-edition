#!/usr/bin/env python3
"""Check a built patch against the layout. Given Waldorf's update file or an
OS 2.33 ROM image as well, apply the patch to each with the browser patcher
under Node; every file must give the same patched OS."""
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]


def apply(source: Path, patch: Path) -> dict:
    """The SHA-256 of the OS and patched file web/patcher.mjs makes."""
    result = subprocess.run(["node", str(ROOT / "tools/apply_patch.mjs"), str(source), str(patch)],
                            capture_output=True, text=True)
    if result.returncode:
        raise ValueError(result.stderr.strip() or "the browser patcher failed")
    return json.loads(result.stdout)


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    patch_path = Path(sys.argv[1])
    patch, layout = json.loads(patch_path.read_text()), json.loads((ROOT / "src/patch_layout.json").read_text())
    if [h["address"] for h in patch["hunks"]] != [h["address"] for h in layout["hunks"]]:
        raise ValueError("the patch's hunks differ from the layout")
    print(f"{patch_path}: {len(patch['hunks'])} hunks, {len(patch['extension']['data']) // 2} extension bytes")
    sources = [Path(arg) for arg in sys.argv[2:]]
    if not sources:
        print("Set XT_STOCK_UPDATE to Waldorf's OS v2.33 update, or XT_STOCK_ROM to an OS 2.33 ROM image,"
              " to apply the patch as well.")
        return
    oses = set()
    for source in sources:
        made = apply(source, patch_path)
        oses.add(made["overlay_sha256"])
        print(f"applied to {source.name}: OS SHA-256 {made['overlay_sha256']}")
    if len(oses) != 1:
        raise ValueError("the files give different patched OS images")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError) as error:
        sys.exit(f"check: {error}")
