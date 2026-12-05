// User event 10: move through a character or stage list.
// In:  acc_jlist (ds_list), acc_jkind (0 characters, 1 stages), acc_jpos (current, -1 = none),
//      acc_jdir (-1 previous, 1 next, -2 first, 2 last), acc_jletter (1 = jump by first letter)
// Out: acc_jpos
var n, pos, l0, l;
n = ds_list_size ( acc_jlist );
pos = acc_jpos;
if ( n <= 0 )
  {
  acc_jpos = -1;
  exit;
  }
if ( acc_jdir == -2 )
  pos = 0;
  else
if ( acc_jdir == 2 )
  pos = n - 1;
  else
if ( !acc_jletter )
  {
  pos += acc_jdir;
  if ( pos < 0 ) pos = n - 1;
  if ( pos >= n ) pos = 0;
  }
  else
  {
  l0 = "";
  if ( pos >= 0 )
    {
    acc_arg_item = ds_list_find_value ( acc_jlist , pos );
    event_user ( 11 );
    l0 = acc_letter;
    }
  l = l0;
  repeat ( n )
    {
    pos += acc_jdir;
    if ( pos < 0 ) pos = n - 1;
    if ( pos >= n ) pos = 0;
    acc_arg_item = ds_list_find_value ( acc_jlist , pos );
    event_user ( 11 );
    l = acc_letter;
    if ( l != l0 ) break;
    }
  // Going backwards lands on the last entry of the earlier letter: step to its first entry.
  if ( acc_jdir < 0 )
    {
    repeat ( n )
      {
      if ( pos <= 0 ) break;
      acc_arg_item = ds_list_find_value ( acc_jlist , pos - 1 );
      event_user ( 11 );
      if ( acc_letter != l ) break;
      pos -= 1;
      }
    }
  }
acc_jpos = pos;
