depth = -1000000;
visible = true;
map_fog_ignore = true;
image_alpha = 1;
persistent = false;

display_set_gui_size(1366, 768);

menu_splash = -1;
menu_title = 0;
menu_mode = 1;
menu_players = 2;
menu_files = 3;
menu_options = 4;
menu_option_settings = 5;
menu_rebind = 6;
menu_coop_join = 7;
menu_online_lobby = 8;

menu_state = menu_splash;
menu_index = 0;
menu_mode_choice = 0;
menu_player_choice = 0;
menu_options_return_state = menu_splash;
menu_submenu_return_state = menu_splash;
menu_submenu_return_index = 0;
menu_timer = 0;
nav_cooldown = 0;
nav_delay = 12;
enter_cooldown = 10;
menu_gui_camera = -1;

menu_world_room = asset_get_index("worldmap1");
menu_logo_sprite = asset_get_index("logo_sprite");
menu_worldmap_sprite = asset_get_index("spr_menu_worldmap_bg");
menu_panel_sprite = asset_get_index("spr_title_menu_panel");
menu_button_sprite = asset_get_index("btn_example_2");
menu_button_selected_sprite = asset_get_index("btn_example_2");
if (menu_button_sprite == -1) menu_button_sprite = asset_get_index("spr_title_menu_button");
if (menu_button_selected_sprite == -1) menu_button_selected_sprite = asset_get_index("spr_title_menu_button_selected");
menu_arrow_sprite = asset_get_index("spr_title_menu_selector_arrow");
menu_accent_sprite = asset_get_index("spr_title_menu_accent");
menu_transitioning = false;
menu_transition_timer = 0;
menu_transition_duration = 120;
menu_screen_anim = 1;
menu_screen_anim_duration = 38;
menu_screen_direction = 1;
menu_player_positioned = false;
menu_world_spawn_ready = false;
menu_world_spawn_x = 1472;
menu_world_spawn_y = 3168;
menu_world_spawn_z = 499;
menu_indicator_state = menu_state;
menu_indicator_from_index = menu_index;
menu_indicator_to_index = menu_index;
menu_indicator_anim = 1;
menu_indicator_duration = 8;
menu_indicator_direction = 0;
menu_indicator_from_y = 320;
menu_indicator_to_y = 320;
menu_controls_active = false;
menu_controls_exiting = false;
menu_options_active = false;
menu_options_exiting = false;
menu_rebind_active = false;
menu_rebind_exiting = false;
menu_file_action = 0; // 0 normal, 1 source copie, 2 destination copie, 3 choix delete, 4 confirmation
menu_copy_source = -1;
menu_delete_slot = -1;
menu_confirm_index = 1;
menu_file_notice = "";
menu_file_notice_timer = 0;
menu_coop_mario_joined = false;
menu_coop_dk_joined = false;
menu_coop_mario_anim = 0;
menu_coop_dk_anim = 0;
menu_coop_ready_pulse = 0;
menu_online_edit_ip = false;
menu_online_notice_timer = 0;

vk_open = false;
vk_text = "";
vk_cursor = 0;
vk_row = 0;
vk_col = 0;
vk_nav_cooldown = 0;
vk_a_count = 0;
vk_a_timer = 0;
vk_from_menu_index = 0;
vk_modified = false;
vk_open_cooldown = 0;
vk_last_key = -1;
vk_keys = [
    ["1","2","3","4","5","6","7","8","9","0",".",":","-"],
    ["q","w","e","r","t","y","u","i","o","p","<-","CLR"],
    ["a","s","d","f","g","h","j","k","l",";","'","OK"],
    ["z","x","c","v","b","n","m",",","/","@"," "]
];

scr_multiplayer_ensure();
scr_online_ensure();
var _returning_from_active_game = variable_global_exists("start_menu_completed") && global.start_menu_completed;
if (!_returning_from_active_game) {
    global.coop_enabled = false;
    global.coop_p1_device = -1;
    global.coop_p2_device = -999;
    global.coop_mario_input_slot = 1;
    global.coop_dk_input_slot = 2;
}

if (menu_world_room != -1 && room != menu_world_room) {
    global.start_menu_requested = true;
    global.start_menu_completed = false;
    global.start_menu_active = false;
    global.start_menu_fade_out_active = false;
    global.start_menu_camera_transition_active = false;
    global.start_menu_camera_transition_progress = 0;
    room_goto(menu_world_room);
    exit;
}

if (variable_global_exists("start_menu_completed") && global.start_menu_completed) {
    global.start_menu_active = false;
    instance_destroy();
    exit;
}

global.start_menu_active = true;
global.start_menu_requested = false;
global.start_menu_fade_out_active = false;
global.start_menu_camera_transition_active = false;
global.start_menu_camera_transition_progress = 0;
global.floor_limit_transition_active = false;

var _controls_obj = asset_get_index("oControls");
if (_controls_obj != -1 && !instance_exists(_controls_obj)) {
    instance_create_depth(0, 0, -1000000, _controls_obj);
}

menu_intro_flash = variable_global_exists("start_menu_intro_flash") && global.start_menu_intro_flash;
menu_intro_timer = 0;
menu_intro_white_duration = 42;
menu_intro_menu_fade_duration = 56;
menu_intro_entry_duration = 70;
if (menu_intro_flash) {
    global.start_menu_intro_flash = false;
}

// Jouer le thème du titre sur l'écran splash
audio_play_sound(title_theme, 2, true);

mode_items = ["STORY", "VERSUS", "OPTIONS", "BACK"];
player_items = ["SOLO", "COOP", "ONLINE", "BACK"];
options_items = ["OPTIONS", "REBIND", "BACK"];
slot_exists = [false, false, false];
slot_lives = [0, 0, 0];
slot_world = [1, 1, 1];

if (!variable_global_exists("level_names")) {
    global.level_names = ["level_1_1__1", "Level_1_2__1", "Room1_3"];
}

if (!variable_global_exists("level_completed") || !is_array(global.level_completed)) {
    global.level_completed = array_create(array_length(global.level_names), 0);
    if (array_length(global.level_completed) > 0) {
        global.level_completed[0] = 1;
    }
}

if (!variable_global_exists("current_save_slot")) {
    global.current_save_slot = 1;
}

for (var i = 0; i < 3; i++) {
    var _info = save_slot_info(i + 1);
    slot_exists[i] = _info.exists;
    slot_lives[i] = _info.lives;
    slot_world[i] = _info.world;
}
