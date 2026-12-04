menu_timer++;

if (!variable_global_exists("world_map_level_entry_lock")) {
    global.world_map_level_entry_lock = 0;
}
if (global.world_map_level_entry_lock > 0) {
    global.world_map_level_entry_lock--;
}

var _title_active = variable_global_exists("start_menu_active") && global.start_menu_active;
if (_title_active) {
    if (menu_open) {
        menu_open = false;
        menu_state = "main";
        global.world_map_paused = false;
        global.is_paused = false;
        scr_game_options_apply_audio(1);
    }

    menu_anim = max(0, menu_anim - 0.18);
    exit;
}

function _world_pause_play(_sound_name, _priority) {
    var _snd = asset_get_index(_sound_name);
    if (_snd != -1) {
        audio_play_sound(_snd, _priority, false);
    }
}

function _world_pause_reset_buttons() {
    for (var _i = 0; _i < array_length(menu_buttons); _i++) {
        var _btn = menu_buttons[_i];
        _btn.x = -760 - _i * 34;
        _btn.y = _btn.target_y;

        menu_buttons[_i] = _btn;
    }

    indicator_x = menu_buttons[0].x - 60;
    indicator_y = menu_buttons[0].y - 20;
    indicator_target_x = indicator_x;
    indicator_target_y = indicator_y;
    slide_in_progress = true;
}

function _world_pause_open() {
    menu_open = true;
    menu_state = "main";
    menu_index = 0;
    pause_first_frame = false;
    menu_select_cooldown = 8;
    global.world_map_paused = true;
    global.is_paused = true;
    global.map_view_active = false;
    scr_game_options_apply_audio(0.35);
    _world_pause_play("pause_menu_enter", 100);
}

function _world_pause_close() {
    menu_open = false;
    menu_state = "main";
    menu_select_cooldown = 8;
    global.world_map_level_entry_lock = max(global.world_map_level_entry_lock, 12);
    global.world_map_paused = false;
    global.is_paused = false;
    scr_game_options_apply_audio(1);
    _world_pause_play("pause_menu_exit", 4);
}

function _world_pause_return_to_title() {
    menu_returning_to_title = true;
    menu_open = false;
    menu_state = "main";
    global.world_map_paused = false;
    global.is_paused = false;
    scr_game_options_apply_audio(1);

    if (asset_get_index("world1theme") != -1) {
        audio_stop_sound(world1theme);
    }

    if (asset_get_index("title_theme") != -1 && !audio_is_playing(title_theme)) {
        audio_play_sound(title_theme, 2, true);
    }

    global.start_menu_requested = true;
    global.start_menu_completed = false;
    global.start_menu_active = false;
    global.start_menu_fade_out_active = false;
    global.start_menu_camera_transition_active = false;
    global.start_menu_camera_transition_progress = 0;
    global.start_menu_intro_flash = true;
    global.start_menu_release_lock = 0;

    room_goto(game_start);
}

var _pause_pressed = keyboard_check_pressed(vk_escape)
    || (variable_global_exists("key_pause_pressed") && global.key_pause_pressed)
    || scr_gamepad_button_check_pressed(gp_start);

if (!menu_open) {
    menu_mode = "pause";
    bubble_id = noone;
    _entry_sound_played = false;

    if (_pause_pressed) {
        _world_pause_open();
    }

    menu_anim = max(0, menu_anim - 0.16);
    exit;
}

global.world_map_paused = true;
global.is_paused = true;

