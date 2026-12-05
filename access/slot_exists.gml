// User event 5: does this player slot exist on the current character select screen?
// In: acc_arg_slot   Out: acc_ret (1 or 0)
var p;
p = acc_arg_slot;
acc_ret = 0;
with ( obj_css_playerbox )
  {
  if ( number == p )
    other.acc_ret = 1;
  }
