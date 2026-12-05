// User event 1: Break the Targets, Board the Platforms and boss fights (Master Hand and friends).
// - Counts what is left and, when F6 announcements are on, says it.
// - While auto fight is on, the game's own computer player only goes after other fighters, so
//   here it is pointed at the nearest target or platform instead. If it makes no progress for a
//   while it is moved next to the goal, and if that still does not work, the goal is finished
//   for it. Against a boss it is moved next to the boss whenever it stops doing damage.
//   In Race to the Finish it is given a goal that keeps moving ahead of it, to the right, and is
//   moved forward onto solid ground when it stops making progress.
var mode, left, i, inst, g, gx, gy, best, d, dmg, lb, rb, cs, ok, s, st, side, done, en, ei, drove, ey;
var ex, tl, cx, yy, bd, q;
mode = 0;
if ( global.gs_rules == "Targets" ) mode = 1;
if ( global.gs_rules == "Platforms" ) mode = 2;
if ( global.gs_rules == "MasterHand" || global.gs_rules == "CustomBoss" ) mode = 3;
if ( global.gs_rules == "RTTF" ) mode = 4;
if ( instance_exists ( obj_classic ) )
  {
  cs = obj_classic.current_stage;
  if ( cs >= 0 )
    {
    if ( cs < obj_classic.stage_num )
      {
      if ( obj_classic.stage_type [ cs , 0 ] == 10 )
        mode = 3;
      }
    }
  }
if ( mode != acc_g_mode )
  {
  acc_g_mode = mode;
  acc_g_left = -1;
  acc_g_timer = 0;
  acc_g_moved = 0;
  acc_g_dmg = -1;
  acc_g_log = 0;
  acc_g_best = -999999;
  }
if ( mode == 0 )
  exit;

// ---- Race to the Finish: progress and time ----
ex = 0;
tl = 999;
if ( mode == 4 )
  {
  ex = global.exit_point;
  if ( ex <= 0 ) exit;
  if ( !instance_exists ( obj_game_control ) ) exit;
  if ( global.gs_gamemode == "Classic" )
    tl = obj_game_control.t_minutes * 60 + obj_game_control.t_seconds;
  left = 0;
  if ( instance_exists ( player ) )
    left = max ( 0 , round ( ex - player.x ) );
  q = floor ( 4 * ( 1 - left / ex ) );
  if ( acc_g_left < 0 || q < acc_g_left )
    acc_g_left = q;
  if ( q > acc_g_left )
    {
    acc_g_left = q;
    if ( acc_matchsay && q >= 1 && q <= 3 )
      {
      if ( q == 1 ) s = "A quarter of the way.";
      if ( q == 2 ) s = "Halfway there.";
      if ( q == 3 ) s = "Three quarters of the way.";
      acc_last = s;
      external_call ( global.acc_sp , acc_last , 0 );
      }
    }
  if ( string ( obj_game_control.state_type ) == "idle" && ( tl == 30 || tl == 10 ) && tl != acc_g_dmg )
    {
    acc_g_dmg = tl;
    if ( acc_matchsay )
      {
      acc_last = string ( tl ) + " seconds left.";
      external_call ( global.acc_sp , acc_last , 0 );
      }
    }
  }

// ---- What is left ----
left = 0;
if ( mode == 1 )
  left = instance_number ( obj_target );
if ( mode == 2 )
  {
  with ( obj_boardplatform )
    {
    if ( !checked )
      left += 1;
    }
  }
if ( mode == 1 || mode == 2 )
  {
  if ( acc_g_left >= 0 && left < acc_g_left )
    {
    acc_g_timer = 0;
    acc_g_moved = 0;
    if ( acc_matchsay )
      {
      if ( mode == 1 )
        {
        if ( left == 0 ) s = "All targets broken!";
          else
        if ( left == 1 ) s = "1 target left.";
          else
        s = string ( left ) + " targets left.";
        }
        else
        {
        if ( left == 0 ) s = "All platforms boarded!";
          else
        if ( left == 1 ) s = "1 platform left.";
          else
        s = string ( left ) + " platforms left.";
        }
      acc_last = s;
      external_call ( global.acc_sp , acc_last , 0 );
      }
    }
  acc_g_left = left;
  }