if (menu_mode == "level_entry") {
    menu_anim = min(1, menu_anim + 0.18);

    if (menu_anim < 0.2 && menu_open && !variable_instance_exists(id, "_entry_sound_played")) {
        _entry_sound_played = true;
        _world_pause_play("pause_menu_enter", 100);
    }

    if (menu_nav_cooldown > 0) menu_nav_cooldown--;
    if (menu_select_cooldown > 0) menu_select_cooldown--;

    var _dpad_up_le = scr_gamepad_button_check_pressed(gp_padu);
    var _dpad_down_le = scr_gamepad_button_check_pressed(gp_padd);

    var _stick_v_le = 0;
    var _active_dev_le = scr_gamepad_active_device();
    if (scr_gamepad_slot_readable(_active_dev_le)) {
        _stick_v_le = gamepad_axis_value(_active_dev_le, gp_axislv);
    }
    if (abs(_stick_v_le) < 0.5) {
        var _dev_count_le = scr_gamepad_device_count_safe();
        for (var _di = 0; _di < _dev_count_le; _di++) {
            if (_di == _active_dev_le || !scr_gamepad_slot_readable(_di)) continue;
            _stick_v_le = gamepad_axis_value(_di, gp_axislv);
            if (abs(_stick_v_le) > 0.5) break;
        }
    }

    var _up = keyboard_check_pressed(vk_up) || _dpad_up_le || (_stick_v_le < -0.5);
    var _down = keyboard_check_pressed(vk_down) || _dpad_down_le || (_stick_v_le > 0.5);
    var _select = scr_bind_select_pressed();
    var _back = scr_bind_back_pressed() || _pause_pressed;

    if (_back && menu_select_cooldown <= 0) {
        _world_pause_play("pause_menu_exit", 4);
        menu_open = false;
        menu_mode = "none";
        menu_anim = 0;
        _entry_sound_played = false;
        menu_select_cooldown = 8;
        global.world_map_level_entry_lock = max(global.world_map_level_entry_lock, 12);
        global.world_map_paused = false;
        global.is_paused = false;
        exit;
    }

    if (menu_nav_cooldown <= 0) {
        var _old = menu_index;
        if (_down) menu_index = (menu_index + 1) mod 2;
        if (_up) menu_index = (menu_index - 1 + 2) mod 2;
        if (_old != menu_index) {
            _world_pause_play("menu_switch_sound", 4);
            menu_nav_cooldown = 8;
        }
    }

    if (_select && menu_select_cooldown <= 0) {
        if (menu_index == 1) {
            _world_pause_play("pause_menu_exit", 4);
            menu_open = false;
            menu_mode = "none";
            menu_anim = 0;
            _entry_sound_played = false;
            menu_select_cooldown = 8;
            global.world_map_level_entry_lock = max(global.world_map_level_entry_lock, 12);
            global.world_map_paused = false;
            global.is_paused = false;
            exit;
        }

        if (menu_index == 0 && instance_exists(bubble_id)) {
            _world_pause_play("other_menu_switch", 4);
            with (bubble_id) {
                transition_started = true;
                transition_image = 0;
            }
            menu_open = false;
            menu_mode = "none";
            menu_anim = 0;
            _entry_sound_played = false;
            global.world_map_level_entry_lock = max(global.world_map_level_entry_lock, 30);
            global.world_map_paused = false;
            global.is_paused = false;
            exit;
        }
    }

    exit;
}
menu_anim = min(1, menu_anim + 0.18);

if (!pause_first_frame) {
    pause_first_frame = true;
    _world_pause_reset_buttons();
}

if (menu_state == "controls" || menu_state == "options") {
    var _submenu_back = scr_bind_back_pressed() || _pause_pressed;
    var _submenu_done = false;

    if (menu_state == "options") {
        _submenu_done = scr_options_menu_step(_submenu_back);
    } else {
        _submenu_done = scr_controls_menu_step(_submenu_back);
    }

    if (_submenu_done) {
        menu_state = (menu_state == "options") ? "options_exit" : "controls_exit";
        menu_index = (menu_state == "options_exit") ? 1 : 2;
        menu_select_cooldown = 8;
        _world_pause_play("menu_switch_sound", 4);
    }

    exit;
}

if (menu_state == "controls_exit" || menu_state == "options_exit") {
    var _exit_done = (menu_state == "options_exit") ? scr_options_menu_exit_step(0.2) : scr_controls_menu_exit_step(0.2);

    if (_exit_done) {
        menu_state = "main";
        menu_select_cooldown = 8;
    }

    exit;
}

var _all_slid_in = true;
for (var _button_i = 0; _button_i < array_length(menu_buttons); _button_i++) {
    var _button = menu_buttons[_button_i];

    _button.x = lerp(_button.x, _button.target_x, menu_slide_speed);

    if (abs(_button.x - _button.target_x) > 0.5 || abs(_button.y - _button.target_y) > 0.5) {
        _all_slid_in = false;
    }

    menu_buttons[_button_i] = _button;
}

