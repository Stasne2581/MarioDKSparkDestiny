/// --- CREATE EVENT oControls ---

persistent = true;

controls_index = 0;

global.level_stream_room = noone;
global.level_stream_spawns = [];
global.level_stream_was_active = false;

controls_list = [
    "jump","crouch","up","down","left","right",
    "sprint","ability DK","ability Mario",
    "dive/ground pound","DK launch","select",
    "jump world map","sprint world map","return","map"
];

// --- DEFAULT VALUES ---
function set_default_binds() {
    global.bind_jump = ord("W");
    global.bind_up = ord("W");
    global.bind_down = ord("S");
    global.bind_crouch = global.bind_down;
    global.bind_left = ord("A");
    global.bind_right = ord("D");
    global.bind_sprint = vk_shift;
    global.bind_ability_dk = vk_control;
    global.bind_ability_mario = vk_control;
    global.bind_dive = ord("S");
    global.bind_dk_launch = ord("Q");
    global.bind_select = ord("E");
    global.bind_world_jump = vk_space;
    global.bind_world_sprint = vk_shift;
    global.bind_return = vk_escape;
    global.bind_map = ord("M");

    global.bind_gp_jump = 1012;
    global.bind_gp_up = 2002;
    global.bind_gp_down = 2003;
    global.bind_gp_crouch = global.bind_gp_down;
    global.bind_gp_left = 2000;
    global.bind_gp_right = 2001;
    global.bind_gp_sprint = 1014;
    global.bind_gp_ability_dk = 1002;
    global.bind_gp_ability_mario = 1011;
    global.bind_gp_dive = 1009;
    global.bind_gp_dk_launch = 1010;
    global.bind_gp_select = 1012;
    global.bind_gp_world_jump = 1012;
    global.bind_gp_world_sprint = 1014;
    global.bind_gp_return = 1013;
    global.bind_gp_map = 1010;

    global.bind_p2_jump = ord("T");
    global.bind_p2_up = ord("T");
    global.bind_p2_down = ord("G");
    global.bind_p2_crouch = global.bind_p2_down;
    global.bind_p2_left = ord("F");
    global.bind_p2_right = ord("H");
    global.bind_p2_sprint = ord("L");
    global.bind_p2_ability_dk = ord("K");
    global.bind_p2_ability_mario = ord("K");
    global.bind_p2_dive = ord("G");
    global.bind_p2_dk_launch = ord("P");
    global.bind_p2_select = ord("J");
    global.bind_p2_world_jump = ord("J");
    global.bind_p2_world_sprint = ord("K");
    global.bind_p2_return = vk_escape;
    global.bind_p2_map = ord("M");

    global.bind_dk_punch = vk_control;
    global.bind_gp_dk_punch = 1002;
    global.bind_p2_dk_punch = ord("K");
}

function valid_bind_or_default(_bind, _default) {
    if (_bind <= 0 || _bind == vk_anykey) {
        return _default;
    }

    return _bind;
}

function gp_bind_name(_bind) {
    if (_bind >= 2000 && _bind < 2004) {
        var _id = _bind - 2000;
        switch (_id) {
            case 0: return "stick_left";
            case 1: return "stick_right";
            case 2: return "stick_up";
            case 3: return "stick_down";
        }
    }
    if (_bind >= 1000 && _bind < 2000) {
        var _btn = _bind - 1000;
        switch (_btn) {
            case gp_face1: return "gp_face1";
            case gp_face2: return "gp_face2";
            case gp_face3: return "gp_face3";
            case gp_face4: return "gp_face4";
            case gp_shoulderl: return "gp_shoulderl";
            case gp_shoulderr: return "gp_shoulderr";
            case gp_shoulderlb: return "gp_shoulderlb";
            case gp_shoulderrb: return "gp_shoulderrb";
            case gp_select: return "gp_select";
            case gp_start: return "gp_start";
            case gp_stickl: return "gp_stickl";
            case gp_stickr: return "gp_stickr";
            case gp_padu: return "gp_padu";
            case gp_padd: return "gp_padd";
            case gp_padl: return "gp_padl";
            case gp_padr: return "gp_padr";
        }
    }
    return string(_bind);
}