if ( mode == 3 )
  {
  // Boss: any change in the computer side's damage counts as progress.
  dmg = 0;
  with ( obj_hand )
    dmg += percent;
  with ( player )
    {
    if ( number >= 1 && number <= 6 )
      {
      if ( global.gs_player [ number - 1 ] != 1 )
        dmg += percent + stamina;
      }
    }
  if ( dmg != acc_g_dmg )
    {
    acc_g_dmg = dmg;
    acc_g_timer = 0;
    acc_g_moved = 0;
    }
  }

if ( !acc_af )
  exit;

// The race clock only runs once the countdown is over.
if ( mode == 4 )
  {
  if ( string ( obj_game_control.state_type ) != "idle" )
    exit;
  }
acc_g_timer += 1;
acc_g_log += 1;
done = 0;
drove = 0;
for ( i = 0 ; i < 6 ; i += 1 )
  {
  inst = acc_af_inst [ i ];
  if ( inst < 0 ) continue;
  if ( !instance_exists ( inst ) ) continue;
  if ( inst.input_method != 0 ) continue;
  drove += 1;

  // ---- Pick the goal ----
  g = noone;
  if ( mode == 1 )
    {
    with ( inst )
      g = instance_nearest ( x , y , obj_target );
    }
  if ( mode == 2 )
    {
    best = 999999;
    with ( obj_boardplatform )
      {
      if ( !checked )
        {
        d = point_distance ( x , y , inst.x , inst.y );
        if ( d < best )
          {
          best = d;
          g = id;
          }
        }
      }
    }
  if ( mode == 3 )
    {
    // The game only picks an enemy that is close enough, so a far-off boss is never chosen.
    // Pick the nearest computer-side fighter ourselves and keep it as the enemy.
    // Master Hand and Crazy Hand are not fighters but their own object (obj_hand).
    best = 999999;
    with ( obj_hand )
      {
      if ( string ( state_type ) != "death" )
        {
        attack_type = "none";
        d = point_distance ( x , y , inst.x , inst.y );
        if ( d < best )
          {
          best = d;
          g = id;
          }
        }
      }
    // Other bosses are fighters on the computer side.
    if ( g < 100000 )
    with ( player )
      {
      if ( id != inst && number >= 1 && number <= 6 )
        {
        if ( global.gs_player [ number - 1 ] != 1 && string ( state_type ) != "out" )
          {
          d = point_distance ( x , y , inst.x , inst.y );
          if ( d < best )
            {
            best = d;
            g = id;
            }
          }
        }
      }
    if ( g >= 100000 )
      {
      inst.e_obj = g;
      inst.enemy = g;
      }
      else
    if ( acc_g_log >= 180 )
      {
      s = "goal mode 3: no boss found. hands " + string ( instance_number ( obj_hand ) ) + ". players:";
      with ( player )
        s += " [" + string ( number ) + " " + object_get_name ( object_index ) + " team " + string ( team ) + " at " + string ( round ( x ) ) + "," + string ( round ( y ) ) + " " + string ( state_type ) + "]";
      global.acc_log = file_text_open_append ( "access/log.txt" );
      file_text_write_string ( global.acc_log , s );
      file_text_writeln ( global.acc_log );
      file_text_close ( global.acc_log );
      }
    }
  if ( mode == 4 )
    {
    // An invisible goal that stays ahead of the fighter, so the computer player runs right
    // (and jumps over walls the way it does when chasing an opponent).
    if ( acc_g_goal >= 100000 )
      {
      if ( !instance_exists ( acc_g_goal ) )
        acc_g_goal = -1;
      }
    if ( acc_g_goal < 100000 )
      {
      acc_g_goal = instance_create ( inst.x , inst.y , acc_goal_obj );
      with ( acc_g_goal )
        {
        moving_object = 0;
        _visible = 0;
        }
      }
    g = acc_g_goal;
    g.x = min ( ex + 64 , inst.x + 240 );
    g.y = inst.y - 8;
    // Progress: a new furthest point. A much smaller x means the race started again.
    if ( inst.x < acc_g_best - 600 )
      acc_g_best = inst.x;
    if ( inst.x > acc_g_best + 16 )
      {
      acc_g_best = inst.x;
      acc_g_timer = 0;
      }
    }
  if ( g < 100000 ) continue;
  if ( !instance_exists ( g ) ) continue;

  if ( mode != 3 )
    {
    // Give the goal the few fighter values the computer player looks at, and aim at it.
    with ( g )
      {
      state_type = "stand";
      attack_type = "none";
      team = -9;
      actual_width = 16;
      actual_height = 16;
      }
    inst.e_obj = g;
    inst.enemy = g;
    }

  // ---- Diagnostics (access/log.txt), every 3 seconds ----
  if ( acc_g_log >= 180 )
    {
    en = "none";
    ei = inst.enemy;
    if ( ei >= 100000 )
      {
      if ( instance_exists ( ei ) )
        en = object_get_name ( ei.object_index ) + " at " + string ( round ( ei.x ) ) + "," + string ( round ( ei.y ) );
      }
    s = "goal mode " + string ( mode ) + " left " + string ( left ) + " stuck " + string ( acc_g_timer )
      + " | fighter " + string ( round ( inst.x ) ) + "," + string ( round ( inst.y ) ) + " " + string ( inst.state_type )
      + " ai " + string ( inst.ai_state ) + " | enemy " + en
      + " | goal " + string ( round ( g.x ) ) + "," + string ( round ( g.y ) ) + " dmg " + string ( acc_g_dmg );
    global.acc_log = file_text_open_append ( "access/log.txt" );
    file_text_write_string ( global.acc_log , s );
    file_text_writeln ( global.acc_log );
    file_text_close ( global.acc_log );
    }

  // ---- No progress: move next to the goal ----
  if ( ( mode <= 2 && acc_g_timer >= 480 && !acc_g_moved ) || ( mode == 3 && acc_g_timer >= 240 )
    || ( mode == 4 && ( acc_g_timer >= 150 || ( tl <= 10 && !acc_g_moved ) ) ) )
    {
    st = string ( inst.state_type );
    ok = ( st == "stand" || st == "jump" || st == "walk" || st == "dash" || st == "run" || st == "crouch" || st == "land" || st == "fall" );
    side = 1;
    if ( inst.x < g.x ) side = -1;
    if ( mode == 1 )
      {
      gx = g.x + 28 * side;
      gy = g.y + 16;
      }
    if ( mode == 2 )
      {
      gx = g.x;
      gy = g.y - 48;
      }
    if ( mode == 3 )
      {
      // Stay over the stage: never put the fighter past the ledges.
      gx = g.x + 48 * side;
      gy = g.y - 8;
      if ( instance_exists ( obj_edge ) )
        {
        lb = 999999;
        rb = -999999;
        ey = 999999;
        with ( obj_edge )
          {
          if ( x < lb ) lb = x;
          if ( x > rb ) rb = x;
          if ( y < ey ) ey = y;
          }
        gx = max ( lb + 48 , min ( rb - 48 , gx ) );
        // The boss is far above the stage (winding up an attack): wait until it comes back down.
        if ( gy < ey - 250 )
          ok = 0;
        }
        else
        ok = 0;
      }
    if ( mode == 4 && ok )
      {
      // Find ground ahead: the top of a floor or platform with room to stand on it,
      // as close in height to the fighter as possible. With 10 seconds left, go to the exit.
      ok = 0;
      bd = 999999;
      if ( tl <= 10 )
        {
        cx = ex + 48;
        for ( yy = inst.y - 1200 ; yy <= inst.y + 1200 ; yy += 4 )
          {
          if ( collision_point ( cx , yy , obj_floor , 1 , 1 ) || collision_point ( cx , yy , obj_platform , 1 , 1 ) )
          if ( !collision_point ( cx , yy - 4 , obj_floor , 1 , 1 ) && !collision_point ( cx , yy - 4 , obj_platform , 1 , 1 ) )
          if ( !collision_rectangle ( cx - 10 , yy - 48 , cx + 10 , yy - 6 , obj_floor , 1 , 1 ) )
          if ( abs ( yy - inst.y ) < bd )
            {
            bd = abs ( yy - inst.y );
            gx = cx;
            gy = yy - 2;
            ok = 1;
            }
          }
        }
      for ( d = 320 ; d >= 64 && !ok ; d -= 32 )
        {
        cx = inst.x + d;
        for ( yy = inst.y - 240 ; yy <= inst.y + 240 ; yy += 4 )
          {
          if ( collision_point ( cx , yy , obj_floor , 1 , 1 ) || collision_point ( cx , yy , obj_platform , 1 , 1 ) )
          if ( !collision_point ( cx , yy - 4 , obj_floor , 1 , 1 ) && !collision_point ( cx , yy - 4 , obj_platform , 1 , 1 ) )
          if ( !collision_rectangle ( cx - 10 , yy - 48 , cx + 10 , yy - 6 , obj_floor , 1 , 1 ) )
          if ( abs ( yy - inst.y ) < bd )
            {
            bd = abs ( yy - inst.y );
            gx = cx;
            gy = yy - 2;
            ok = 1;
            }
          }
        }
      if ( !ok )
        {
        acc_g_timer = 0;
        if ( tl <= 10 )
          acc_g_moved = 1;
        }
      }
    if ( ok )
      {
      with ( inst )
        {
        x = gx;
        y = gy;
        hspeed = 0;
        vspeed = 0;
        state_type = "jump";
        sprite_index = jump_sprite;
        image_index = sprite_get_number ( sprite_index );
        image_speed = 0;
        timer = 0;
        time = -1;
        }
      acc_g_moved = 1;
      if ( mode >= 3 )
        acc_g_timer = 0;
      // In the race the flag only marks the last-seconds jump to the exit.
      if ( mode == 4 && tl > 10 )
        acc_g_moved = 0;
      global.acc_log = file_text_open_append ( "access/log.txt" );
      file_text_write_string ( global.acc_log , "goal: moved fighter to " + string ( round ( gx ) ) + "," + string ( round ( gy ) ) );
      file_text_writeln ( global.acc_log );
      file_text_close ( global.acc_log );
      }
    }

  // ---- Still nothing: finish the goal for the computer player ----
  if ( mode <= 2 && acc_g_timer >= 900 && !done )
    {
    done = 1;
    if ( mode == 1 )
      {
      with ( g )
        {
        destroyed = 1;
        instance_destroy();
        }
      }
    if ( mode == 2 )
      {
      with ( g )
        {
        if ( !checked )
          {
          checked = 1;
          xs = 1;
          sound_play ( obj_game_control.platform_board_sfx );
          }
        }
      }
    acc_g_timer = 0;
    acc_g_moved = 0;
    global.acc_log = file_text_open_append ( "access/log.txt" );
    file_text_write_string ( global.acc_log , "goal: finished one for the fighter" );
    file_text_writeln ( global.acc_log );
    file_text_close ( global.acc_log );
    }
  }
if ( acc_g_log >= 180 )
  {
  if ( !drove )
    {
    global.acc_log = file_text_open_append ( "access/log.txt" );
    file_text_write_string ( global.acc_log , "goal mode " + string ( mode ) + ": no auto fight fighter found" );
    file_text_writeln ( global.acc_log );
    file_text_close ( global.acc_log );
    }
  acc_g_log = 0;
  }
