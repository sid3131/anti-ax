# anti-ax

A SourceMod plugin for CS:GO that kicks players who have lag compensation turned off
(`cl_lagcompensation 0`). It shows up as "Anti DT Fix" in the plugin list.

## How it works

The plugin reads the player's `m_bLagcompensation` value when they spawn and when they use
`jointeam`. If the value is 0, they are kicked with the message `Set cl_lagcompensation to 1`.

Players who are not on a team yet are skipped. Spectators are not: they are checked when they use
`jointeam`.

## Why it works

Checked in IDA against the `csgo_legacy` `server.dll` (Windows, the February 2024 build, MD5
`8048019154549052cb6dc057b76f6a85`):

- The `CBasePlayer` datamap registers `m_bLagCompensation` at offset `0xCC0` (3264), right before
  `m_bPredictWeapons` at `0xCC1`. The entries are written by the datamap init function at
  `0x103218F0` in `server.dll`.
- A player-update function at `0x102A6670` looks up the client convars `cl_lagcompensation` and
  `cl_predictweapons` and stores them in the bytes at `player + 0xCC0` and `player + 0xCC1`, then
  copies them to observers.
- `CLagCompensationManager::StartLagCompensation` (`0x1033AA30`) checks the byte at
  `player + 0x3264`; when it is 0 it skips the lag compensation path for that player.

So `GetEntData(client, 0xCC0, 1) == 0` reads exactly `m_bLagCompensation`, the same byte the game
sets from `cl_lagcompensation 0`.

## Offset

`0xCC0` is for the Windows `csgo_legacy` `server.dll` (`steamapps/common/csgo legacy/csgo/bin/server.dll`).
The plugin used `0xCD8` in 2023; that is 24 bytes off for this build. If you run Linux
`server_srv.so`, check the offset with the same datamap method before using the plugin live.
To change it, edit the `GetEntData` call in `plugin.sp` and recompile.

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

Sid, [spreadhvh Discord](https://discord.gg/Z67GFxXn)

## License

[GPL-3.0](LICENSE)