function gp_bind_from_name(_name, _default) {
    if (_name == "" || _name == undefined) return _default;

    switch (_name) {
        case "gp_face1": return 1000 + gp_face1;
        case "gp_face2": return 1000 + gp_face2;
        case "gp_face3": return 1000 + gp_face3;
        case "gp_face4": return 1000 + gp_face4;
        case "gp_shoulderl": return 1000 + gp_shoulderl;
        case "gp_shoulderr": return 1000 + gp_shoulderr;
        case "gp_shoulderlb": return 1000 + gp_shoulderlb;
        case "gp_shoulderrb": return 1000 + gp_shoulderrb;
        case "gp_select": return 1000 + gp_select;
        case "gp_start": return 1000 + gp_start;
        case "gp_stickl": return 1000 + gp_stickl;
        case "gp_stickr": return 1000 + gp_stickr;
        case "gp_padu": return 1000 + gp_padu;
        case "gp_padd": return 1000 + gp_padd;
        case "gp_padl": return 1000 + gp_padl;
        case "gp_padr": return 1000 + gp_padr;
        case "stick_left": return 2000;
        case "stick_right": return 2001;
        case "stick_up": return 2002;
        case "stick_down": return 2003;
    }
    var _num = real(_name);
    if (_num >= 1000 && _num < 2000) return _num;
    if (_num >= 2000 && _num < 2004) return _num;
    return _default;
}

function save_binds() {
    if (__ini_open_platform("controls.ini")) {
        ini_write_real("controls","jump", global.bind_jump);
        ini_write_real("controls","crouch", global.bind_crouch);
        ini_write_real("controls","up", global.bind_up);
        ini_write_real("controls","down", global.bind_down);
        ini_write_real("controls","left", global.bind_left);
        ini_write_real("controls","right", global.bind_right);
        ini_write_real("controls","sprint", global.bind_sprint);
        ini_write_real("controls","ability_dk", global.bind_ability_dk);
        ini_write_real("controls","ability_mario", global.bind_ability_mario);
        ini_write_real("controls","dive", global.bind_dive);
        ini_write_real("controls","dk_launch", global.bind_dk_launch);
        ini_write_real("controls","select", global.bind_select);
        ini_write_real("controls","world_jump", global.bind_world_jump);
        ini_write_real("controls","world_sprint", global.bind_world_sprint);
        ini_write_real("controls","return", global.bind_return);
        ini_write_real("controls","map", global.bind_map);
        ini_write_real("controls","dk_punch", global.bind_dk_punch);

        ini_write_string("controls_gp","jump", gp_bind_name(global.bind_gp_jump));
        ini_write_string("controls_gp","crouch", gp_bind_name(global.bind_gp_crouch));
        ini_write_string("controls_gp","up", gp_bind_name(global.bind_gp_up));
        ini_write_string("controls_gp","down", gp_bind_name(global.bind_gp_down));
        ini_write_string("controls_gp","left", gp_bind_name(global.bind_gp_left));
        ini_write_string("controls_gp","right", gp_bind_name(global.bind_gp_right));
        ini_write_string("controls_gp","sprint", gp_bind_name(global.bind_gp_sprint));
        ini_write_string("controls_gp","ability_dk", gp_bind_name(global.bind_gp_ability_dk));
        ini_write_string("controls_gp","ability_mario", gp_bind_name(global.bind_gp_ability_mario));
        ini_write_string("controls_gp","dive", gp_bind_name(global.bind_gp_dive));
        ini_write_string("controls_gp","dk_launch", gp_bind_name(global.bind_gp_dk_launch));
        ini_write_string("controls_gp","select", gp_bind_name(global.bind_gp_select));
        ini_write_string("controls_gp","world_jump", gp_bind_name(global.bind_gp_world_jump));
        ini_write_string("controls_gp","world_sprint", gp_bind_name(global.bind_gp_world_sprint));
        ini_write_string("controls_gp","return", gp_bind_name(global.bind_gp_return));
        ini_write_string("controls_gp","map", gp_bind_name(global.bind_gp_map));
        ini_write_string("controls_gp","dk_punch", gp_bind_name(global.bind_gp_dk_punch));

        ini_write_real("controls_p2","jump", global.bind_p2_jump);
        ini_write_real("controls_p2","crouch", global.bind_p2_crouch);
        ini_write_real("controls_p2","up", global.bind_p2_up);
        ini_write_real("controls_p2","down", global.bind_p2_down);
        ini_write_real("controls_p2","left", global.bind_p2_left);
        ini_write_real("controls_p2","right", global.bind_p2_right);
        ini_write_real("controls_p2","sprint", global.bind_p2_sprint);
        ini_write_real("controls_p2","ability_dk", global.bind_p2_ability_dk);
        ini_write_real("controls_p2","ability_mario", global.bind_p2_ability_mario);
        ini_write_real("controls_p2","dive", global.bind_p2_dive);
        ini_write_real("controls_p2","dk_launch", global.bind_p2_dk_launch);
        ini_write_real("controls_p2","select", global.bind_p2_select);
        ini_write_real("controls_p2","world_jump", global.bind_p2_world_jump);
        ini_write_real("controls_p2","world_sprint", global.bind_p2_world_sprint);
        ini_write_real("controls_p2","return", global.bind_p2_return);
        ini_write_real("controls_p2","map", global.bind_p2_map);
        ini_write_real("controls_p2","dk_punch", global.bind_p2_dk_punch);

        __ini_close_platform(true);
    }
}

