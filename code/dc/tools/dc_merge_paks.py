#!/usr/bin/env python3
"""Merge the 231 paks that dc_extract.py writes into one pak0.pk3, and copy the loose files next to it.
Usage: dc_merge_paks.py path/to/extracted path/to/dcq3

The engine keeps every pak open, and the PS3 limits the open files of a process."""
import shutil
import sys
import zipfile
from pathlib import Path


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    src, dst = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve()
    if src == dst or src in dst.parents:
        sys.exit('The output folder must be outside the input folder.')
    paks = sorted(src.glob('*.pk3'), key=lambda p: p.name.lower())
    if not paks:
        sys.exit(f'No .pk3 files in {src}')

    # The engine takes a file from the last pak that has it.
    files = {}
    for pak in paks:
        with zipfile.ZipFile(pak) as z:
            for info in z.infolist():
                if not info.is_dir():
                    files[info.filename.lower()] = (pak, info.filename)

    dst.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(dst / 'pak0.pk3', 'w', zipfile.ZIP_DEFLATED) as out:
        for pak in paks:
            with zipfile.ZipFile(pak) as z:
                for key in sorted(k for k, v in files.items() if v[0] == pak):
                    out.writestr(files[key][1], z.read(files[key][1]))
    for path in src.rglob('*'):
        # A folder that the PC version ran from also has its DLLs and its config.
        if path.is_file() and path.suffix.lower() not in ('.pk3', '.dll') and path.name != 'q3config.cfg':
            target = dst / path.relative_to(src)
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(path, target)
    print(f'{len(paks)} paks -> {dst / "pak0.pk3"}, {len(files)} files')


main()
