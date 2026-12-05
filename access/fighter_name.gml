// User event 15: short spoken name of the fighter in a slot during a match.
// Adds "player N" when two fighters are the same character, and "you" for human players.
// In: acc_arg_slot   Out: acc_ret
var p, i, c, dup, n;
p = acc_arg_slot;
c = global.gs_character [ p ];
acc_arg_char = c;
acc_arg_form = -1;
event_user ( 3 );
n = acc_ret;
dup = 0;
for ( i = 0 ; i < 6 ; i += 1 )
  {
  if ( i != p && global.gs_player [ i ] >= 0 && global.gs_character [ i ] == c )
    dup = 1;
  }
if ( dup )
  n += " player " + string ( p + 1 );
if ( global.gs_player [ p ] > 0 )
  n += ", you";
acc_ret = n;