function reset_default_binds() {
    set_default_binds();
    save_binds();
    show_debug_message("CONTROLS RESET TO DEFAULT");
}

set_default_binds();

// --- LOAD ---
if (!__save_file_exists("controls.ini")) {
    // créer fichier direct
    if (__ini_open_platform("controls.ini")) {
        __ini_close_platform(true);
    }
} else {
    if (__ini_open_platform("controls.ini")) {

        global.bind_jump = ini_read_real("controls","jump", vk_up);
        global.bind_crouch = ini_read_real("controls","crouch", ord("V"));
        global.bind_up = ini_read_real("controls","up", vk_up);
        global.bind_down = ini_read_real("controls","down", vk_down);
        global.bind_left = ini_read_real("controls","left", vk_left);
        global.bind_right = ini_read_real("controls","right", vk_right);
        global.bind_sprint = ini_read_real("controls","sprint", ord("X"));
        global.bind_ability_dk = ini_read_real("controls","ability_dk", ord("Z"));
        global.bind_ability_mario = ini_read_real("controls","ability_mario", ord("Z"));
        global.bind_dive = ini_read_real("controls","dive", vk_down);
        global.bind_dk_launch = ini_read_real("controls","dk_launch", ini_read_real("controls","bubble", ord("V")));
        global.bind_select = ini_read_real("controls","select", ord("Z"));
        global.bind_world_jump = ini_read_real("controls","world_jump", ord("Z"));
        global.bind_world_sprint = ini_read_real("controls","world_sprint", ord("X"));
        global.bind_return = ini_read_real("controls","return", vk_escape);
        global.bind_map = ini_read_real("controls","map", ord("M"));
        global.bind_dk_punch = ini_read_real("controls","dk_punch", vk_control);
        global.bind_gp_jump = gp_bind_from_name(ini_read_string("controls_gp","jump", ""), 1000);
        global.bind_gp_crouch = gp_bind_from_name(ini_read_string("controls_gp","crouch", ""), 1001);
        global.bind_gp_up = gp_bind_from_name(ini_read_string("controls_gp","up", ""), 2002);
        global.bind_gp_down = gp_bind_from_name(ini_read_string("controls_gp","down", ""), 2003);
        global.bind_gp_left = gp_bind_from_name(ini_read_string("controls_gp","left", ""), 2000);
        global.bind_gp_right = gp_bind_from_name(ini_read_string("controls_gp","right", ""), 2001);
        global.bind_gp_sprint = gp_bind_from_name(ini_read_string("controls_gp","sprint", ""), 1002);
        global.bind_gp_ability_dk = gp_bind_from_name(ini_read_string("controls_gp","ability_dk", ""), 1002);
        global.bind_gp_ability_mario = gp_bind_from_name(ini_read_string("controls_gp","ability_mario", ""), 1007);
        global.bind_gp_dive = gp_bind_from_name(ini_read_string("controls_gp","dive", ""), 1005);
        global.bind_gp_dk_launch = gp_bind_from_name(ini_read_string("controls_gp","dk_launch", ""), 1006);
        global.bind_gp_select = gp_bind_from_name(ini_read_string("controls_gp","select", ""), 1000);
        global.bind_gp_world_jump = gp_bind_from_name(ini_read_string("controls_gp","world_jump", ""), 1000);
        global.bind_gp_world_sprint = gp_bind_from_name(ini_read_string("controls_gp","world_sprint", ""), 1002);
        global.bind_gp_return = gp_bind_from_name(ini_read_string("controls_gp","return", ""), 1001);
        global.bind_gp_map = gp_bind_from_name(ini_read_string("controls_gp","map", ""), 1010);
        global.bind_gp_dk_punch = gp_bind_from_name(ini_read_string("controls_gp","dk_punch", ""), 1002);
        global.bind_p2_jump = ini_read_real("controls_p2","jump", ord("W"));
        global.bind_p2_crouch = ini_read_real("controls_p2","crouch", ord("S"));
        global.bind_p2_up = ini_read_real("controls_p2","up", ord("W"));
        global.bind_p2_down = ini_read_real("controls_p2","down", ord("S"));
        global.bind_p2_left = ini_read_real("controls_p2","left", ord("A"));
        global.bind_p2_right = ini_read_real("controls_p2","right", ord("D"));
        global.bind_p2_sprint = ini_read_real("controls_p2","sprint", vk_shift);
        global.bind_p2_ability_dk = ini_read_real("controls_p2","ability_dk", ord("F"));
        global.bind_p2_ability_mario = ini_read_real("controls_p2","ability_mario", ord("F"));
        global.bind_p2_dive = ini_read_real("controls_p2","dive", ord("S"));
        global.bind_p2_dk_launch = ini_read_real("controls_p2","dk_launch", ord("F"));
        global.bind_p2_select = ini_read_real("controls_p2","select", ord("E"));
        global.bind_p2_world_jump = ini_read_real("controls_p2","world_jump", ord("F"));
        global.bind_p2_world_sprint = ini_read_real("controls_p2","world_sprint", vk_shift);
        global.bind_p2_return = ini_read_real("controls_p2","return", vk_escape);
        global.bind_p2_map = ini_read_real("controls_p2","map", ord("M"));
        global.bind_p2_dk_punch = ini_read_real("controls_p2","dk_punch", ord("K"));

        __ini_close_platform(false);
    }
}

