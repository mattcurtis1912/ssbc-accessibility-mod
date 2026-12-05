// User event 12: accessible rules menu (same rules and limits as the game's own rules screen).
// In:  acc_rule (0-13), acc_rmode (0 = describe, 1 = change), acc_rdir (-1 left / 1 right, for change)
// Out: acc_ret (name and value, "" when the rule does not apply to the current rule type),
//      acc_ret2 (short explanation)
var r, d, t, h, i, n, on, rt;
r = acc_rule;
d = acc_rdir;
rt = global.gs_rules;

// Classic mode character select: difficulty and stocks (the same as the boxes on screen).
if ( instance_exists ( obj_css_classicbox ) )
  {
  if ( acc_rmode == 1 )
    {
    if ( r == 0 )
      {
      global.gs_difficulty = max ( 0 , min ( 10 , global.gs_difficulty + d * 2.5 ) );
      with ( obj_css_classicbox )
        c2_reload = 1;
      }
    if ( r == 1 )
      global.gs_stocks = max ( 1 , min ( 5 , global.gs_stocks + d ) );
    }
  t = "";
  h = "";
  if ( r == 0 )
    {
    switch ( floor ( global.gs_difficulty / 2.5 ) )
      {
      case 0: t = "very easy"; break;
      case 1: t = "easy"; break;
      case 2: t = "normal"; break;
      case 3: t = "hard"; break;
      default: t = "very hard"; break;
      }
    t = "Difficulty, " + t;
    h = "Harder means stronger opponents and a different set of stages.";
    }
  if ( r == 1 )
    {
    t = "Stocks, " + string ( global.gs_stocks );
    h = "Lives for the whole run, 1 to 5.";
    }
  acc_ret = t;
  acc_ret2 = h;
  exit;
  }

if ( acc_rmode == 1 )
  {
  switch ( r )
    {
    case 0:
      if ( d > 0 )
        {
        switch ( rt )
          {
          case "Stock": global.gs_rules = "Time"; break;
          case "Time": global.gs_rules = "Coin"; break;
          case "Coin": global.gs_rules = "DM"; break;
          case "DM": global.gs_rules = "KotR"; break;
          default: global.gs_rules = "Stock"; break;
          }
        }
        else
        {
        switch ( rt )
          {
          case "Stock": global.gs_rules = "KotR"; break;
          case "Time": global.gs_rules = "Stock"; break;
          case "Coin": global.gs_rules = "Time"; break;
          case "DM": global.gs_rules = "Coin"; break;
          case "KotR": global.gs_rules = "DM"; break;
          default: global.gs_rules = "Stock"; break;
          }
        }
      break;
    case 1:
      if ( rt == "Stock" || rt == "Stamina" )
        global.gs_stocks = max ( 1 , min ( 99 , global.gs_stocks + d ) );
      if ( rt == "Time" || rt == "Coin" || rt == "KotR" )
        global.gs_timelimit = max ( 1 , min ( 99 , global.gs_timelimit + d ) );
      if ( rt == "DM" )
        global.gs_dmlimit = max ( 1 , min ( 99 , global.gs_dmlimit + d ) );
      break;
    case 2:
      if ( rt == "Stock" )
        global.gs_cross_stocktime = !global.gs_cross_stocktime;
      if ( rt == "Stamina" )
        global.gs_staminadefault = max ( 10 , min ( 3000 , global.gs_staminadefault + d * 10 ) );
      break;
    case 3:
      if ( rt == "Stock" && global.gs_cross_stocktime == 1 )
        global.gs_timelimit = max ( 1 , min ( 99 , global.gs_timelimit + d ) );
      break;
    case 4:
      if ( d > 0 )
        {
        if ( global.gs_fs == 0 )
          {
          global.gs_fs = 1;
          global.gs_fs_charge = 50;
          }
          else
        if ( global.gs_fs_charge < 900 )
          global.gs_fs_charge += 10;
        }
        else
      if ( global.gs_fs == 1 )
        {
        if ( global.gs_fs_charge > 50 )
          global.gs_fs_charge -= 10;
          else
          global.gs_fs = 0;
        }
      break;
    case 5:
      global.gs_hazard = !global.gs_hazard;
      break;
    case 6:
      global.gs_items += d;
      if ( global.gs_items > 5 ) global.gs_items = 0;
      if ( global.gs_items < 0 ) global.gs_items = 5;
      break;
    case 7:
      global.gs_damage_ratio = max ( 50 , min ( 200 , global.gs_damage_ratio + d * 5 ) );
      break;
    case 8:
      global.gs_tagdisplay = !global.gs_tagdisplay;
      break;
    case 9:
      if ( d > 0 )
        {
        switch ( global.gs_game_speed )
          {
          case 60: global.gs_game_speed = 30; break;
          case 30: global.gs_game_speed = 50; break;
          case 50: global.gs_game_speed = 60; break;
          }
        }
        else
        {
        switch ( global.gs_game_speed )
          {
          case 60: global.gs_game_speed = 50; break;
          case 30: global.gs_game_speed = 60; break;
          case 50: global.gs_game_speed = 30; break;
          }
        }
      break;
    case 10:
      team_attack = !team_attack;
      global.gs_team_attack = team_attack;
      break;
    case 11:
      global.gs_can_pause = !global.gs_can_pause;
      break;
    case 12:
      if ( rt != "Coin" && rt != "DM" && rt != "KotR" )
        global.gs_display_score = !global.gs_display_score;
      break;
    case 13:
      for ( i = 1 ; i <= db_itemnum ; i += 1 )
        {
        if ( db_itemunlock [ i ] >= 0 )
          db_itemunlock [ i ] = ( d > 0 );
        }
      break;
    }
  rt = global.gs_rules;
  }

