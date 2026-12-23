# Installation

To install a package, follow [Install in the README](README.md#install). This
page lists the files each game needs, shows how to make the Quake 3 Classic
files from your Dreamcast disc, and covers a wrong game name or missing intro.

## Game files

The paths below start in `/dev_hdd0/data/ioq3/` on the PS3's hard disk, or in a
folder named `quake3` at the top level of a USB drive. Copy the `.pk3` files
from your own install or disc; the [README](README.md) has links to the games.

| Package | Files |
|---|---|
| **ioQuake3** | `baseq3/pak0.pk3` to `baseq3/pak8.pk3` |
| **Open Arena** | `baseoa/pak0.pk3` and Open Arena's other `.pk3` files; it doesn't need `baseq3` |
| **Team Arena** | `baseq3/pak0.pk3` to `baseq3/pak8.pk3`, and `missionpack/pak0.pk3` to `missionpack/pak3.pk3` |
| **Elite Force** | `baseEF/pak0.pk3` and the other `.pk3` files from Elite Force's `baseEF` |
| **Quake 3 Classic** | The `dcq3` folder, [made from your own disc](#quake-3-classic-dreamcast). Release 2.0 needs `baseq3/pak0.pk3` to `baseq3/pak2.pk3` instead |

Keep all of a game's files in one place. Each game looks for
[one file](README.md#if-it-doesnt-start), and if that file is on the hard disk,
the game doesn't read the USB drive.

## Quake 3 Classic (Dreamcast)

**Release 2.0 doesn't use the `dcq3` folder.** Its Quake 3 Classic is an older
version that needs `pak0.pk3` to `pak2.pk3` from Quake III Arena in `baseq3`. A
later package replaces it and needs `dcq3` instead. Don't delete `baseq3` if you
also use ioQuake3 or Team Arena.

**What you need:** the US release (`MK-51061`, V0.800) as a **GDI** image: one
`.gdi` file and all of its track files (`.bin` and `.raw`). CDI and CHD images
do not work.

1. Open the [Dreamcast data converter](https://mayo1970.github.io/ioq3-dc/) in
   a browser on your computer. The conversion runs in the browser; your files
   are not uploaded.
2. Select the `.gdi` file **together with all of its track files**.
3. Click **Convert** and wait. This can take a minute.
4. Click **Download dcq3.zip**.
5. Unzip the file on your computer. You get a folder named `dcq3`.
6. Copy the whole `dcq3` folder to `/dev_hdd0/data/ioq3/` by FTP, or into the
   `quake3` folder on a USB drive. Ignore step 4 on the converter's page ("Add
   it to the game"): it is for the PC version.

On the hard disk, the result must look like this:

```
/dev_hdd0/data/ioq3/dcq3/default.cfg
/dev_hdd0/data/ioq3/dcq3/*.pk3
/dev_hdd0/data/ioq3/dcq3/music/
/dev_hdd0/data/ioq3/dcq3/video/
```

### On the command line

You can make a `dcq3` folder without the browser. You need Python 3.10 or later
and a checkout of this repository:

```bash
python code/dc/tools/dc_extract.py path/to/disc.gdi dcq3
```

The script writes 231 `.pk3` files. Copy the `dcq3` folder to the PS3 as in
step 6.

You can merge the `.pk3` files into one `pak0.pk3` first. This is optional. Run
a second script and give it an output folder outside the first:

```bash
python code/dc/tools/dc_merge_paks.py dcq3 merged/dcq3
```

Then copy `merged/dcq3` to the PS3 instead of the first folder.

## Troubleshooting

**The game doesn't start:** check its files against
[the README's list](README.md#if-it-doesnt-start).

**The game shows the wrong name, skips its intro or misbehaves in another way:**
this can happen after you switch between games, because an old config file can
override the correct defaults. Quit the game, then delete its config file from
`/dev_hdd0/data/ioq3/` on the hard disk or `quake3` on the USB drive:

| Package | Config file |
|---|---|
| **ioQuake3** | `baseq3/q3config.cfg` |
| **Open Arena** | `baseoa/oaconfig.cfg` |
| **Team Arena** | `missionpack/q3config.cfg` |
| **Elite Force** | `baseEF/efconfig.cfg` |
| **Quake 3 Classic** | `dcq3/q3config.cfg`, or `baseq3/q3config.cfg` in release 2.0 |

This also resets the settings and buttons saved in that file. ioQuake3 and
release 2.0's Quake 3 Classic share `baseq3/q3config.cfg`, so deleting it resets
both.