global.bind_jump = valid_bind_or_default(global.bind_jump, vk_up);
global.bind_crouch = valid_bind_or_default(global.bind_crouch, ord("V"));
global.bind_up = valid_bind_or_default(global.bind_up, vk_up);
global.bind_down = valid_bind_or_default(global.bind_down, vk_down);
global.bind_left = valid_bind_or_default(global.bind_left, vk_left);
global.bind_right = valid_bind_or_default(global.bind_right, vk_right);
global.bind_sprint = valid_bind_or_default(global.bind_sprint, ord("X"));
global.bind_ability_dk = valid_bind_or_default(global.bind_ability_dk, ord("Z"));
global.bind_ability_mario = valid_bind_or_default(global.bind_ability_mario, ord("Z"));
global.bind_dive = valid_bind_or_default(global.bind_dive, vk_down);
global.bind_dk_launch = valid_bind_or_default(global.bind_dk_launch, ord("V"));
global.bind_select = valid_bind_or_default(global.bind_select, ord("Z"));
global.bind_world_jump = valid_bind_or_default(global.bind_world_jump, ord("Z"));
global.bind_world_sprint = valid_bind_or_default(global.bind_world_sprint, ord("X"));
global.bind_return = valid_bind_or_default(global.bind_return, vk_escape);
global.bind_map = valid_bind_or_default(global.bind_map, ord("M"));
global.bind_dk_punch = valid_bind_or_default(global.bind_dk_punch, vk_control);
global.bind_p2_jump = valid_bind_or_default(global.bind_p2_jump, ord("W"));
global.bind_p2_crouch = valid_bind_or_default(global.bind_p2_crouch, ord("S"));
global.bind_p2_up = valid_bind_or_default(global.bind_p2_up, ord("W"));
global.bind_p2_down = valid_bind_or_default(global.bind_p2_down, ord("S"));
global.bind_p2_left = valid_bind_or_default(global.bind_p2_left, ord("A"));
global.bind_p2_right = valid_bind_or_default(global.bind_p2_right, ord("D"));
global.bind_p2_sprint = valid_bind_or_default(global.bind_p2_sprint, vk_shift);
global.bind_p2_ability_dk = valid_bind_or_default(global.bind_p2_ability_dk, ord("F"));
global.bind_p2_ability_mario = valid_bind_or_default(global.bind_p2_ability_mario, ord("F"));
global.bind_p2_dive = valid_bind_or_default(global.bind_p2_dive, ord("S"));
global.bind_p2_dk_launch = valid_bind_or_default(global.bind_p2_dk_launch, ord("F"));
if (global.bind_p2_dk_launch == ord("Q")) global.bind_p2_dk_launch = ord("F");
global.bind_p2_select = valid_bind_or_default(global.bind_p2_select, ord("E"));
global.bind_p2_world_jump = valid_bind_or_default(global.bind_p2_world_jump, ord("F"));
if (global.bind_p2_world_jump == ord("W")) global.bind_p2_world_jump = ord("F");
global.bind_p2_world_sprint = valid_bind_or_default(global.bind_p2_world_sprint, vk_shift);
global.bind_p2_return = valid_bind_or_default(global.bind_p2_return, vk_escape);
global.bind_p2_map = valid_bind_or_default(global.bind_p2_map, ord("M"));
global.bind_p2_dk_punch = valid_bind_or_default(global.bind_p2_dk_punch, ord("K"));

