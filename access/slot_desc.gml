// User event 4: spoken description of a player slot on character select.
// In: acc_arg_slot   Out: acc_ret
var p, t;
p = acc_arg_slot;
t = "Player " + string ( p + 1 ) + ", ";
if ( global.gs_player [ p ] < 0 )
  {
  acc_ret = t + "off";
  exit;
  }
if ( global.gs_player [ p ] == 0 )
  t += "CPU level " + string ( round ( global.gs_ai [ p ] ) ) + ", ";
  else
  t += "human, ";
acc_arg_char = obj_css_control.chosen_char [ p ];
acc_arg_form = -1;
if ( acc_arg_char > 0 && acc_arg_char < 9999 )
  acc_arg_form = global.gs_form [ p ];
event_user ( 3 );
t += acc_ret;
if ( global.gs_teams )
  {
  switch ( global.gs_team [ p ] )
    {
    case 0: t += ", red team"; break;
    case 1: t += ", blue team"; break;
    case 2: t += ", green team"; break;
    case 3: t += ", yellow team"; break;
    case 4: t += ", black team"; break;
    }
  }
acc_ret = t;
