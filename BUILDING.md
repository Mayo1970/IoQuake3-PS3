# Building ioquake3-PS3

To play, install a [released package](README.md#install) instead.

The port uses [PSL1GHT](https://github.com/ps3dev/PSL1GHT) and its own layer
that translates OpenGL 1.1 fixed-function calls to the PS3's GCM/RSX. The
patched ioquake3 sources are in `code/`; no other checkout is needed.

## Set up the toolchain (Windows)

1. Open the devkitPro MSYS2 shell, not stock MSYS2 (`C:\msys64`):

   ```
   C:\devkitPro\msys2\msys2_shell.cmd -msys
   ```

2. Build all 9 steps of
   [ps3toolchain](https://github.com/ps3dev/ps3toolchain) into `/opt/ps3dev`.
3. In each new shell, set:

   ```bash
   export PS3DEV=/opt/ps3dev
   export PSL1GHT=$PS3DEV
   export PATH=$PS3DEV/bin:$PS3DEV/ppu/bin:$PS3DEV/spu/bin:$PATH
   ```

4. Check the compiler:

   ```bash
   ppu-gcc --version    # powerpc64-ps3-elf-gcc 7.2.0
   ```

The build also runs `python3`.

## Build a package

From the repository's root:

| Game | Command | Package |
|---|---|---|
| ioQuake3 | `make pkg` | `build/ioquake3_ps3.pkg` |
| Open Arena | `make OA=1 pkg` | `build_oa/ioquake3_oa_ps3.pkg` |
| Team Arena | `make TA=1 pkg` | `build_ta/ioquake3_ta_ps3.pkg` |
| Elite Force | `make EF=1 pkg` | `build_ef/ioquake3_ef_ps3.pkg` |
| Quake 3 Classic | `make DC=1 pkg` | `build_dc/ioquake3_classic_ps3.pkg` |
| All five | `make all-flavors` | all of the above |

Run `make clean` before you rebuild with different flags. It deletes the build
directories of all five games.

Other targets take the same `OA=1`, `TA=1`, `EF=1` or `DC=1`:

| Target | Result |
|---|---|
| `make` | ELF |
| `make self` | ELF and `EBOOT.BIN` (fake SELF) |
| `make install` | a folder to copy by FTP; the command prints its destination |

A package installs to `/dev_hdd0/game/<TITLE_ID>/`. The executable is
`USRDIR/EBOOT.BIN`; `PARAM.SFO` and `ICON0.PNG` are in the folder above it.

| Package | TITLE_ID |
|---|---|
| ioQuake3 | `IOQ3PS300` |
| Open Arena | `IOOAPS300` |
| Team Arena | `IOTAPS300` |
| Elite Force | `IOEFPS300` |
| Quake 3 Classic | `IOQCPS301` |

## Flags

| Flag | Effect |
|---|---|
| `DEBUG=1` | Adds debug symbols and writes a log to `/dev_hdd0/data/ioq3/`: `log.txt`, `log_oa.txt`, `log_ta.txt`, `log_ef.txt` or `log_dc.txt`. Release builds write no log. |
| `UDPLOG=<PC address>` | With `DEBUG=1`, also sends the log to UDP port 18194 on that PC. |

## What each build changes

`flavors.mk` sets each build's title, TITLE_ID, output directory and defines.
Icons come from `icons/<q3|oa|ta|qc|ef>/ICON0.PNG`.

- **ioQuake3**: no extra define.
- **Open Arena**: `-DSTANDALONEOA`. It keeps `gamename = "Quake3Arena"`, as
  OA 0.8.8 does, for master server and auth compatibility.
- **Team Arena**: `-DSTANDALONETA`. `BASEGAME` stays `baseq3`, and the boot
  command line sets `fs_game missionpack`.
- **Elite Force**: `-DELITEFORCE -DLEGACY_PROTOCOL`. It loads the retail
  `qagame`, `cgame` and `ui` QVMs. It has no mod support.
- **Quake 3 Classic**: `-DDREAMCAST -DUSE_SPLITSCREEN -DCLASSIC
  -DLEGACY_PROTOCOL`. It speaks protocol 43, links in the game, cgame and ui
  from `code/dc/`, and uses the master server `dc.dreamcast-talk.com`.

To start a mod at boot, change `fs_game` in the command line in
`code/sys/ps3_main.c` and rebuild.

## Recompile the shaders

Do this only after you change a `.vcg` or `.fcg` file in `code/gl/shaders/`.
It needs the 32-bit `cgc.exe` from
[Cg Toolkit 3.1](https://developer.nvidia.com/cg-toolkit).

```bash
cd code/gl/shaders
./compile_shaders.sh

# If cgc.exe isn't in a standard location:
CGC_PATH=/path/to/cgc.exe ./compile_shaders.sh
```

`cgc.exe` compiles each shader to ARB assembly (`-profile vp40` or `fp40`).
`cgcomp -a` turns that into `.vpo` and `.fpo` files, which are embedded as C
arrays in `code/gl/ps3gl_shader_data.h`.

## Constraints

- Memory is tight. Read the memory budget in [AGENTS.md](AGENTS.md) before you
  change the hunk, zone or sound sizes.
- Shell scripts need LF line endings; CRLF breaks them in the toolchain's bash.
- The Makefile passes `-mno-altivec` for every C file except
  `code/audio/ps3_snd.c`, which is built with `-maltivec`.
- `q_shared.h` hardcodes `MAX_CLIENTS` to 64, whatever `-D` says.
- PSL1GHT has no IPv6. The IPv6 stubs compile but don't work.
- `-lsysmodule` must come after `-lnet` in the link order.
