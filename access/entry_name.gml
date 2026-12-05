// User event 11: spoken name and first letter of a list entry.
// In: acc_arg_item (entry), acc_jkind (0 = character list, 1 = stage list)
// Out: acc_ret (name), acc_letter (lower-case first letter, "*" for Random)
var e;
e = acc_arg_item;
if ( acc_jkind == 0 )
  {
  acc_arg_char = e;
  acc_arg_form = -1;
  event_user ( 3 );
  if ( e == 9999 )
    acc_letter = "*";
    else
    acc_letter = string_lower ( string_char_at ( acc_ret , 1 ) );
  exit;
  }
e = floor ( e / 10000 );
if ( e == 9999 )
  {
  acc_ret = "Random stage";
  acc_letter = "*";
  exit;
  }
acc_ret = db_stagename [ e , 1 ];
if ( !is_string ( acc_ret ) ) acc_ret = "stage " + string ( e );
acc_letter = string_lower ( string_char_at ( acc_ret , 1 ) );
