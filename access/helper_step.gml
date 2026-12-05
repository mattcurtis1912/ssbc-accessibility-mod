// Accessibility helper - end step (runs every frame, after the game's own step code).
var i, p, k, n, s, c, h, o, shift, scr, ch, cell, stg, pg, row, col, online, cs;
shift = keyboard_check ( vk_shift );
s = "";

online = 0;
if ( instance_exists ( obj_online ) )
  {
  if ( obj_online.session > 0 )
    online = 1;
  }

// ================= Keys that work everywhere =================
if ( keyboard_check_pressed ( vk_f3 ) )
  external_call ( global.acc_sp , acc_last , 1 );

if ( keyboard_check_pressed ( vk_f2 ) )
  {
  event_user ( 9 );
  acc_last = acc_ret;
  external_call ( global.acc_sp , acc_last , 1 );
  }

// F5: auto fight. Shift+F5: auto fight level.
if ( keyboard_check_pressed ( vk_f5 ) )
  {
  if ( shift )
    {
    acc_af_level += 1;
    if ( acc_af_level > 10 ) acc_af_level = 1;
    acc_last = "Auto fight level " + string ( acc_af_level );
    ini_open ( "access/settings.ini" );
    ini_write_real ( "access" , "autofight_level" , acc_af_level );
    ini_close();
    if ( acc_af )
      {
      for ( i = 0 ; i < 6 ; i += 1 )
        {
        if ( acc_af_has [ i ] )
          global.gs_ai [ i ] = acc_af_level;
        }
      }
    }
    else
  if ( online )
    acc_last = "Auto fight is not available online.";
    else
    {
    acc_af = !acc_af;
    if ( acc_af )
      acc_last = "Auto fight on, level " + string ( acc_af_level ) + ". The computer fights for you. Press F5 again to take back control.";
      else
      {
      event_user ( 2 );
      acc_last = "Auto fight off. You are in control.";
      }
    }
  external_call ( global.acc_sp , acc_last , 1 );
  }

// F6: match announcements (KOs) on or off.
if ( keyboard_check_pressed ( vk_f6 ) )
  {
  acc_matchsay = !acc_matchsay;
  if ( acc_matchsay )
    acc_last = "Match announcements on. KOs will be read out. Tab during a match gives everyone's damage.";
    else
    acc_last = "Match announcements off. Tab during a match still gives everyone's damage.";
  ini_open ( "access/settings.ini" );
  ini_write_real ( "access" , "match_announcements" , acc_matchsay );
  ini_close();
  external_call ( global.acc_sp , acc_last , 1 );
  }

// While auto fight is on, every human fighter in a match is driven by the CPU.
if ( acc_af && !online && room == rm_arena )
  {
  with ( player )
    {
    if ( input_method > 0 && number >= 1 && number <= 6 )
      {
      i = number - 1;
      other.acc_af_inst [ i ] = id;
      other.acc_af_input [ i ] = input_method;
      if ( !other.acc_af_has [ i ] )
        {
        other.acc_af_ai [ i ] = global.gs_ai [ i ];
        other.acc_af_has [ i ] = 1;
        }
      global.gs_ai [ i ] = other.acc_af_level;
      input_method = 0;
      }
    }
  }

// ================= Room changes =================
if ( room != acc_room )
  {
  acc_room = room;
  global.acc_log = file_text_open_append ( "access/log.txt" );
  file_text_write_string ( global.acc_log , "room: " + room_get_name ( room ) );
  file_text_writeln ( global.acc_log );
  file_text_close ( global.acc_log );
  acc_room_said = 0;
  acc_css_built = 0;
  acc_css_ready = 0;
  acc_css_timer = 0;
  acc_css_formchar = -1;
  acc_sss_built = 0;
  acc_sss_pos = -1;
  acc_menu_scr = -99;
  acc_menu_ch = -99;
  acc_menu_desc = "";
  acc_menu_spoken = 0;
  acc_results_said = 0;
  acc_m_init = 0;
  acc_rules = 0;
  acc_classic_said = 0;
  }

