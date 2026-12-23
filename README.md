# ioquake3-PS3

Play Quake III Arena and four related games on a PlayStation 3 with custom
firmware (CFW) or HEN. This port of [ioQuake3](https://github.com/ioquake/ioq3)
has bots, online and LAN play with a server browser, DualShock 3 rumble, and USB
keyboard and mouse support.

Each game is a separate package. Pick the ones you want:

| Package | What you play | Game files you need | Folder |
|---|---|---|---|
| **ioQuake3** | Quake III Arena | `pak0.pk3` to `pak8.pk3` from [Quake III Arena](https://www.gog.com/en/game/quake_iii_arena) | `baseq3` |
| **Open Arena** | Open Arena, a free game | The `.pk3` files from [Open Arena](https://openarena.ws/) | `baseoa` |
| **Team Arena** | The Quake III mission pack | The `baseq3` files above, and `pak0.pk3` to `pak3.pk3` from Team Arena | `baseq3` and `missionpack` |
| **Elite Force** | Star Trek Voyager: Elite Force multiplayer | The `.pk3` files from [Elite Force](https://www.gog.com/en/game/star_trek_voyager_elite_force) | `baseEF` |
| **Quake 3 Classic** | The Dreamcast version of Quake III Arena, online with Dreamcast consoles or in split screen | A GDI image of your own US disc, [converted in your browser](INSTALLATION.md#quake-3-classic-dreamcast) | `dcq3` |

The packages don't include the game files.

**Quake 3 Classic in release 2.0** is an older version without the Dreamcast
menus, movies or split screen. It needs `pak0.pk3` to `pak2.pk3` from Quake III
Arena in `baseq3`, not `dcq3`.

## Install

1. Download the `.pkg` for your game from the
   [releases page](https://github.com/Mayo1970/Ioquake3-PS3/releases) and copy
   it to a USB drive. `ioquake3_ps3.pkg` is Quake III Arena; the others have
   `oa`, `ta`, `ef` or `classic` in the name.
2. Copy the folder named in the table, with the game files in it, to one of
   these places. Team Arena needs both of its folders.
   - **On the PS3's hard disk, by FTP:** in `/dev_hdd0/data/ioq3/`. Create that
     folder first.
   - **On a USB drive:** in a folder named `quake3` at the top level of the
     drive. Keep the drive plugged in while you play.
3. On the PS3, install the `.pkg` with Package Manager.
4. Refresh the XMB game list and start the game.

For ioQuake3, the first file ends up at one of these paths:

```
/dev_hdd0/data/ioq3/baseq3/pak0.pk3     hard disk
quake3/baseq3/pak0.pk3                  USB drive
```

The game reads the USB drive only if the file it looks for isn't on the hard
disk, so keep all of its files in one place. Reinstalling a package keeps your
game files and settings.

### If it doesn't start

A game that can't find its files stops before it shows anything. Quit with the
PS button, then check the folder's name and place. Each game looks for one file:

- **ioQuake3:** `baseq3/pak0.pk3`
- **Open Arena:** `baseoa/pak0.pk3`
- **Team Arena:** `missionpack/pak0.pk3`; it needs the `baseq3` files too
- **Elite Force:** `baseEF/pak0.pk3`
- **Quake 3 Classic:** `dcq3/default.cfg`, or `baseq3/pak0.pk3` in release 2.0

If a game shows the wrong name or skips its intro,
[delete its config file](INSTALLATION.md#troubleshooting).

## Controls

These are the default buttons. Quake 3 Classic has its own; see its controls
menu. To skip one of its movies, press any button except L2 or R2.

| Input | Action |
|---|---|
| Left stick | Move |
| Right stick | Look |
| **R2** | Fire |
| **L2** | Zoom |
| **Cross** | Jump |
| **Circle** | Crouch |
| **Square** / **Triangle** | Previous / next weapon |
| **L1** / **R1** | Strafe left / right |
| **L3** | Switch between run and walk while held |
| **R3** or **Select** | Scoreboard |
| **Start** | Menu |

You can change the buttons in the game's menu, but R2 goes back to Fire each
time the game starts.

These combinations also work in Quake 3 Classic, except for aim assist:

| Input | Action |
|---|---|
| **Select + Start** | Quit to the XMB |
| **Select + Cross** | Open chat |
| **Select + Triangle** | Open or close the console |
| **L3 + R3** | Turn rumble on or off |
| **L1 + R1** | Turn aim assist on or off; it doesn't work while a USB mouse is connected |

In menus, the left stick moves the cursor, the D-pad sends arrow keys, **Cross**
confirms, and **Circle** or **Start** goes back. Quake 3 Classic's menus have
their own controls.

### Typing

Press **Cross** in the console or in chat to open the PS3's on-screen keyboard.
The command or message is sent when you finish typing. **Circle** closes the
console. In ioQuake3 and Team Arena, **Cross** also opens the keyboard on a
menu's text field.

### USB keyboard and mouse

Plug them in at any time; they need no setup, and the controller still works.
You can type in the console, chat and menus, and bind any action to a key, a
mouse button or the wheel. The mouse aims in the game and moves the menu cursor.

### Rumble

The controller rumbles when you fire, take damage or hit someone. To make it
weaker, set `ps3_rumbleScale` in the console to a value from 0 to 1. The setting
is saved.

## Split screen

Quake 3 Classic has split screen for up to 4 players in local matches, but not
in release 2.0. Connect the controllers, start a multiplayer match, and give
each controller a player in the device menu. Only the first controller can use
the button combinations.

## Mods

Put the mod's folder next to your game's folder, such as `baseq3`:

```
/dev_hdd0/data/ioq3/excessive/pak0.pk3
```

Then open the console with **Select + Triangle** and enter:

```
/game_restart excessive
```

The on-screen keyboard adds the `/` for you. The game starts without the mod
next time, so enter the command again. Elite Force doesn't support mods, and
Quake 3 Classic can't run a mod's game code.

## Custom music

ioQuake3 and Team Arena can play your own OGG Vorbis files. List them in a text
file, one path per line:

```
random
music/track1.ogg
music/track2.ogg
```

With `random`, the game picks one song each time a map loads. Without it, the
game plays the first song. Lines that start with `#` or `//` are comments.

Name the file `playlist_<mapname>.cfg` for one map, or `playlist.cfg` for every
map. If a map has no `playlist_<mapname>.cfg`, the game runs
`autoexec_<mapname>.cfg` instead, if there is one. Put the list and the music in
a `.pk3` in `baseq3` or `missionpack`. A map with none of these files plays its
own music.

## More

- [INSTALLATION.md](INSTALLATION.md): each game's files, the Dreamcast disc converter and troubleshooting
- [BUILDING.md](BUILDING.md): build the packages from source

## Credits

- **[ioQuake3](https://github.com/ioquake/ioq3)** — the upstream engine this port is based on.
- **[PSL1GHT](https://github.com/ps3dev/PSL1GHT)** / **[ps3toolchain](https://github.com/ps3dev/ps3toolchain)** — PS3 homebrew toolchain, GCM/RSX headers, and runtime library.
- **[Lilium Arena Classic](https://github.com/clover-moe/lilium-arena-classic)** (clover-moe / clover-leaf) — reverse-engineered Quake III Arena protocol-43 / Dreamcast compatibility layer. The Quake 3 Classic build's pure-checksum exchange, `cl_paks` format, server-message parse fixes, and `FS_ReferencedPakPureChecksums` compat mode are derived from this work.

## AI disclosure

Parts of this port were developed with the assistance of **Claude** (Anthropic). AI was used for code generation, debugging, porting guidance, and documentation. All AI-generated code was reviewed and tested on hardware before inclusion.

## License

ioQuake3 is GPLv2. This port layer is also GPLv2. See `LICENSE`.
