Smash Crusade Accessibility Mod
===============================

DISCLAIMER
  I do not own Super Smash Bros. Crusade, Super Smash Bros., or any of the
  characters, stages, music or other content in them. Super Smash Bros.
  Crusade is a fan game by its own developers, and every character and
  series in it belongs to its respective owners, including Nintendo.
  This mod is unofficial and is not affiliated with or endorsed by any of
  them. It is free, non-commercial, and made only to help blind players
  play the game better. It does not include the game or any of its files.

Speaks through NVDA. If NVDA is not running it tries JAWS, then the built-in
Windows voice. The game itself (SSBC.exe) is not changed.

The mod starts the first time you reach the main menu and says
"Accessibility mod ready". Changes to the mod's files only take effect after
restarting the game.


KEYS THAT WORK EVERYWHERE
  F2         Hear the keys for the current screen.
  F3         Repeat the last thing said.
  F5         Auto fight on or off. While on, the computer plays for you in
             every match (Versus, Classic, and the other modes). Press F5
             again at any time, even mid-match, to take back control.
  Shift+F5   Change the auto fight level (1 to 10, starts at 9).
  F6         Match announcements on or off (off at first). When on, every
             KO is read out, for example "Mario is KO'd by Pikachu, 2 stocks
             left". F6 and the auto fight level are remembered next time.
             In Classic, auto fight also plays the bonus stages (Break the
             Targets, Board the Platforms) and the final boss. If the
             computer gets stuck, the mod moves it next to the next target,
             platform or boss, and after about 15 seconds without progress it
             finishes that target or platform for it.
             In Race to the Finish it runs right toward the exit, and if it
             stops getting further it is moved ahead onto solid ground. With
             10 seconds left it is moved to the exit.
             With F6 on, the bonus stages also say how many targets or
             platforms are left; the race says a quarter, halfway, three
             quarters, and 30 and 10 seconds left.
  (Do not use F1: it opens the game's own help window.)


DURING A MATCH
  Tab        Everyone's damage percent and stocks (or score in time matches).
             In Race to the Finish it starts with how far along you are and
             the time left.
             Works whether F6 announcements are on or off.


MENUS
  Arrow keys move, Attack (S) or Enter chooses, Special (D) goes back.
  Each item is read with its description. Settings also read their value,
  for example "Music volume, 80 percent".


CHARACTER SELECT
  Comma / Period          Previous / next character (alphabetical, Random first).
                          The character is picked right away.
  Shift+Comma / Period    Jump to the previous / next letter.
  Home / End              First / last character.
  1 to 6                  Choose which player you are setting up.
  Equals (or keypad +)    Add a CPU player (Versus only). It starts as Random,
                          and the keys above now set up that CPU.
  Minus (or keypad -)     Remove a CPU: the selected player if it is a CPU,
                          otherwise the last CPU added.
  [ and ]                 Lower / raise the selected CPU's level.
  Semicolon               Next alternate form (Shift: previous).
  Apostrophe              Next color, or next team in team battle (Shift: previous).
  Backslash               Switch between free for all and team battle.
  Tab                     Hear every player and whether you are ready.
  F7                      Rules menu (Versus only). Up and down arrows choose a
                          rule, left and right arrows change it, F7 closes it.
                          Rules: match type (stock, time, coin, deathmatch,
                          king of the ring), stock or time limit, time limit
                          for stock matches, Final Smash, stage hazards, item
                          frequency, damage ratio, player tags, game speed,
                          friendly fire, pausing, score display, and all items
                          on or off. Only rules that apply to the current
                          match type are offered.
                          In Classic mode, F7 instead sets the difficulty
                          (very easy, easy, normal, hard, very hard) and the
                          number of stocks (1 to 5).
  Enter                   Start the match once it says "Ready to fight".
  Hold Special (D)        Go back.


CLASSIC MODE STAGE SCREEN
  Before each stage the mod says which stage it is and who you face.
  Any game button   Continue.
  F8                Skip to the next stage.
  Shift+F8          Go straight to the final battle.
  These two keys are only meant for testing, not for normal play. The game
  is very customizable: for example, if you add your own songs to the
  game's music folder (such as music\masterhand for the final battle),
  Shift+F8 lets you hear them without playing the whole run first.


STAGE SELECT
  Comma / Period          Previous / next stage (alphabetical, Random first).
  Shift+Comma / Period    Jump by letter.     Home / End: first / last.
  Attack (S) or Enter     Fight on the chosen stage.
  Grab (W)                Stage hazards on / off.
  Tab                     Hear the chosen stage and hazard setting.


TURNING IT OFF
  Run accessibility-uninstall.bat in the game folder. Or delete the two
  lines mentioning the accessibility mod from event\events.txt. The
  installer saves an untouched copy as event\events.txt.original-backup.


FILES
  access\init.gml and the other .gml files   the mod's code (plain text)
  access\ssbc_access.dll                     speech bridge (source in access\src)
  access\nvdaControllerClient.dll            NVDA's official client library (LGPL)
  access\log.txt                             what the mod said, for troubleshooting
