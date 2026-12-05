// User event 14: Tab during a match - every fighter's damage and stocks (or score).
// Out: acc_ret
var i, t, f, s;
s = "";
for ( i = 0 ; i < 6 ; i += 1 )
  {
  if ( global.gs_player [ i ] < 0 ) continue;
  if ( global.gs_character [ i ] <= 0 ) continue;
  f = obj_game_control.fighter_slot [ i , 0 ];
  acc_arg_slot = i;
  event_user ( 15 );
  t = acc_ret;
  if ( global.gs_rules == "Stock" && obj_score_control.stocks [ i ] <= 0 )
    t += ", out";
    else
    {
    if ( f > 0 )
      {
      if ( instance_exists ( f ) )
        t += ", " + string ( round ( f.percent ) ) + " percent";
      }
    if ( global.gs_rules == "Stock" )
      {
      if ( obj_score_control.stocks [ i ] == 1 )
        t += ", 1 stock";
        else
        t += ", " + string ( obj_score_control.stocks [ i ] ) + " stocks";
      }
      else
      t += ", score " + string ( obj_score_control.points [ i ] );
    }
  s += t + ". ";
  }
if ( s == "" ) s = "No fighter information yet.";
// Race to the Finish: how far along, and the time left in Classic.
if ( global.gs_rules == "RTTF" && global.exit_point > 0 && instance_exists ( player ) )
  {
  t = "Race, " + string ( max ( 0 , min ( 100 , round ( 100 * player.x / global.exit_point ) ) ) ) + " percent of the way";
  if ( global.gs_gamemode == "Classic" )
    t += ", " + string ( obj_game_control.t_minutes * 60 + obj_game_control.t_seconds ) + " seconds left";
  s = t + ". " + s;
  }
acc_ret = s;
