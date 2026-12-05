# Super Smash Bros. Crusade Accessibility Mod

An unofficial accessibility mod for **Super Smash Bros. Crusade v0.9.5** for blind
and visually impaired players, and for players with limited motor skills.

## Disclaimer

**I do not own Super Smash Bros. Crusade, Super Smash Bros., or any of the
characters, stages, music, or other content in them.** Super Smash Bros. Crusade
is a fan game made by its own developers, and every character and series in it
belongs to its respective owners (including Nintendo and the other companies
whose characters appear in the game).

This project is not affiliated with, endorsed by, or connected to the Super
Smash Bros. Crusade team, Nintendo, or anyone else. It is a free, non-commercial
add-on made only to help blind players play the game better.

**This repository does not contain the game or any of its files.** You need your
own copy of Super Smash Bros. Crusade v0.9.5. The mod does not change
`SSBC.exe`. It only adds its own folder and two lines to one of the game's text
files.

If any rights holder would like something changed or taken down, please open
an issue and it will be handled right away.

## What it does

- Speaks through **NVDA**. If NVDA isn't running it uses **JAWS**, then the
  built-in Windows voice.
- Reads the menus, with descriptions and setting values.
- **Character select by keyboard:**
  - Pick a character alphabetically and jump by letter.
  - Choose forms, colors and teams.
  - Add and remove CPU players and set their levels.
- **Accessible rules menu (F7):**
  - In Versus, every match rule.
  - In Classic, difficulty and stocks.
- **Accessible stage select.**
- **Auto fight (F5):** the computer plays for you, at a level you choose. In
  Classic mode it also plays:
  - Break the Targets
  - Board the Platforms
  - Race to the Finish
  - the Master Hand final battle
- **Match announcements (F6):** KOs and stocks left, targets or platforms
  left, and race progress.
- **Tab during a match:** everyone's damage and stocks.
- **Classic mode stage screen:**
  - Says which stage is next and who you face.
  - F8 skips ahead a stage, and Shift+F8 goes to the final battle.
- **F2 on any screen:** lists the keys for that screen.

The full key list is in [`access/README-accessibility.txt`](access/README-accessibility.txt).

## Installing

1. Copy the `access` folder into your game folder, the one that contains
   `SSBC.exe`. The result should be `...\Super Smash Crusade v0.9.5\access\`.
2. Open the game's `event\events.txt` in a text editor. Make a backup copy of
   it first.
3. Add the two lines from [`event/events-addition.txt`](event/events-addition.txt)
   to the very end of `event\events.txt` and save it.
4. Start the game. When you reach the main menu it says "Accessibility mod
   ready".

To turn the mod off, delete those two lines again, or put your backup of
`events.txt` back.

## How it works

The game is made with Game Maker 8.1. Each time the main menu opens it runs
`event\events.txt` as code. The two added lines run `access\init.gml`, which
builds a helper object from the `.gml` files in the `access` folder. That
helper handles the speech and keys.

`access\ssbc_access.dll` is a small speech bridge. Its source is in
`access\src`, and `build.bat` builds it with Visual Studio's 32-bit compiler.
`access\nvdaControllerClient.dll` is NVDA's official client library, which is
LGPL-licensed (see `access\nvdaControllerClient-LICENSE.txt`).

The mod writes `access\log.txt` (what it said, and diagnostics) and
`access\settings.ini` (your F5 and F6 choices). Both are created on your own
computer and aren't part of this repository.

## Reporting problems

Please open an issue on GitHub. Describe what happened, and attach
`access\log.txt` if you can.
