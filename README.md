# anti-ax

A SourceMod plugin for CS:GO that kicks players who have lag compensation turned off
(`cl_lagcompensation 0`). It shows up as "Anti DT Fix" in the plugin list.

## How it works

The plugin reads the player's `m_bLagcompensation` value when they spawn and when they use
`jointeam`. If the value is 0, they are kicked with the message `Set cl_lagcompensation to 1`.

Players who are not on a team yet are skipped. Spectators are not: they are checked when they use
`jointeam`.

## Check the offset first

The plugin reads `m_bLagcompensation` from a fixed offset, `0xCD8`, set in April 2023. If the offset
is wrong for your server build, the plugin reads unrelated memory and can kick the wrong players.
Test it on your own server before using it live, and again after game updates. To change the offset,
edit the `GetEntData` call in `plugin.sp` and recompile.

## Compile

You need the SourceMod compiler (`spcomp`). `plugin.sp` includes four files:

- `sourcemod` and `sdktools`, which come with SourceMod
- `scp` and `csgo_colors`, which are third-party and must be added to
  `addons/sourcemod/scripting/include`

```
spcomp plugin.sp -o anti-ax.smx
```

## Install

1. Copy `anti-ax.smx` to `addons/sourcemod/plugins/`.
2. Restart the server, or run `sm plugins load anti-ax`.

There are no settings.

## Author

Sid, [spreadhvh Discord](https://discord.gg/Z67GFxXn)

## License

[GPL-3.0](LICENSE)