slide_in_progress = !_all_slid_in;

if (!slide_in_progress) {
    var _selected_button = menu_buttons[menu_index];
    indicator_target_x = _selected_button.x - 60;
    indicator_target_y = _selected_button.y - 20;
}

indicator_x = lerp(indicator_x, indicator_target_x, indicator_slide_speed);
indicator_y = lerp(indicator_y, indicator_target_y, indicator_slide_speed);

if (menu_nav_cooldown > 0) menu_nav_cooldown--;
if (menu_select_cooldown > 0) menu_select_cooldown--;

var _dpad_up = scr_gamepad_button_check_pressed(gp_padu);
var _dpad_down = scr_gamepad_button_check_pressed(gp_padd);
var _dpad_left = scr_gamepad_button_check_pressed(gp_padl);
var _dpad_right = scr_gamepad_button_check_pressed(gp_padr);

var _stick_h = 0;
var _stick_v = 0;
var _active_dev = scr_gamepad_active_device();
if (scr_gamepad_slot_readable(_active_dev)) {
    _stick_h = gamepad_axis_value(_active_dev, gp_axislh);
    _stick_v = gamepad_axis_value(_active_dev, gp_axislv);
}
if (abs(_stick_v) < 0.5 && abs(_stick_h) < 0.5) {
    var _dev_count = scr_gamepad_device_count_safe();
    for (var _di = 0; _di < _dev_count; _di++) {
        if (_di == _active_dev || !scr_gamepad_slot_readable(_di)) continue;
        _stick_h = gamepad_axis_value(_di, gp_axislh);
        _stick_v = gamepad_axis_value(_di, gp_axislv);
        if (abs(_stick_v) > 0.5 || abs(_stick_h) > 0.5) break;
    }
}

var _up = keyboard_check_pressed(vk_up) || _dpad_up || (_stick_v < -0.5);
var _down = keyboard_check_pressed(vk_down) || _dpad_down || (_stick_v > 0.5);
var _left = keyboard_check_pressed(vk_left) || _dpad_left || (_stick_h < -0.5);
var _right = keyboard_check_pressed(vk_right) || _dpad_right || (_stick_h > 0.5);
var _select = scr_bind_select_pressed();
var _back = scr_bind_back_pressed();
var _touch = scr_gui_touch_pressed();

if ((_pause_pressed || _back) && menu_select_cooldown <= 0) {
    _world_pause_close();
    exit;
}

if (!is_undefined(_touch) && menu_select_cooldown <= 0 && !slide_in_progress) {
    var _button_w = variable_instance_exists(id, "menu_button_w") ? menu_button_w : 570;
    var _button_h = variable_instance_exists(id, "menu_button_h") ? menu_button_h : 102;

    for (var _touch_i = 0; _touch_i < array_length(menu_buttons); _touch_i++) {
        var _btn_touch = menu_buttons[_touch_i];

        if (scr_gui_point_in_rect(_touch, _btn_touch.x, _btn_touch.y - _button_h * 0.5, _button_w, _button_h)) {
            menu_index = _touch_i;
            _select = true;
            break;
        }
    }
}

if (menu_nav_cooldown <= 0 && !slide_in_progress) {
    var _old_index = menu_index;

    if (_down || _right) {
        menu_index = (menu_index + 1) mod array_length(menu_buttons);
    } else if (_up || _left) {
        menu_index = (menu_index + array_length(menu_buttons) - 1) mod array_length(menu_buttons);
    }

    if (_old_index != menu_index) {
        _world_pause_play("menu_switch_sound", 4);
        menu_nav_cooldown = 10;
    }
}

if (!_select || menu_select_cooldown > 0 || slide_in_progress) exit;

_world_pause_play("other_menu_switch", 4);

switch (menu_index) {
    case 0:
        _world_pause_close();
        break;

    case 1:
        menu_state = "options";
        scr_options_menu_begin();
        menu_select_cooldown = 8;
        break;

    case 2:
        menu_state = "controls";
        scr_controls_menu_begin();
        menu_select_cooldown = 8;
        break;

    case 3:
        _world_pause_return_to_title();
        break;
}
