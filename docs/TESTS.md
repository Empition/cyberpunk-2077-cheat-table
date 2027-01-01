# Test results

Read this with the version number in mind: numbers from an older version were not all measured again.

## Cyberpunk 2077 2.51 (GOG, GE-Proton 11-19, CET 1.39.2, Cheat Engine 7.7.3.1 Linux trial), 28 Dec 2026, version 0.1.3
Measured in the running game with a separate probe script.
- Experience x5: 100 -> 500; level x3: 300; street cred x4: 400; off again: 100
- Damage x5: about 12.3 -> 60.7 per hit; defence x5: 64.0 -> 12.8; no fall damage: 0
- Speed x1.5: 5.25 -> 7.88 m/s; jump x2: 1.05 -> 1.81 m; double jump: 3.6 m (blocked by the game in safe zones)
- Health, stamina, RAM, oxygen, grenades, healing, Sandevistan, Berserk, camo: 10 % -> 100 %
- Money and components: 500 spent, amount unchanged; carry +1000; stealth, police off, game speed: state read back
- Ammo: total unchanged; no reload: magazine full after each shot
- Points and levels: read back. Table in Cheat Engine: switch on, off, number question, "give once" twice
Not tested: stealth against enemies in a fight, long play, saves made with cheats on, Windows.
Known: never press "Reload Mods" in CET during play (the game froze once); with the game's menu open it was fine.
The game autosaves by itself: "give once" changes can end up in an autosave.

## Version 0.2.1, 28 Dec 2026, 13:40 to 13:50: same list as Wand 12.82 (names and behaviour read from its window, nothing copied), without fly and teleport
- Set exactly, up and down: levels 60 -> 38/45 -> 60, street cred 12, skills 33/20/41/60, points 7/3/15, money 12345, carry 777
- Unlimited XP / street cred / skill: one gain of 5 -> 60 / 50 / 60. Rates: stamina and RAM use 25 % -> 15 instead of 60; stamina back x3, RAM x5
- Health regeneration: only the game's own number read (3.33 -> 9.98). Recoil 7.1 -> 0, spread 3.6 -> 0 (numbers read, not judged by shooting)
- Items: stay / fill up to the game's own limit (ammo 999, others 100). Free cyberware capacity 0 -> 322 (no cyberware fitted yet)
- Super jump 3.1 m, five jumps in the air 11.3 m, one-hit kill on a car, frozen time, plus one hour, breach timer stood still at 23.21
- Projectile launcher: not tested. Stealth in a fight: not tested. Wand's keyboard shortcuts: not made

Installer inside the table: tried in the real Cheat Engine on Linux with a stand-in folder. The Windows path was only simulated.

## Version 0.2.2, 28 Dec 2026: free Cheat Engine for Linux
Cheat Engine for Linux 1.3.1 (wleeaf) with the real game: perk points set to 47 and back to 10, seen in the game's character menu.
With a stand-in for the game, in 1.3.1: install question (yes and cancel), number with a comma, cancel, text instead of a number, one-time entries, untick.
In the official 7.7.3.1 with the same stand-in: multiplier on and off, one-time entry.

## Version 0.2.3, 30 and 31 Dec 2026: carrying weight
- In the game (2.51, GOG, GE-Proton 11-19, Nobara 44): a test build of the table with the same game script offered to replace 0.2.1 by 0.2.3; after a restart, "Max carrying weight" 1000 gave 1000 in the inventory. Table 0.2.3 itself, 31 Dec: 2345 gave 2345.
- Without the game: the new function with bonuses of x0.8, x1, x1.45 and x3 always reaches the number, also after changing it and after switching off and on.
- Program used: Cheat Engine Extended 0.0.1. During the tests it was still called "Extended 1" (30 Dec) and "Extended 2" (31 Dec). After Extended 2 only the name, the version, the web addresses and the installer were changed.

## Version 0.3.0, 1 Jan 2027: cyberware stays on
In the game (2.51, GOG, GE-Proton 11-19, Nobara 44), with all four implants at once (mod Cyberware-EX). Charge and effects read from the running game:
- Optical Camo, started with its key: still on after 18 seconds (normal: 10), charge between 98 and 99 %. The same key switched it off, ready again at once
- Sandevistan, started with its key: still on after 25 seconds (normal: 10). The same key switched it off
- Berserk: still on after 30 seconds (normal: 19). Overclock: still on after 33 seconds (normal: 20). Both started and stopped by a script, with the game's own functions
- Entry unticked: Sandevistan runs down and ends as usual
- Not tested: without Cyberware-EX, the other kinds of Sandevistan and Berserk, in a long fight
