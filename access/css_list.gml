// User event 7: build the alphabetical list of selectable characters (Random first).
var tmp, cx, cy, cid, s, i, has_random;
ds_list_clear ( acc_chars );
tmp = ds_list_create();
has_random = 0;
for ( cy = 0 ; cy < cssdef_h ; cy += 1 )
for ( cx = 0 ; cx < cssdef_w ; cx += 1 )
  {
  cid = cssdef_i [ cx , cy ];
  if ( cid == 9999 )
    {
    has_random = 1;
    continue;
    }
  if ( cid <= 0 || cid > db_charnum ) continue;
  if ( db_charunlock [ cid ] < 1 ) continue;
  acc_arg_char = cid;
  acc_arg_form = -1;
  event_user ( 3 );
  s = string_lower ( acc_ret ) + "|" + string ( cid );
  if ( ds_list_find_index ( tmp , s ) < 0 )
    ds_list_add ( tmp , s );
  }
ds_list_sort ( tmp , 1 );
if ( has_random )
  ds_list_add ( acc_chars , 9999 );
for ( i = 0 ; i < ds_list_size ( tmp ) ; i += 1 )
  {
  s = ds_list_find_value ( tmp , i );
  ds_list_add ( acc_chars , real ( string_copy ( s , string_pos ( "|" , s ) + 1 , 10 ) ) );
  }
ds_list_destroy ( tmp );
acc_css_built = 1;
