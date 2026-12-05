// User event 13: during a match, notice KOs and (if F6 announcements are on) say them.
// Kept in its own event so a problem here can never stop the rest of the mod.
var i, s, killer, k;
if ( !acc_m_init )
  {
  for ( i = 0 ; i < 6 ; i += 1 )
    {
    acc_m_falls [ i ] = obj_score_control.falls [ i ];
    acc_m_kos [ i ] = obj_score_control.kos [ i ];
    }
  acc_m_init = 1;
  exit;
  }

killer = -1;
for ( i = 0 ; i < 6 ; i += 1 )
  {
  if ( obj_score_control.kos [ i ] > acc_m_kos [ i ] )
    killer = i;
  acc_m_kos [ i ] = obj_score_control.kos [ i ];
  }

for ( i = 0 ; i < 6 ; i += 1 )
  {
  if ( obj_score_control.falls [ i ] > acc_m_falls [ i ] )
    {
    acc_m_falls [ i ] = obj_score_control.falls [ i ];
    if ( acc_matchsay )
      {
      acc_arg_slot = i;
      event_user ( 15 );
      s = acc_ret + " is KO'd";
      if ( killer >= 0 && killer != i )
        {
        acc_arg_slot = killer;
        event_user ( 15 );
        s += " by " + acc_ret;
        }
      if ( global.gs_rules == "Stock" )
        {
        k = obj_score_control.stocks [ i ];
        if ( k <= 0 )
          s += ", and is out";
          else
        if ( k == 1 )
          s += ", 1 stock left";
          else
          s += ", " + string ( k ) + " stocks left";
        }
      acc_last = s + ".";
      external_call ( global.acc_sp , acc_last , 0 );
      }
    }
  }
