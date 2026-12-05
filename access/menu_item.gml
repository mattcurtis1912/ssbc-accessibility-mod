// User event 6: name (and current value) of a main-menu item.
// In: acc_arg_screen, acc_arg_item   Out: acc_ret ("" when unknown)
var s, i, nm;
s = acc_arg_screen;
i = acc_arg_item;
nm = "";
switch ( s )
  {
  case 0: // Main menu
    switch ( i )
      {
      case 0: nm = "Crusade, versus mode"; break;
      case 1: nm = "Solo"; break;
      case 2: nm = "Online"; break;
      case 3: nm = "Options"; break;
      case 4: nm = "Data"; break;
      }
    break;
  case 1: // Options
    switch ( i )
      {
      case -1: nm = "Music volume " + string ( round ( obj_menu.tmp_volume ) ) + " percent"; break;
      case -2: nm = "Sound effects volume " + string ( round ( obj_menu.tmp_volume ) ) + " percent"; break;
      case 0:
        nm = "Air dodge type, ";
        switch ( def_airdodge )
          {
          case 0: nm += "Brawl"; break;
          case 1: nm += "Melee"; break;
          case 2: nm += "Crusade"; break;
          case 3: nm += "Ultimate"; break;
          }
        break;
      case 1:
        if ( global.gs_tagdisplay ) nm = "Player tags, on"; else nm = "Player tags, off";
        break;
      case 2: nm = "Graphics options"; break;
      case 3: nm = "Music volume, " + string ( round ( bgm_volume * 100 ) ) + " percent"; break;
      case 4: nm = "Sound effects volume, " + string ( round ( sfx_volume * 100 ) ) + " percent"; break;
      case 5: nm = "Controls"; break;
      }
    break;
  case 2: // Controls - choose player
    nm = "Player " + string ( i + 1 );
    break;
  case 5: // Data
    switch ( i )
      {
      case 0: nm = "Nametags"; break;
      case 1: nm = "Versus records"; break;
      case 2: nm = "Miscellaneous records"; break;
      case 3: nm = "Special notifications"; break;
      case 4: nm = "Links"; break;
      }
    break;
  case 8: // Solo
    switch ( i )
      {
      case 0: nm = "Classic"; break;
      case 1: nm = "Training"; break;
      case 2: nm = "Stadium"; break;
      case 3: nm = "Events"; break;
      }
    break;
  case 9: // Stadium
    switch ( i )
      {
      case 0: nm = "Break the Targets"; break;
      case 1: nm = "Board the Platforms"; break;
      case 2: nm = "Multi-Man Crusade"; break;
      }
    break;
  case 10: // Multi-Man
    switch ( i )
      {
      case 0: nm = "10-Man Crusade"; break;
      case 1: nm = "100-Man Crusade"; break;
      case 2: nm = "3-Minute Crusade"; break;
      case 3: nm = "15-Minute Crusade"; break;
      case 4: nm = "Endless Crusade"; break;
      case 5: nm = "Cruel Crusade"; break;
      }
    break;
  case 14: // Event matches
    with ( obj_menu )
      {
      nm = event_name [ i ];
      if ( !is_string ( nm ) ) nm = "Event " + string ( i + 1 );
      }
    break;
  case 15: // Graphics options
    switch ( i )
      {
      case 0: nm = "Shadows"; break;
      case 1: nm = "Reflections"; break;
      case 2: nm = "Backgrounds"; break;
      case 3: nm = "Particles"; break;
      case 4: nm = "Visual effects"; break;
      case 5: nm = "V-Sync"; break;
      }
    break;
  case 30: // Links
    switch ( i )
      {
      case 0: nm = "Official download page"; break;
      case 1: nm = "Discord server"; break;
      case 2: nm = "Mizuumi wiki"; break;
      case 3: nm = "Online play tutorial"; break;
      }
    break;
  }
acc_ret = nm;