// Describe.
t = "";
h = "";
switch ( r )
  {
  case 0:
    switch ( rt )
      {
      case "Stock": t = "Stock"; h = "Last one standing wins."; break;
      case "Time": t = "Time"; h = "KO as many opponents as you can."; break;
      case "Coin": t = "Coin"; h = "Gather as many coins as possible."; break;
      case "Stamina": t = "Stamina"; h = "Don't get hit."; break;
      case "DM": t = "Deathmatch"; h = "First to KO a set number of opponents wins."; break;
      case "KotR": t = "King of the Ring"; h = "Stay in the highlighted zone as long as you can."; break;
      default: t = string ( rt ); break;
      }
    t = "Match type, " + t;
    break;
  case 1:
    if ( rt == "Stock" || rt == "Stamina" )
      {
      t = "Stock limit, " + string ( global.gs_stocks );
      h = "Lives each player has.";
      }
    if ( rt == "Time" || rt == "Coin" || rt == "KotR" )
      t = "Time limit, " + string ( global.gs_timelimit ) + " minutes";
    if ( rt == "DM" )
      t = "KOs to win, " + string ( global.gs_dmlimit );
    break;
  case 2:
    if ( rt == "Stock" )
      {
      if ( global.gs_cross_stocktime == 1 ) t = "Time limit, on"; else t = "Time limit, off";
      h = "Whether a stock match also ends after a set time.";
      }
    if ( rt == "Stamina" )
      t = "Stamina value, " + string ( global.gs_staminadefault );
    break;
  case 3:
    if ( rt == "Stock" && global.gs_cross_stocktime == 1 )
      t = "Minutes, " + string ( global.gs_timelimit );
    break;
  case 4:
    if ( global.gs_fs == 0 ) t = "Final Smash, off"; else t = "Final Smash, on, power needed " + string ( global.gs_fs_charge );
    h = "Right turns it on and raises the power needed. Left lowers it, then turns it off.";
    break;
  case 5:
    if ( global.gs_hazard ) t = "Stage hazards, on"; else t = "Stage hazards, off";
    break;
  case 6:
    switch ( global.gs_items )
      {
      case 0: t = "Item frequency, none"; break;
      case 1: t = "Item frequency, very low"; break;
      case 2: t = "Item frequency, low"; break;
      case 3: t = "Item frequency, normal"; break;
      case 4: t = "Item frequency, high"; break;
      case 5: t = "Item frequency, very high"; break;
      }
    break;
  case 7:
    t = "Damage ratio, " + string ( global.gs_damage_ratio ) + " percent";
    h = "The bigger the value, the farther fighters fly.";
    break;
  case 8:
    if ( global.gs_tagdisplay ) t = "Player tags, on"; else t = "Player tags, off";
    break;
  case 9:
    switch ( global.gs_game_speed )
      {
      case 60: t = "Game speed, normal"; break;
      case 50: t = "Game speed, 83 percent"; break;
      case 30: t = "Game speed, half"; break;
      default: t = "Game speed, " + string ( global.gs_game_speed ); break;
      }
    break;
  case 10:
    if ( team_attack ) t = "Friendly fire, on"; else t = "Friendly fire, off";
    h = "In team battles, whether teammates can hurt each other.";
    break;
  case 11:
    if ( global.gs_can_pause ) t = "Pausing, allowed"; else t = "Pausing, disabled";
    break;
  case 12:
    if ( rt != "Coin" && rt != "DM" && rt != "KotR" )
      {
      if ( global.gs_display_score ) t = "Score display, on"; else t = "Score display, off";
      }
    break;
  case 13:
    n = 0;
    on = 0;
    for ( i = 1 ; i <= db_itemnum ; i += 1 )
      {
      if ( db_itemunlock [ i ] >= 0 )
        {
        n += 1;
        if ( db_itemunlock [ i ] == 1 ) on += 1;
        }
      }
    t = "Items switched on, " + string ( on ) + " of " + string ( n );
    h = "Right turns every item on, left turns every item off.";
    break;
  }
acc_ret = t;
acc_ret2 = h;
