// User event 0: put a player's token on a character, exactly like dragging it there.
// In: acc_arg_slot, acc_arg_char (character id, or 9999 for random)
var p, cid, cx, cy, h, v;
p = acc_arg_slot;
cid = acc_arg_char;
with ( obj_css_control )
  {
  // Make sure no hand is holding this token.
  for ( h = 0 ; h < 6 ; h += 1 )
    {
    if ( hand_grabbed [ h ] == p || hand_grabbed [ h ] == -2 - p )
      hand_grabbed [ h ] = -1;
    }
  marker_picked [ p ] = 0;
  chosen_char [ p ] = cid;

  // Move the token onto the portrait.
  cx = -1;
  cy = -1;
  for ( h = 0 ; h < css_w ; h += 1 )
  for ( v = 0 ; v < css_h ; v += 1 )
    {
    if ( cssdef_i [ h , v ] == cid )
      {
      cx = h;
      cy = v;
      }
    }
  if ( cx >= 0 )
    {
    marker_x [ p ] = css_x + mug_w * cx + mug_w / 2;
    marker_y [ p ] = css_y + mug_h * cy + mug_h / 2;
    switch ( p )
      {
      case 0: marker_x [ p ] -= mug_w / 3; marker_y [ p ] -= mug_h / 3; break;
      case 1: marker_y [ p ] -= mug_h / 3; break;
      case 2: marker_x [ p ] += mug_w / 3; marker_y [ p ] -= mug_h / 3; break;
      case 3: marker_x [ p ] -= mug_w / 3; marker_y [ p ] += mug_h / 3; break;
      case 4: marker_y [ p ] += mug_h / 3; break;
      case 5: marker_x [ p ] += mug_w / 3; marker_y [ p ] += mug_h / 3; break;
      }
    mug_shine [ cx , cy ] = -12;
    }

  // Same setup the game does when a token lands on a new portrait.
  if ( cid > 0 )
    {
    fighter_load_settings ( cid , p , 0 );
    global.gs_form [ p ] = 0;
    if ( global.gs_teams )
      palette_pick_team_slot ( p );
      else
      palette_pick_free_slot ( p , db_charname [ cid , 1 ] );
    pbust_reload [ p ] = 1;
    }
  }
