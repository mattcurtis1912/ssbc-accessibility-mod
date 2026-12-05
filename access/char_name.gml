// User event 3: character name.
// In:  acc_arg_char (character id, 9999 = random), acc_arg_form (alternate form, -1 = ignore)
// Out: acc_ret
var c, f, n, fn;
c = acc_arg_char;
f = acc_arg_form;
if ( c == 9999 )
  {
  acc_ret = "Random";
  exit;
  }
if ( c <= 0 || c > db_charnum )
  {
  acc_ret = "no character";
  exit;
  }
n = db_charname [ c , 0 ];
if ( !is_string ( n ) ) n = "";
if ( n == "" ) n = db_charname [ c , 3 ];
if ( !is_string ( n ) ) n = "";
if ( n == "" ) n = db_charname [ c , 1 ];
if ( !is_string ( n ) ) n = "character " + string ( c );
acc_ret = n;
if ( f >= 0 && db_charforms [ c ] > 1 )
  {
  fn = db_charname [ c , 2 + f * 3 ];
  if ( !is_string ( fn ) ) fn = "";
  if ( fn == "" ) fn = db_charname [ c , 3 + f * 3 ];
  if ( !is_string ( fn ) ) fn = "";
  if ( fn != "" && fn != n )
    acc_ret = n + ", form " + string ( f + 1 ) + " of " + string ( db_charforms [ c ] ) + ", " + fn;
    else
    acc_ret = n + ", form " + string ( f + 1 ) + " of " + string ( db_charforms [ c ] );
  }
