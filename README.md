# Cyberpunk 2077 Cheat Engine Table

A free table for [Cheat Engine](https://www.cheatengine.org/) with 58 entries, for game version **2.51**. **Single player only.**

![The table open in Cheat Engine](docs/images/2-table.png)

> **Honest status:** tested on Linux (Proton) with the GOG version. **Not tested yet on Windows, Steam or Epic.** If you try it there, please [tell us](../../issues).

## What you need

1. Cyberpunk 2077, version 2.51
2. [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107), a free and well-known mod. The table works through it.
3. Cheat Engine 7.x, or on Linux the free [Cheat Engine Extended](https://github.com/Empition/cheat-engine-extended) ([how to start it](#cheat-engine-for-linux))

**Back up your saves first.** The game saves by itself, and changed levels, points and money stay in the save.

## How to use it, step by step

**1.** Install Cyber Engine Tweaks, then start the game once.

**2.** Download [`Cyberpunk2077-GameModHelper.CT`](Cyberpunk2077-GameModHelper.CT) (open the file, then the download button at the top right).

**3.** With the game running, open the file in Cheat Engine. It asks whether to run the Lua script: click **Yes**.

**4.** Click the **computer icon** at the top left, choose **Cyberpunk2077.exe** and click **Open**.

![Cyberpunk2077.exe in the list of programs](docs/images/1-choose-game.png)

**5.** Tick any cheat. The first time, the table asks to install its small game script. Click **Yes**, then **restart the game once**.

![The question before anything is installed](docs/images/3-install-question.png)

**6.** Start the game again, load a save, choose the game in Cheat Engine again and tick what you want. **Tick = on, untick = off.** Some entries ask for a number.

The on/off cheats also work without Cheat Engine: open the Cyber Engine Tweaks menu in the game.

![The same cheats in the game](docs/images/4-in-game-menu.jpg)

## Cheat Engine for Linux

Version 0.3.0 of this table was made and tested with [Cheat Engine Extended 0.0.3](https://github.com/Empition/cheat-engine-extended), our free edition of the program by wleeaf. It is easy to [install](https://github.com/Empition/cheat-engine-extended#install).

This table has to write its choices to a file, and the program blocks that at first. So open it from the start menu with **Cheat Engine Extended (trusted tables)**.

The original [Cheat Engine for Linux 1.3.1](https://github.com/wleeaf/cheat-engine-linux) works too. Start it from a terminal like this:

```
CECORE_LUA_ALLOW_UNSAFE=1 ./CheatEngine-1.3.1-x86_64.AppImage Cyberpunk2077-GameModHelper.CT
```

**Please note:** both ways switch off a protection. Scripts in *any* table you open in that window can then change files and run commands on your PC. Use it only for tables you trust, and start the program normally for everything else.

## All cheats

| Group | Entries |
|---|---|
| Player | Unlimited health, stamina and RAM, regeneration and consumption rates, refill health / RAM, stealth, max carrying weight, movement speed, super jump, unlimited double jump, defence multiplier |
| Inventory | Unlimited items and ammo, items do not decrease, no cooldown for healing items, grenades and projectile launcher, unlimited components and quickhack components, edit money, add components |
| Stats | Unlimited XP and street cred, max skill progression, multipliers for all three, edit attribute / perk / relic points, edit player level, street cred and all five skills, ignore cyberware capacity |
| Weapons | No reload, super accuracy, no recoil |
| Enemies | One-hit kills, damage multiplier |
| Game | Freeze Breach Protocol timer, freeze daytime, advance 1 hour, game speed |
| Extra | Endless ammo, unlimited Sandevistan / Berserk / camo / Overclock (they stay on until you switch them off), unlimited oxygen, money does not go down, jump height, no fall damage, police ignores you |

## Good to know

- 43 entries are switches you can turn on and off. The other 15 do something once, such as "Edit money" or "Refill health, now".
- All switches are off again after every game start.
- **Do not press "Reload Mods"** in Cyber Engine Tweaks while playing. It froze the game once.
- Double jump does not work in safe zones such as your apartment. The game blocks it there.
- **Sandevistan, Berserk, Optical Camo, Overclock:** while the entry is ticked, they stay on until you press their key again. The game itself has no "off" for the camouflage, so the table adds it: the same key switches it off. They are ready again at once.
- **Several cheats with one key, or two tables at once:** see [Cheat Engine Extended](https://github.com/Empition/cheat-engine-extended#cheat-tables) 0.0.3 or newer.
- Not tested yet: projectile launcher, stealth in a fight, fitting new cyberware with the capacity cheat.

## Remove it

Delete the folder `bin/x64/plugins/cyber_engine_tweaks/mods/GameModHelperCheats` in the game folder.

## For IT professionals

- [How it works](docs/HOW-IT-WORKS.md): design, files it writes, how to check it
- [Test results](docs/TESTS.md): what was measured
- [Report a security problem](SECURITY.md)

## Who made this

Made by Empition, mostly with the AI assistant Claude. Unofficial: not connected with CD PROJEKT RED, Cheat Engine or Cyber Engine Tweaks. Also on [Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/42622). For Kingdom Come: Deliverance II there is [another table](https://github.com/Empition/kcd2-cheat-table).

[Licence](LICENSE): free to use, change and share. **Nobody may sell it.**
