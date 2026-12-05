// User event 8: build the alphabetical list of unlocked stages (Random first).
// Each entry encodes where the stage sits on the stage select grid:
//   stage * 10000 + page * 100 + row * 10 + column
var tmp, pg, row, col, k, s, i, cell, rnd, nm;
ds_list_clear ( acc_stages );
tmp = ds_list_create();
rnd = -1;
for ( pg = 0 ; pg < sss_pagenum ; pg += 1 )
for ( row = 0 ; row < 6 ; row += 1 )
for ( col = 0 ; col < 10 ; col += 1 )
  {
  k = sss_assign [ col , pg * 6 + row ];
  if ( k <= 0 || k == 9998 ) continue;
  cell = pg * 100 + row * 10 + col;
  if ( k == 9999 )
    {
    if ( rnd < 0 ) rnd = 9999 * 10000 + cell;
    continue;
    }
  if ( k > db_stagenum ) continue;
  nm = db_stagename [ k , 1 ];
  if ( !is_string ( nm ) ) nm = "stage " + string ( k );
  s = string_lower ( nm ) + "|" + string ( k * 10000 + cell );
  ds_list_add ( tmp , s );
  }
ds_list_sort ( tmp , 1 );
if ( rnd >= 0 )
  ds_list_add ( acc_stages , rnd );
for ( i = 0 ; i < ds_list_size ( tmp ) ; i += 1 )
  {
  s = ds_list_find_value ( tmp , i );
  ds_list_add ( acc_stages , real ( string_copy ( s , string_pos ( "|" , s ) + 1 , 12 ) ) );
  }
ds_list_destroy ( tmp );
acc_sss_built = 1;