// --- FORCE gp binds valid (skip bad ini values like 33769) ---
if (global.bind_gp_jump < 1000 || global.bind_gp_jump >= 2000)          global.bind_gp_jump = 1000;
if (global.bind_gp_crouch < 1000 || global.bind_gp_crouch >= 2000)      global.bind_gp_crouch = 1001;
if (global.bind_gp_up < 2000 || global.bind_gp_up >= 2004)              global.bind_gp_up = 2002;
if (global.bind_gp_down < 2000 || global.bind_gp_down >= 2004)          global.bind_gp_down = 2003;
if (global.bind_gp_left < 2000 || global.bind_gp_left >= 2004)          global.bind_gp_left = 2000;
if (global.bind_gp_right < 2000 || global.bind_gp_right >= 2004)        global.bind_gp_right = 2001;
if (global.bind_gp_sprint < 1000 || global.bind_gp_sprint >= 2000)      global.bind_gp_sprint = 1002;
if (global.bind_gp_ability_dk < 1000 || global.bind_gp_ability_dk >= 2000)    global.bind_gp_ability_dk = 1002;
if (global.bind_gp_ability_mario < 1000 || global.bind_gp_ability_mario >= 2000) global.bind_gp_ability_mario = 1007;
if (global.bind_gp_dive < 1000 || global.bind_gp_dive >= 2000)          global.bind_gp_dive = 1005;
if (global.bind_gp_dk_launch < 1000 || global.bind_gp_dk_launch >= 2000) global.bind_gp_dk_launch = 1006;
if (global.bind_gp_select < 1000 || global.bind_gp_select >= 2000)      global.bind_gp_select = 1000;
if (global.bind_gp_world_jump < 1000 || global.bind_gp_world_jump >= 2000)  global.bind_gp_world_jump = 1000;
if (global.bind_gp_world_sprint < 1000 || global.bind_gp_world_sprint >= 2000) global.bind_gp_world_sprint = 1002;
if (global.bind_gp_return < 1000 || global.bind_gp_return >= 2000) global.bind_gp_return = 1001;
if (global.bind_gp_map < 1000 || global.bind_gp_map >= 2000) global.bind_gp_map = 1010;
if (global.bind_gp_dk_punch < 1000 || global.bind_gp_dk_punch >= 2000) global.bind_gp_dk_punch = 1002;

show_debug_message("GP BINDS AFTER FIX: jump=" + string(global.bind_gp_jump) + " sprint=" + string(global.bind_gp_sprint) + " select=" + string(global.bind_gp_select) + " up=" + string(global.bind_gp_up));

save_binds();

scr_game_options_ensure();
scr_game_options_apply_audio(1);
scr_game_options_apply_fullscreen();
scr_multiplayer_ensure();

if (!variable_global_exists("on_android")) {
    global.on_android = (os_type == os_android);
}

android_joy_touch = -1;
android_joy_x = 0;
android_joy_y = 0;
android_joy_dx = 0;
android_joy_dy = 0;
android_joy_radius = 64;
android_jump_x = 0;
android_jump_y = 0;
android_ground_x = 0;
android_ground_y = 0;
android_attack_x = 0;
android_attack_y = 0;
android_sprint_x = 0;
android_sprint_y = 0;
android_switch_x = 0;
android_switch_y = 0;
android_pause_x = 0;
android_pause_y = 0;
android_button_radius = 48;
android_jump_prev = false;
android_ground_prev = false;
android_attack_prev = false;
android_sprint_prev = false;
android_switch_prev = false;
android_pause_prev = false;

show_debug_message("CONTROLS LOADED");



// --- REBIND STATE ---
rebinding_index = -1;
waiting_for_release = false;
ignore_input_frames = 0;

waiting_for_neutral = false;
rebind_timer = 0;
rebind_max_time = room_speed * 5;
block_all_input = false;

// --- START REBIND ---
function start_rebind(_index) {
    rebinding_index = _index;
    rebind_timer = 0;

    ignore_input_frames = 6;

    block_all_input = true;
    keyboard_clear(vk_anykey);

    show_debug_message("START REBIND: " + string(_index));
}