if ( !acc_room_said )
  {
  acc_room_said = 1;
  s = "";
  if ( room == rm_title ) s = "Title screen. Press Enter.";
  if ( room == rm_arena && acc_af ) s = "Auto fight is on.";
  // After the final battle Classic shows a short ending scene in the arena.
  if ( room == rm_arena && instance_exists ( obj_classic ) )
    {
    if ( obj_classic.current_stage >= obj_classic.stage_num )
      s = "Classic mode complete. Congratulations!";
    }
  if ( room == rm_classic_results ) s = "Classic mode results. Press Attack or Enter to continue.";
  if ( room == rm_challenger ) s = "A new challenger is approaching!";
  if ( room == rm_notify ) s = "New notification. Press Enter to continue.";
  if ( s != "" )
    {
    acc_last = s;
    external_call ( global.acc_sp , acc_last , 1 );
    }
  }

// ================= During a match =================
if ( room == rm_arena && instance_exists ( obj_score_control ) && instance_exists ( obj_game_control ) )
  {
  event_user ( 13 );
  if ( keyboard_check_pressed ( vk_tab ) )
    {
    event_user ( 14 );
    acc_last = acc_ret;
    external_call ( global.acc_sp , acc_last , 1 );
    }
  }

// Bonus stages and bosses: targets, platforms, Master Hand (kept in its own event).
if ( room == rm_arena )
  event_user ( 1 );

// ================= Classic mode: between stages =================
if ( room == rm_classic && instance_exists ( obj_classic ) )
  {
  if ( !acc_classic_said )
    {
    acc_classic_said = 1;
    acc_room_said = 1;
    cs = obj_classic.current_stage;
    n = obj_classic.stage_num;
    s = "Classic mode, stage " + string ( cs + 1 ) + " of " + string ( n ) + ". ";
    k = -1;
    if ( cs >= 0 && cs < n ) k = obj_classic.stage_type [ cs , 0 ];
    if ( k == 10 )
      s += "Final battle. ";
      else
    if ( string ( obj_classic.mstr ) != "" )
      s += string ( obj_classic.mstr ) + ". ";
      else
    if ( string ( obj_classic.rstr ) != "" )
      s += string_replace_all ( string ( obj_classic.lstr ) , "#" , " and " ) + " versus " + string_replace_all ( string ( obj_classic.rstr ) , "#" , " and " ) + ". ";
    s += "Press any button to continue.";
    acc_last = s;
    external_call ( global.acc_sp , acc_last , 1 );
    }
  // F8: skip to the next stage. Shift+F8: go straight to the final battle. (For practice and testing.)
  if ( keyboard_check_pressed ( vk_f8 ) )
    {
    cs = obj_classic.current_stage;
    n = obj_classic.stage_num;
    if ( shift ) k = n - 1; else k = cs + 1;
    if ( k <= cs || k >= n )
      {
      acc_last = "This is already the last stage.";
      external_call ( global.acc_sp , acc_last , 1 );
      }
      else
      {
      with ( obj_classic )
        {
        current_stage = k - 1;
        room_restart();
        }
      acc_classic_said = 0;
      acc_last = "Skipping ahead.";
      external_call ( global.acc_sp , acc_last , 1 );
      }
    }
  }

// ================= Results screen =================
if ( room == rm_results && !acc_results_said && instance_exists ( obj_results ) )
  {
  acc_results_said = 1;
  s = "";
  s = string ( obj_results.message );
  if ( s != "" ) s = string_lower ( s ) + ". ";
  acc_last = "Results. " + s + "Press Enter to continue.";
  external_call ( global.acc_sp , acc_last , 1 );
  }

// ================= Main menu =================
if ( room == rm_main_menu && instance_exists ( obj_menu ) )
  {
  if ( obj_menu.fade >= 1 )
    {
    scr = obj_menu.menu_screen;
    ch = obj_menu.menu_chosen [ scr ];
    acc_arg_screen = scr;
    acc_arg_item = ch;
    event_user ( 6 );
    n = acc_ret;
    if ( scr != acc_menu_scr || ch != acc_menu_ch )
      {
      s = "";
      if ( scr != acc_menu_scr ) s = string ( obj_menu.title_text ) + ". ";
      if ( n != "" ) s += n + ". ";
      if ( ch < 0 )
        s += "Left and right to change, Attack to confirm.";
        else
        {
        h = string ( obj_menu.help_text );
        if ( h != "" && h != n ) s += h;
        }
      acc_menu_scr = scr;
      acc_menu_ch = ch;
      acc_menu_desc = n;
      if ( s != "" )
        {
        acc_last = s;
        // The first announcement in the menu waits for anything already being said.
        external_call ( global.acc_sp , acc_last , acc_menu_spoken );
        acc_menu_spoken = 1;
        }
      }
      else
    if ( n != acc_menu_desc )
      {
      // The value of the highlighted option changed (for example a volume or on/off setting).
      acc_menu_desc = n;
      acc_last = n;
      external_call ( global.acc_sp , acc_last , 1 );
      }
    }
  }

