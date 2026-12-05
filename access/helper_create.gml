// Accessibility helper - create event.
// Some game code loops over every instance and reads these two variables.
moving_object = 0;
_visible = 0;

acc_room = -1;          // room we last announced
acc_room_said = 0;      // room-specific announcement done
acc_last = "";          // last thing spoken, for F3 repeat

// Arguments / return value for the helper user events.
acc_arg_slot = 0;
acc_arg_char = 0;
acc_arg_form = 0;
acc_arg_screen = 0;
acc_arg_item = 0;
acc_ret = "";

// Character select.
acc_slot = 0;                    // player slot being edited (0 = player 1)
acc_chars = ds_list_create();    // selectable character ids, alphabetical
acc_css_built = 0;
acc_css_ready = 0;
acc_css_form = -1;
acc_css_formchar = -1;
acc_css_timer = 0;

// Stage select.
acc_stages = ds_list_create();   // encoded cells: stage * 10000 + page * 100 + row * 10 + column
acc_sss_built = 0;
acc_sss_pos = -1;
acc_sss_hazard = -1;

// List movement (user events 10 and 11).
acc_jlist = acc_chars;
acc_jkind = 0;
acc_jpos = -1;
acc_jdir = 1;
acc_jletter = 0;
acc_letter = "";

// Menus.
acc_menu_scr = -99;
acc_menu_ch = -99;
acc_menu_desc = "";
acc_menu_spoken = 0;

// Results.
acc_results_said = 0;

// Auto fight (F5).
acc_af = 0;
acc_af_level = 9;
var i;
for ( i = 0 ; i < 6 ; i += 1 )
  {
  acc_af_has[i] = 0;
  acc_af_ai[i] = 0;
  acc_af_inst[i] = -1;
  acc_af_input[i] = 0;
  }

// Rules menu (F7 on character select).
acc_rules = 0;
acc_rule = 0;
acc_rmode = 0;
acc_rdir = 1;
acc_ret2 = "";

// Match announcements (F6) and KO tracking.
acc_matchsay = 0;
acc_m_init = 0;
for ( i = 0 ; i < 6 ; i += 1 )
  {
  acc_m_falls[i] = 0;
  acc_m_kos[i] = 0;
  }

// Bonus stages and bosses (user event 1).
acc_g_mode = 0;
acc_g_left = -1;
acc_g_timer = 0;
acc_g_moved = 0;
acc_g_dmg = -1;
acc_g_log = 0;
acc_g_best = -999999;
acc_g_goal = -1;
acc_goal_obj = object_add();   // empty object for the race goal the computer player runs toward
acc_classic_said = 0;

// Saved preferences.
ini_open ( "access/settings.ini" );
acc_matchsay = ini_read_real ( "access" , "match_announcements" , 0 );
acc_af_level = max ( 1 , min ( 10 , ini_read_real ( "access" , "autofight_level" , 9 ) ) );
ini_close();

external_call ( global.acc_spinit );
acc_last = "Accessibility mod ready. Press F2 at any time to hear the keys for the current screen.";
external_call ( global.acc_sp , acc_last , 0 );
acc_log_last = "";
acc_log_room = -1;
