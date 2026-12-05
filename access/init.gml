// Smash Crusade accessibility mod - loader.
// Run by event/events.txt every time the main menu opens. The first time,
// it builds the helper object from the access/*.gml files and creates one
// persistent instance of it, which then lives through every room.
//
// Note: in this Game Maker version variable_global_exists() answers "yes" for
// any name used anywhere in the code, so the "already started" state is kept
// inside ssbc_access.dll (slot 0 = helper object index, -1 = not built yet).
{
var acc_f, acc_code, acc_file, acc_n, acc_i, acc_s, acc_dll, acc_log;

if ( !file_exists ( "access/ssbc_access.dll" ) )
  {
  show_message ( "Accessibility mod: access/ssbc_access.dll is missing, so the mod is turned off." );
  exit;
  }

acc_dll = working_directory + "\access\ssbc_access.dll";
global.acc_sp = external_define ( acc_dll , "acc_speak" , dll_cdecl , ty_real , 2 , ty_string , ty_real );
global.acc_spinit = external_define ( acc_dll , "acc_init" , dll_cdecl , ty_real , 0 );
global.acc_get = external_define ( acc_dll , "acc_get" , dll_cdecl , ty_real , 1 , ty_real );
global.acc_set = external_define ( acc_dll , "acc_set" , dll_cdecl , ty_real , 2 , ty_real , ty_real );

global.acc_obj = external_call ( global.acc_get , 0 );

if ( global.acc_obj < 0 )
  {
  acc_log = file_text_open_write ( "access/log.txt" );
  file_text_write_string ( acc_log , "init: speech library loaded" );
  file_text_writeln ( acc_log );

  global.acc_obj = object_add();
  object_set_persistent ( global.acc_obj , 1 );
  object_set_visible ( global.acc_obj , 0 );

  // file name, event type, event number
  acc_file[0] = "helper_create.gml";  acc_n[0] = ev_create;    acc_code[0] = 0;
  acc_file[1] = "helper_step.gml";    acc_n[1] = ev_step;      acc_code[1] = ev_step_end;
  acc_file[2] = "helper_roomend.gml"; acc_n[2] = ev_other;     acc_code[2] = ev_room_end;
  acc_file[3] = "pick_char.gml";      acc_n[3] = ev_other;     acc_code[3] = ev_user0;
  acc_file[4] = "autofight_off.gml";  acc_n[4] = ev_other;     acc_code[4] = ev_user2;
  acc_file[5] = "char_name.gml";      acc_n[5] = ev_other;     acc_code[5] = ev_user3;
  acc_file[6] = "slot_desc.gml";      acc_n[6] = ev_other;     acc_code[6] = ev_user4;
  acc_file[7] = "slot_exists.gml";    acc_n[7] = ev_other;     acc_code[7] = ev_user5;
  acc_file[8] = "menu_item.gml";      acc_n[8] = ev_other;     acc_code[8] = ev_user6;
  acc_file[9] = "css_list.gml";       acc_n[9] = ev_other;     acc_code[9] = ev_user7;
  acc_file[10] = "sss_list.gml";      acc_n[10] = ev_other;    acc_code[10] = ev_user8;
  acc_file[11] = "help.gml";          acc_n[11] = ev_other;    acc_code[11] = ev_user9;
  acc_file[12] = "list_move.gml";     acc_n[12] = ev_other;    acc_code[12] = ev_user10;
  acc_file[13] = "entry_name.gml";    acc_n[13] = ev_other;    acc_code[13] = ev_user11;
  acc_file[14] = "rules.gml";         acc_n[14] = ev_other;    acc_code[14] = ev_user12;
  acc_file[15] = "match_watch.gml";   acc_n[15] = ev_other;    acc_code[15] = ev_user13;
  acc_file[16] = "match_status.gml";  acc_n[16] = ev_other;    acc_code[16] = ev_user14;
  acc_file[17] = "fighter_name.gml";  acc_n[17] = ev_other;    acc_code[17] = ev_user15;
  acc_file[18] = "goals.gml";         acc_n[18] = ev_other;    acc_code[18] = ev_user1;

  for ( acc_i = 0 ; acc_i <= 18 ; acc_i += 1 )
    {
    acc_s = "";
    if ( file_exists ( "access/" + acc_file[acc_i] ) )
      {
      acc_f = file_text_open_read ( "access/" + acc_file[acc_i] );
      while ( !file_text_eof ( acc_f ) )
        {
        acc_s += file_text_read_string ( acc_f ) + chr ( 13 ) + chr ( 10 );
        file_text_readln ( acc_f );
        }
      file_text_close ( acc_f );
      }
    object_event_add ( global.acc_obj , acc_n[acc_i] , acc_code[acc_i] , acc_s );
    file_text_write_string ( acc_log , "init: added " + acc_file[acc_i] + " (" + string ( string_length ( acc_s ) ) + " characters)" );
    file_text_writeln ( acc_log );
    }
  file_text_close ( acc_log );
  external_call ( global.acc_set , 0 , global.acc_obj );
  }

if ( !instance_exists ( global.acc_obj ) )
  instance_create ( 0 , 0 , global.acc_obj );
}