// ================= Character select =================
if ( room == rm_css && instance_exists ( obj_css_control ) )
  {
  if ( !acc_css_built )
    {
    event_user ( 7 );
    acc_slot = 0;
    acc_arg_slot = 0;
    event_user ( 4 );
    s = "Character select, " + string_lower ( string ( global.css_mode_caption ) ) + ". " + acc_ret + ". ";
    s += "Comma and period choose a character. ";
    if ( global.gs_gamemode == "VS" )
      s += "Equals adds a CPU, minus removes one. ";
    s += "F2 for all keys.";
    acc_last = s;
    external_call ( global.acc_sp , acc_last , 0 );
    }

  // Keep the edited slot valid.
  acc_arg_slot = acc_slot;
  event_user ( 5 );
  if ( !acc_ret ) acc_slot = 0;

  // While a name tag is being typed, leave the keyboard to the game.
  if ( instance_exists ( obj_css_nameinput ) )
    exit;

  // Announce when the match can start.
  acc_css_timer += 1;
  if ( acc_css_timer >= 15 )
    {
    k = ( obj_css_control.ready_to_fight > 0 );
    if ( k != acc_css_ready )
      {
      acc_css_ready = k;
      if ( k )
        {
        acc_last = "Ready to fight. Press Enter to start.";
        external_call ( global.acc_sp , acc_last , 0 );
        }
      }
    }

  s = "";

  // F7: rules menu. Up and down choose a rule, left and right change it.
  if ( keyboard_check_pressed ( vk_f7 ) )
    {
    if ( !global.css_rules_editing && !instance_exists ( obj_css_classicbox ) )
      s = "Rules can only be changed in versus and classic mode.";
      else
    if ( acc_rules )
      {
      acc_rules = 0;
      s = "Rules closed. Back to character select.";
      }
      else
      {
      acc_rules = 1;
      acc_rmode = 0;
      event_user ( 12 );
      if ( acc_ret == "" ) { acc_rule = 0; event_user ( 12 ); }
      if ( instance_exists ( obj_css_classicbox ) )
        s = "Classic settings. Up and down choose, left and right change, F7 closes. " + acc_ret + ". " + acc_ret2;
        else
        s = "Rules. Up and down choose a rule, left and right change it, F7 closes. " + acc_ret + ". " + acc_ret2;
      }
    }
  if ( acc_rules )
    {
    k = 0;
    if ( keyboard_check_pressed ( vk_down ) ) k = 1;
    if ( keyboard_check_pressed ( vk_up ) ) k = -1;
    if ( k != 0 )
      {
      // Move to the next rule that applies to the current match type.
      acc_rmode = 0;
      repeat ( 14 )
        {
        acc_rule += k;
        if ( acc_rule > 13 ) acc_rule = 0;
        if ( acc_rule < 0 ) acc_rule = 13;
        event_user ( 12 );
        if ( acc_ret != "" ) break;
        }
      s = acc_ret + ". " + acc_ret2;
      }
    k = 0;
    if ( keyboard_check_pressed ( vk_right ) ) k = 1;
    if ( keyboard_check_pressed ( vk_left ) ) k = -1;
    if ( k != 0 )
      {
      acc_rmode = 1;
      acc_rdir = k;
      event_user ( 12 );
      acc_rmode = 0;
      sound_play ( obj_css_control.char_snd );
      if ( !instance_exists ( obj_css_classicbox ) )
        css_default_description();
      s = acc_ret;
      }
    }

  // 1 to 6: choose which player to set up.
  for ( i = 0 ; i < 6 ; i += 1 )
    {
    if ( keyboard_check_pressed ( ord ( string ( i + 1 ) ) ) )
      {
      acc_arg_slot = i;
      event_user ( 5 );
      if ( acc_ret )
        {
        acc_slot = i;
        event_user ( 4 );
        s = acc_ret;
        if ( global.gs_player [ i ] < 0 && global.gs_gamemode == "VS" )
          s += ". Press equals to add a CPU.";
        }
        else
        s = "Player " + string ( i + 1 ) + " is not available in this mode.";
      }
    }

  // Comma / period / Home / End: choose a character.
  k = 0;
  if ( keyboard_check_pressed ( 190 ) ) k = 1;
  if ( keyboard_check_pressed ( 188 ) ) k = -1;
  if ( keyboard_check_pressed ( vk_home ) ) k = -2;
  if ( keyboard_check_pressed ( vk_end ) ) k = 2;
  if ( k != 0 )
    {
    if ( global.gs_player [ acc_slot ] < 0 )
      s = "Player " + string ( acc_slot + 1 ) + " is off. Press equals to add a CPU first.";
      else
    if ( ds_list_size ( acc_chars ) > 0 )
      {
      acc_jlist = acc_chars;
      acc_jkind = 0;
      acc_jpos = ds_list_find_index ( acc_chars , obj_css_control.chosen_char [ acc_slot ] );
      acc_jdir = k;
      acc_jletter = shift;
      event_user ( 10 );
      c = ds_list_find_value ( acc_chars , acc_jpos );
      acc_arg_slot = acc_slot;
      acc_arg_char = c;
      event_user ( 0 );
      sound_play ( obj_css_control.char_snd );
      acc_arg_char = c;
      acc_arg_form = -1;
      event_user ( 3 );
      s = acc_ret;
      if ( c > 0 && c < 9999 )
        {
        if ( db_charforms [ c ] > 1 )
          s += ", " + string ( db_charforms [ c ] ) + " forms";
        }
      if ( acc_slot != 0 )
        s = "Player " + string ( acc_slot + 1 ) + ", " + s;
      acc_css_formchar = c;
      acc_css_form = global.gs_form [ acc_slot ];
      }
    }

  // Equals (or keypad plus): add a CPU.
  if ( keyboard_check_pressed ( 187 ) || keyboard_check_pressed ( vk_add ) )
    {
    if ( global.gs_gamemode != "VS" )
      s = "CPUs can only be added in versus mode.";
      else
      {
      p = -1;
      for ( i = 0 ; i < 6 ; i += 1 )
        {
        acc_arg_slot = i;
        event_user ( 5 );
        if ( acc_ret && global.gs_player [ i ] < 0 && p < 0 )
          p = i;
        }
      if ( p < 0 )
        s = "All 6 player slots are full.";
        else
        {
        global.gs_player [ p ] = 0;
        if ( global.gs_ai [ p ] < 1 || global.gs_ai [ p ] > 10 )
          global.gs_ai [ p ] = 5;
        if ( obj_css_control.chosen_char [ p ] <= 0 )
          {
          acc_arg_slot = p;
          acc_arg_char = 9999;
          event_user ( 0 );
          }
        sound_play ( obj_css_control.char_snd );
        acc_slot = p;
        n = 0;
        for ( i = 0 ; i < 6 ; i += 1 )
          {
          acc_arg_slot = i;
          event_user ( 5 );
          if ( acc_ret && global.gs_player [ i ] >= 0 ) n += 1;
          }
        acc_arg_slot = p;
        event_user ( 4 );
        s = "Added. " + acc_ret + ". " + string ( n ) + " fighters. Comma and period choose its character.";
        if ( n == 1 ) s = "Added. " + acc_ret + ". 1 fighter. Comma and period choose its character.";
        }
      }
    }

  // Minus (or keypad minus): remove a CPU. Removes the selected player if it is a CPU, otherwise the last CPU.
  if ( keyboard_check_pressed ( 189 ) || keyboard_check_pressed ( vk_subtract ) )
    {
    p = -1;
    if ( global.gs_player [ acc_slot ] == 0 )
      p = acc_slot;
    for ( i = 5 ; i >= 0 ; i -= 1 )
      {
      acc_arg_slot = i;
      event_user ( 5 );
      if ( acc_ret && global.gs_player [ i ] == 0 && p < 0 )
        p = i;
      }
    if ( p < 0 )
      s = "There are no CPUs to remove.";
      else
      {
      with ( obj_css_control )
        {
        for ( h = 0 ; h < 6 ; h += 1 )
          {
          if ( hand_grabbed [ h ] == p || hand_grabbed [ h ] == -2 - p )
            hand_grabbed [ h ] = -1;
          }
        marker_picked [ p ] = 0;
        sound_play ( depickchar_snd );
        }
      global.gs_player [ p ] = -1;
      if ( acc_slot == p ) acc_slot = 0;
      n = 0;
      for ( i = 0 ; i < 6 ; i += 1 )
        {
        acc_arg_slot = i;
        event_user ( 5 );
        if ( acc_ret && global.gs_player [ i ] >= 0 ) n += 1;
        }
      s = "Removed CPU player " + string ( p + 1 ) + ". " + string ( n ) + " fighters left.";
      if ( n == 1 ) s = "Removed CPU player " + string ( p + 1 ) + ". 1 fighter left.";
      }
    }

  // Left / right bracket: CPU level.
  k = 0;
  if ( keyboard_check_pressed ( 219 ) ) k = -1;
  if ( keyboard_check_pressed ( 221 ) ) k = 1;
  if ( k != 0 )
    {
    if ( global.gs_player [ acc_slot ] != 0 )
      s = "Player " + string ( acc_slot + 1 ) + " is not a CPU. Press a number key to pick a CPU player first.";
      else
      {
      global.gs_ai [ acc_slot ] = round ( global.gs_ai [ acc_slot ] ) + k;
      if ( global.gs_ai [ acc_slot ] < 1 ) global.gs_ai [ acc_slot ] = 1;
      if ( global.gs_ai [ acc_slot ] > 10 ) global.gs_ai [ acc_slot ] = 10;
      s = "Player " + string ( acc_slot + 1 ) + " CPU level " + string ( global.gs_ai [ acc_slot ] );
      }
    }

  // Semicolon: alternate form.
  if ( keyboard_check_pressed ( 186 ) )
    {
    c = obj_css_control.chosen_char [ acc_slot ];
    if ( c <= 0 || c >= 9999 )
      s = "Choose a character first.";
      else
    if ( db_charforms [ c ] <= 1 )
      {
      acc_arg_char = c;
      acc_arg_form = -1;
      event_user ( 3 );
      s = acc_ret + " has no alternate forms.";
      }
      else
      {
      p = acc_slot;
      k = 1;
      if ( shift ) k = -1;
      with ( obj_css_control )
        {
        if ( css_change_form ( p , k , id ) )
          sound_play ( char_snd );
        pbust_reload [ p ] = 1;
        }
      acc_arg_char = c;
      acc_arg_form = global.gs_form [ p ];
      event_user ( 3 );
      s = acc_ret;
      acc_css_formchar = c;
      acc_css_form = global.gs_form [ p ];
      }
    }

  // Apostrophe: color, or team during team battle.
  if ( keyboard_check_pressed ( 222 ) )
    {
    c = obj_css_control.chosen_char [ acc_slot ];
    if ( c <= 0 )
      s = "Choose a character first.";
      else
    if ( c >= 9999 && !global.gs_teams )
      s = "Random characters get a random color.";
      else
      {
      p = acc_slot;
      k = 1;
      if ( shift ) k = -1;
      with ( obj_css_control )
        {
        css_change_palette ( p , k , id );
        sound_play ( char_snd );
        pbust_reload [ p ] = 1;
        }
      if ( global.gs_teams )
        {
        switch ( global.gs_team [ p ] )
          {
          case 0: s = "Red team"; break;
          case 1: s = "Blue team"; break;
          case 2: s = "Green team"; break;
          case 3: s = "Yellow team"; break;
          case 4: s = "Black team"; break;
          }
        }
        else
        s = "Color " + string ( global.gs_palette [ p ] + 1 );
      }
    }

  // Backslash: free for all / team battle.
  if ( keyboard_check_pressed ( 220 ) )
    {
    if ( global.gs_gamemode != "VS" )
      s = "Team battle is only available in versus mode.";
      else
      {
      with ( obj_css_control )
        {
        sound_play ( char_snd );
        global.gs_teams = !global.gs_teams;
        if ( global.gs_teams )
          {
          sound_play ( narration_team_battle );
          for ( o = 0 ; o < MAX_FIGHTERS ; o += 1 )
            palette_pick_team_slot ( o );
          }
          else
          {
          rules_announce();
          for ( o = 0 ; o < MAX_FIGHTERS ; o += 1 )
            palette_pick_free_slot ( o , db_charname [ chosen_char [ o ] , 1 + global.gs_form [ o ] * 3 ] , 0 );
          }
        css_default_description();
        }
      if ( global.gs_teams )
        s = "Team battle. Apostrophe changes the selected player's team.";
        else
        s = "Free for all.";
      }
    }

  // Tab: everyone's status.
  if ( keyboard_check_pressed ( vk_tab ) )
    {
    s = "";
    for ( i = 0 ; i < 6 ; i += 1 )
      {
      acc_arg_slot = i;
      event_user ( 5 );
      if ( acc_ret )
        {
        event_user ( 4 );
        s += acc_ret + ". ";
        }
      }
    if ( global.gs_teams ) s += "Team battle. ";
    if ( obj_css_control.ready_to_fight > 0 )
      s += "Ready to fight, press Enter.";
      else
      s += "Not ready yet.";
    }

  // The game's own form key (Grab) changed the selected player's form.
  c = obj_css_control.chosen_char [ acc_slot ];
  if ( s == "" && c == acc_css_formchar && c > 0 && c < 9999 && global.gs_form [ acc_slot ] != acc_css_form )
    {
    acc_arg_char = c;
    acc_arg_form = global.gs_form [ acc_slot ];
    event_user ( 3 );
    s = acc_ret;
    }
  acc_css_formchar = c;
  acc_css_form = global.gs_form [ acc_slot ];

  if ( s != "" )
    {
    acc_last = s;
    external_call ( global.acc_sp , acc_last , 1 );
    }
  }

