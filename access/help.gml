// User event 9: F2 help for the current screen. Out: acc_ret
var t;
t = "";
if ( room == rm_css && instance_exists ( obj_css_control ) )
  {
  t = "Character select keys. Comma and period: previous and next character. "
    + "Shift with comma or period: jump to the previous or next letter. Home and End: first and last. "
    + "Numbers 1 to 6: choose which player you are setting up. "
    + "Equals: add a CPU. Minus: remove a CPU. "
    + "Left and right brackets: lower and raise the CPU level. "
    + "Semicolon: change alternate form. Apostrophe: change color, or team in team battle. "
    + "Backslash: switch between free for all and team battle. "
    + "Tab: hear every player. F7: rules menu, where up and down choose a rule and left and right change it. "
    + "In classic mode, F7 sets the difficulty and stocks instead. "
    + "Enter: start when ready. Hold Special to go back. ";
  if ( acc_rules )
    t = "Rules menu keys. Up and down arrows: choose a rule. Left and right arrows: change it. F7: close the rules menu. ";
  }
  else
if ( room == rm_sss && instance_exists ( obj_sss_control ) )
  {
  t = "Stage select keys. Comma and period: previous and next stage. "
    + "Shift with comma or period: jump by letter. Home and End: first and last. "
    + "Attack or Enter: start the match on the chosen stage. Grab: turn stage hazards on or off. "
    + "Hold Special to go back. ";
  }
  else
if ( room == rm_classic )
  {
  t = "Classic mode stage screen. Any game button continues. F8 skips to the next stage. Shift F8 goes straight to the final battle. These are only for testing, not normal play. For example, Shift F8 lets you quickly hear custom music added to the music folder. ";
  }
  else
if ( room == rm_main_menu )
  {
  t = "Menu keys. Arrow keys move. Attack or Enter chooses. Special goes back. ";
  }
  else
if ( room == rm_arena )
  {
  t = "Match keys. Tab: everyone's damage and stocks. Enter pauses. "
    + "With auto fight on, the computer also breaks targets, boards platforms, runs the race and fights the final boss. ";
  }
t += "Anywhere: F5 turns auto fight on or off. Shift F5 changes auto fight level. "
  + "F6 turns KO announcements on or off. "
  + "F3 repeats the last thing said. F2 is this help.";
acc_ret = t;
