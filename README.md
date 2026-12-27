# anti-ax

A SourceMod plugin for CS:GO that kicks players who have lag compensation turned off
(`cl_lagcompensation 0`). It shows up as "Anti DT Fix" in the plugin list.

## How it works

The plugin reads the player's `m_bLagCompensation` value when they spawn and when they use
`jointeam`. If the value is 0, they are kicked with the message `Set cl_lagcompensation to 1`.

The game also sets this value to 0 when a player has `cl_predict 0`, so those players are kicked
with the same message.

Players who are not on a team yet are skipped. Spectators are not: they are checked when they use
`jointeam`. The plugin has no exception for bots.

## Why it works

Checked in IDA against the Linux `csgo_legacy` server (`csgo/bin/server.so`, ELF 32-bit, CS:GO
1.38.8.1, ServerVersion 1575, MD5 `eed0cfdec26dac57a5e8ede4a67b83ab`):

- The `CBasePlayer` datamap entry at `0x16FE280` lists `m_bLagCompensation` at offset `0xCD8`
  (3288), followed by `m_bPredictWeapons` at `0xCD9`.
- The player-update function at `0x701C90` looks up the client convars `cl_lagcompensation` and
  `cl_predictweapons` and writes them to the bytes at `player + 0xCD8` and `player + 0xCD9`. If
  `cl_predict` is 0, it sets both bytes to 0 instead.
- `CLagCompensationManager::StartLagCompensation` (`0x7E04F0`) checks the byte at
  `player + 3288` (0xCD8); when it is 0 it skips the lag compensation path for that player.

So `GetEntData(client, 0xCD8, 1)` reads `m_bLagCompensation`, the byte the game sets from
`cl_lagcompensation`. This comes from reading the binaries, and has been tested on a live server.

The Windows `csgo_legacy` `server.dll` (same CS:GO 1.38.8.1 build, MD5
`8048019154549052cb6dc057b76f6a85`) has the same fields at a different offset:
`m_bLagCompensation` at `0xCC0` (3264) and `m_bPredictWeapons` at `0xCC1`, set by the
player-update function at `0x102A6670` and checked by `CLagCompensationManager::StartLagCompensation`
at `0x1033AA30`.

## Offset

`0xCD8` is for the Linux `csgo_legacy` `server.so`. On Windows `server.dll` it is `0xCC0`.
If you change it, edit the `GetEntData` call in `plugin.sp` and recompile.

## Compile

You need the SourceMod compiler (`spcomp`). `plugin.sp` includes `sourcemod` and `sdktools`, which
come with SourceMod. The `scp` and `csgo_colors` includes from earlier versions were unused and have
been removed.

```
spcomp plugin.sp -o anti-ax.smx
```

Compiled with SourcePawn 1.11.0.6929 (the SourceMod 1.11 compiler).

## Install

1. Copy `anti-ax.smx` to `addons/sourcemod/plugins/`.
2. Restart the server, or run `sm plugins load anti-ax`.

There are no settings.

## Author

Sid. For questions or bugs, [open an issue](https://github.com/sid3131/anti-ax/issues).

## License

[GPL-3.0](LICENSE)