// ================= Stage select =================
if ( room == rm_sss && instance_exists ( obj_sss_control ) )
  {
  s = "";
  if ( !acc_sss_built )
    {
    event_user ( 8 );
    acc_sss_pos = -1;
    acc_sss_hazard = global.gs_hazard;
    acc_last = "Stage select. Comma and period choose a stage, then press Attack or Enter to fight. F2 for all keys.";
    external_call ( global.acc_sp , acc_last , 1 );
    }

  k = 0;
  if ( keyboard_check_pressed ( 190 ) ) k = 1;
  if ( keyboard_check_pressed ( 188 ) ) k = -1;
  if ( keyboard_check_pressed ( vk_home ) ) k = -2;
  if ( keyboard_check_pressed ( vk_end ) ) k = 2;
  if ( k != 0 && ds_list_size ( acc_stages ) > 0 )
    {
    acc_jlist = acc_stages;
    acc_jkind = 1;
    acc_jpos = acc_sss_pos;
    acc_jdir = k;
    acc_jletter = shift;
    event_user ( 10 );
    acc_sss_pos = acc_jpos;
    cell = ds_list_find_value ( acc_stages , acc_sss_pos );
    stg = floor ( cell / 10000 );
    cell = cell mod 10000;
    pg = floor ( cell / 100 );
    row = floor ( ( cell mod 100 ) / 10 );
    col = cell mod 10;
    with ( obj_sss_control )
      {
      page_chosen = pg;
      next_page_chosen = pg;
      x = 32 + col * 80 + 40;
      y = 120 + row * 80 + 40;
      hspeed = 0;
      vspeed = 0;
      }
    acc_arg_item = ds_list_find_value ( acc_stages , acc_sss_pos );
    acc_jkind = 1;
    event_user ( 11 );
    s = acc_ret;
    }

  if ( keyboard_check_pressed ( vk_tab ) )
    {
    if ( acc_sss_pos < 0 )
      s = "No stage chosen yet. Comma and period choose a stage.";
      else
      {
      acc_arg_item = ds_list_find_value ( acc_stages , acc_sss_pos );
      acc_jkind = 1;
      event_user ( 11 );
      s = acc_ret + ".";
      }
    if ( global.gs_hazard ) s += " Stage hazards on."; else s += " Stage hazards off.";
    }

  if ( global.gs_hazard != acc_sss_hazard )
    {
    acc_sss_hazard = global.gs_hazard;
    if ( global.gs_hazard ) s = "Stage hazards on"; else s = "Stage hazards off";
    }

  if ( s != "" )
    {
    acc_last = s;
    external_call ( global.acc_sp , acc_last , 1 );
    }
  }

// ================= Log (access/log.txt) =================
if ( acc_last != acc_log_last )
  {
  acc_log_last = acc_last;
  global.acc_log = file_text_open_append ( "access/log.txt" );
  file_text_write_string ( global.acc_log , "said: " + acc_last );
  file_text_writeln ( global.acc_log );
  file_text_close ( global.acc_log );
  }
if ( acc_log_room != room )
  {
  acc_log_room = room;
  global.acc_log = file_text_open_append ( "access/log.txt" );
  file_text_write_string ( global.acc_log , "step ok in " + room_get_name ( room ) );
  file_text_writeln ( global.acc_log );
  file_text_close ( global.acc_log );
  }
