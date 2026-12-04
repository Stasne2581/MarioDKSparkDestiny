menu_timer++;
visible = true;
map_fog_ignore = true;
if (variable_global_exists("start_menu_active") && !global.start_menu_active) exit;

function _menu_indicator_item_y(_state, _idx) {
    if (variable_instance_exists(id, "menu_splash") && _state == menu_splash) return 610;
    if (_state == menu_title) return 286 + _idx * 124;
    if (_state == menu_mode) return 278 + _idx * 125;
    if (_state == menu_players) return 300 + _idx * 130;
    if (_state == menu_files) {
        if (_idx < 3) return 250 + _idx * 125;
        if (_idx < 5) return 650;
        return 720;
    }
    if (_state == menu_options) return 330 + _idx * 125;
    if (variable_instance_exists(id, "menu_coop_join") && _state == menu_coop_join) return 640;
    if (variable_instance_exists(id, "menu_online_lobby") && _state == menu_online_lobby) return 240 + _idx * 76;
    return 475;
}

function _menu_indicator_ease(_p) {
    _p = clamp(_p, 0, 1);
    return 1 - power(1 - _p, 3);
}

function _menu_indicator_current_y() {
    if (!variable_instance_exists(id, "menu_indicator_state")
        || !variable_instance_exists(id, "menu_indicator_anim")
        || !variable_instance_exists(id, "menu_indicator_from_y")
        || !variable_instance_exists(id, "menu_indicator_to_y")
        || menu_indicator_state != menu_state) {
        return _menu_indicator_item_y(menu_state, menu_index);
    }

    if (menu_indicator_anim >= 1) {
        return menu_indicator_to_y;
    }

    return lerp(menu_indicator_from_y, menu_indicator_to_y, _menu_indicator_ease(menu_indicator_anim));
}

function _menu_snap_indicator() {
    var _snap_y = _menu_indicator_item_y(menu_state, menu_index);
    menu_indicator_state = menu_state;
    menu_indicator_from_index = menu_index;
    menu_indicator_to_index = menu_index;
    menu_indicator_from_y = _snap_y;
    menu_indicator_to_y = _snap_y;
    menu_indicator_direction = 0;
    menu_indicator_anim = 1;
}

function _menu_begin_screen_anim(_direction) {
    menu_screen_direction = _direction;
    menu_screen_anim = 0;
    _menu_snap_indicator();
}

function _menu_begin_indicator_anim(_from_index, _to_index, _direction) {
    var _current_y = _menu_indicator_current_y();
    menu_indicator_state = menu_state;
    menu_indicator_from_index = _from_index;
    menu_indicator_to_index = _to_index;
    menu_indicator_from_y = _current_y;
    menu_indicator_to_y = _menu_indicator_item_y(menu_state, _to_index);
    menu_indicator_direction = _direction;
    menu_indicator_anim = 0;
}

function _menu_refresh_file_slots() {
    for (var _slot_i = 0; _slot_i < 3; _slot_i++) {
        var _info = save_slot_info(_slot_i + 1);
        slot_exists[_slot_i] = _info.exists;
        slot_lives[_slot_i] = _info.lives;
        slot_world[_slot_i] = _info.world;
    }
}

function _menu_find_world_target_bubble() {
    var _target_level_index = 0;
    var _first_playable = -1;
    var _last_completed = -1;

    if (variable_global_exists("level_completed") && is_array(global.level_completed)) {
        for (var _level_i = 0; _level_i < array_length(global.level_completed); _level_i++) {
            var _state = global.level_completed[_level_i];

            if (_state == 1 && _first_playable == -1) {
                _first_playable = _level_i;
            }

            if (_state == 2) {
                _last_completed = _level_i;
            }
        }

        if (_last_completed >= 0) {
            var _next_level = min(_last_completed + 1, array_length(global.level_completed) - 1);

            if (_next_level >= 0 && global.level_completed[_next_level] != 0) {
                _target_level_index = _next_level;
            } else {
                _target_level_index = _last_completed;
            }
        } else if (_first_playable != -1) {
            _target_level_index = _first_playable;
        }
    }

    var _target_room = "";
    if (variable_global_exists("level_names")
        && is_array(global.level_names)
        && _target_level_index >= 0
        && _target_level_index < array_length(global.level_names)) {
        _target_room = string(global.level_names[_target_level_index]);
    }

    var _bubble_objects = [
        asset_get_index("oLevel_bubble_1"),
        asset_get_index("oLevel_bubble_2"),
        asset_get_index("oLevel_bubble_3"),
        asset_get_index("oToad_level_bubble")
    ];
    var _indexed_fallback = noone;

    for (var _obj_i = 0; _obj_i < array_length(_bubble_objects); _obj_i++) {
        var _bubble_obj = _bubble_objects[_obj_i];
        if (_bubble_obj == -1) continue;

        for (var _inst_i = 0; _inst_i < instance_number(_bubble_obj); _inst_i++) {
            var _bubble = instance_find(_bubble_obj, _inst_i);
            if (_bubble == noone) continue;

            if (_obj_i == _target_level_index && _indexed_fallback == noone) {
                _indexed_fallback = _bubble;
            }

            if (variable_instance_exists(_bubble, "level_index") && _bubble.level_index == _target_level_index) {
                return _bubble;
            }

            if (_target_room != ""
                && variable_instance_exists(_bubble, "level_room")
                && string(_bubble.level_room) == _target_room) {
                return _bubble;
            }
        }
    }

    if (_indexed_fallback != noone) return _indexed_fallback;

    var _first_bubble_obj = asset_get_index("oLevel_bubble_1");
    if (_first_bubble_obj != -1 && instance_exists(_first_bubble_obj)) {
        return instance_find(_first_bubble_obj, 0);
    }

    return noone;
}

function _menu_place_world_party() {
    var _player_obj = asset_get_index("oPlayer_world");
    if (_player_obj == -1 || !instance_exists(_player_obj)) return false;

    var _player = instance_find(_player_obj, 0);
    if (_player == noone) return false;

    if (!variable_instance_exists(id, "menu_world_spawn_ready") || !menu_world_spawn_ready) {
        menu_world_spawn_x = variable_instance_exists(_player, "xstart") ? _player.xstart : _player.x;
        menu_world_spawn_y = variable_instance_exists(_player, "ystart") ? _player.ystart : _player.y;

        var _spawn_z_offset = variable_instance_exists(_player, "floor_to_player_z") ? _player.floor_to_player_z : 200;
        var _spawn_floor = scr_world_floor_nearest(menu_world_spawn_x, menu_world_spawn_y);
        if (_spawn_floor != noone) {
            menu_world_spawn_z = scr_world_floor_ground_z(_spawn_floor, _spawn_z_offset);
        } else {
            menu_world_spawn_z = variable_instance_exists(_player, "ground_z") ? _player.ground_z : global.height_player_z;
        }

        menu_world_spawn_ready = true;
    }

    _player.x = menu_world_spawn_x;
    _player.y = menu_world_spawn_y;

    var _nearest_floor = scr_world_floor_nearest(_player.x, _player.y);
    if (!scr_world_floor_snap_player_to(_player, _nearest_floor)) {
        var _ground_z = menu_world_spawn_z;
        _player.ground_z = _ground_z;
        _player.z = _ground_z;
        _player.zspd = 0;
        _player.on_ground_z = true;
        _player.xspd = 0;
        _player.yspd = 0;
        global.height_player_z = _ground_z;
    }

    if (variable_instance_exists(_player, "world_jump_wait_release")) {
        _player.world_jump_wait_release = false;
    }

    var _dk_obj = asset_get_index("oDonkey_kong_world");
    if (_dk_obj != -1 && instance_exists(_dk_obj)) {
        var _dk = instance_find(_dk_obj, 0);

        if (_dk != noone) {
            var _dk_y_offset = variable_instance_exists(_dk, "follow_y_offset") ? _dk.follow_y_offset : -1;
            _dk.x = _player.x - 24;
            _dk.y = _player.y + _dk_y_offset;
            _dk.z = variable_instance_exists(_player, "z") ? _player.z : global.height_player_z;
            _dk.xspd = 0;
            _dk.yspd = 0;
            _dk.zspd = 0;

            if (variable_instance_exists(_dk, "follow_buffer")) {
                _dk.follow_buffer = [];
                var _delay = variable_instance_exists(_dk, "follow_delay") ? _dk.follow_delay : 15;

                for (var _buf_i = 0; _buf_i < _delay; _buf_i++) {
                    array_push(_dk.follow_buffer, {
                        x: _dk.x,
                        y: _dk.y,
                        z: _dk.z,
                        facing_left: false,
                        is_jumping: false,
                        on_ground_z: true
                    });
                }
            }
        }
    }

    return true;
}

function _menu_start_save_slot(_slot) {
    _slot = clamp(round(_slot), 1, 3);
    global.current_save_slot = _slot;
    global.save_slot = global.current_save_slot;

    if (os_type == os_switch) {
        load_game_switch(global.current_save_slot);
    } else {
        load_game(global.current_save_slot);
    }

    if (variable_global_exists("online_enabled") && global.online_enabled && global.online_connected) {
        scr_online_prepare_gameplay();
    }

    _menu_place_world_party();
    menu_transitioning = true;
    menu_transition_timer = 0;
    enter_cooldown = menu_transition_duration;
    global.start_menu_camera_transition_active = true;
    global.start_menu_camera_transition_progress = 0;
    global.start_menu_fade_out_active = false;
}

if (!variable_instance_exists(id, "menu_screen_anim")) menu_screen_anim = 1;
if (!variable_instance_exists(id, "menu_screen_anim_duration")) menu_screen_anim_duration = 38;
if (!variable_instance_exists(id, "menu_screen_direction")) menu_screen_direction = 1;
if (!variable_instance_exists(id, "menu_player_positioned")) menu_player_positioned = false;
if (!variable_instance_exists(id, "menu_world_spawn_ready")) menu_world_spawn_ready = false;
if (!variable_instance_exists(id, "menu_world_spawn_x")) menu_world_spawn_x = 1472;
if (!variable_instance_exists(id, "menu_world_spawn_y")) menu_world_spawn_y = 3168;
if (!variable_instance_exists(id, "menu_world_spawn_z")) menu_world_spawn_z = 499;
if (!variable_instance_exists(id, "menu_indicator_state")) menu_indicator_state = menu_state;
if (!variable_instance_exists(id, "menu_indicator_from_index")) menu_indicator_from_index = menu_index;
if (!variable_instance_exists(id, "menu_indicator_to_index")) menu_indicator_to_index = menu_index;
if (!variable_instance_exists(id, "menu_indicator_anim")) menu_indicator_anim = 1;
if (!variable_instance_exists(id, "menu_indicator_duration")) menu_indicator_duration = 8;
if (!variable_instance_exists(id, "menu_indicator_direction")) menu_indicator_direction = 0;
if (!variable_instance_exists(id, "menu_indicator_from_y")) menu_indicator_from_y = _menu_indicator_item_y(menu_state, menu_index);
if (!variable_instance_exists(id, "menu_indicator_to_y")) menu_indicator_to_y = _menu_indicator_item_y(menu_state, menu_index);
if (!variable_instance_exists(id, "menu_intro_flash")) menu_intro_flash = false;
if (!variable_instance_exists(id, "menu_intro_timer")) menu_intro_timer = 0;
if (!variable_instance_exists(id, "menu_intro_white_duration")) menu_intro_white_duration = 42;
if (!variable_instance_exists(id, "menu_intro_menu_fade_duration")) menu_intro_menu_fade_duration = 56;
if (!variable_instance_exists(id, "menu_intro_entry_duration")) menu_intro_entry_duration = 70;
if (!variable_instance_exists(id, "menu_submenu_return_state")) menu_submenu_return_state = menu_splash;
if (!variable_instance_exists(id, "menu_submenu_return_index")) menu_submenu_return_index = 0;
if (!variable_instance_exists(id, "menu_file_action")) menu_file_action = 0;
if (!variable_instance_exists(id, "menu_copy_source")) menu_copy_source = -1;
if (!variable_instance_exists(id, "menu_delete_slot")) menu_delete_slot = -1;
if (!variable_instance_exists(id, "menu_confirm_index")) menu_confirm_index = 1;
if (!variable_instance_exists(id, "menu_file_notice")) menu_file_notice = "";
if (!variable_instance_exists(id, "menu_file_notice_timer")) menu_file_notice_timer = 0;
if (!variable_instance_exists(id, "menu_options_active")) menu_options_active = false;
if (!variable_instance_exists(id, "menu_options_exiting")) menu_options_exiting = false;
if (!variable_instance_exists(id, "menu_rebind_active")) menu_rebind_active = false;
if (!variable_instance_exists(id, "menu_rebind_exiting")) menu_rebind_exiting = false;
if (!variable_instance_exists(id, "menu_coop_mario_joined")) menu_coop_mario_joined = false;
if (!variable_instance_exists(id, "menu_coop_dk_joined")) menu_coop_dk_joined = false;
if (!variable_instance_exists(id, "menu_coop_mario_anim")) menu_coop_mario_anim = 0;
if (!variable_instance_exists(id, "menu_coop_dk_anim")) menu_coop_dk_anim = 0;
if (!variable_instance_exists(id, "menu_coop_ready_pulse")) menu_coop_ready_pulse = 0;
if (!variable_instance_exists(id, "menu_online_lobby")) menu_online_lobby = 8;
if (!variable_instance_exists(id, "menu_online_edit_ip")) menu_online_edit_ip = false;
if (!variable_instance_exists(id, "menu_online_notice_timer")) menu_online_notice_timer = 0;

scr_online_ensure();

if (menu_state != menu_files) {
    menu_file_action = 0;
    menu_copy_source = -1;
    menu_delete_slot = -1;
}

if (menu_file_notice_timer > 0) {
    menu_file_notice_timer--;
}

if (menu_intro_flash) {
    menu_intro_timer++;
}

if (menu_screen_anim < 1) {
    menu_screen_anim = min(1, menu_screen_anim + 1 / max(1, menu_screen_anim_duration));
}

if (menu_indicator_anim < 1) {
    menu_indicator_anim = min(1, menu_indicator_anim + 1 / max(1, menu_indicator_duration));
}

if (!menu_player_positioned) {
    menu_player_positioned = _menu_place_world_party();
}

if (variable_instance_exists(id, "menu_transitioning") && menu_transitioning) {
    menu_transition_timer++;

    var _transition_progress = clamp(menu_transition_timer / max(1, menu_transition_duration), 0, 1);
    global.start_menu_camera_transition_active = true;
    global.start_menu_camera_transition_progress = _transition_progress;

    if (_transition_progress >= 1) {
        if (asset_get_index("title_theme") != -1) {
            audio_stop_sound(title_theme);
        }

        if (asset_get_index("world1theme") != -1 && !audio_is_playing(world1theme)) {
            audio_play_sound(world1theme, 0.1, true, 2);
        }

        global.start_menu_release_lock = 12;
        global.start_menu_requested = false;
        global.start_menu_completed = true;
        global.start_menu_camera_transition_active = false;
        global.start_menu_camera_transition_progress = 1;
        global.start_menu_fade_out_active = false;
        global.start_menu_active = false;

        persistent = false;
        instance_destroy();
    }

    exit;
}

if (nav_cooldown > 0) nav_cooldown--;
if (enter_cooldown > 0) enter_cooldown--;

var _play_dpad_up = scr_gamepad_button_check_pressed(gp_padu);
var _play_dpad_down = scr_gamepad_button_check_pressed(gp_padd);
var _play_dpad_left = scr_gamepad_button_check_pressed(gp_padl);
var _play_dpad_right = scr_gamepad_button_check_pressed(gp_padr);

var _play_stick_h = 0;
var _play_stick_v = 0;
var _play_active_dev = scr_gamepad_active_device();
if (scr_gamepad_slot_readable(_play_active_dev)) {
    _play_stick_h = gamepad_axis_value(_play_active_dev, gp_axislh);
    _play_stick_v = gamepad_axis_value(_play_active_dev, gp_axislv);
}
if (abs(_play_stick_v) < 0.5 && abs(_play_stick_h) < 0.5) {
    var _play_dev_count = scr_gamepad_device_count_safe();
    for (var _pdi = 0; _pdi < _play_dev_count; _pdi++) {
        if (_pdi == _play_active_dev || !scr_gamepad_slot_readable(_pdi)) continue;
        _play_stick_h = gamepad_axis_value(_pdi, gp_axislh);
        _play_stick_v = gamepad_axis_value(_pdi, gp_axislv);
        if (abs(_play_stick_v) > 0.5 || abs(_play_stick_h) > 0.5) break;
    }
}

var _up = keyboard_check(vk_up) || _play_dpad_up || (_play_stick_v < -0.5);
var _down = keyboard_check(vk_down) || _play_dpad_down || (_play_stick_v > 0.5);
var _left = keyboard_check(vk_left) || _play_dpad_left || (_play_stick_h < -0.5);
var _right = keyboard_check(vk_right) || _play_dpad_right || (_play_stick_h > 0.5);
var _select = scr_bind_select_pressed();
var _back = scr_bind_back_pressed();
var _touch = scr_gui_touch_pressed();

if (!is_undefined(_touch) && enter_cooldown <= 0) {
    var _touch_content_x = 150;
    var _hit_menu_index = -1;

    if (menu_state == menu_files && menu_file_action == 4) {
        var _modal_w = 650;
        var _modal_h = 380;
        var _modal_x = display_get_gui_width() * 0.5 - _modal_w * 0.5;
        var _modal_y = display_get_gui_height() * 0.5 - _modal_h * 0.5;
        var _yes_x = _modal_x + 140;
        var _no_x = _modal_x + 360;
        var _yn_y = _modal_y + 286;

        if (scr_gui_point_in_rect(_touch, _yes_x, _yn_y - 44, 180, 88)) {
            menu_confirm_index = 0;
            _select = true;
        } else if (scr_gui_point_in_rect(_touch, _no_x, _yn_y - 44, 180, 88)) {
            menu_confirm_index = 1;
            _select = true;
        }
    } else if (variable_instance_exists(id, "menu_splash") && menu_state == menu_splash) {
        var _splash_button_w = 690;
        var _splash_button_h = 104;
        var _splash_button_x = display_get_gui_width() * 0.5 - _splash_button_w * 0.5;

        var _sy_hit = 610;
        if (scr_gui_point_in_rect(_touch, _splash_button_x, _sy_hit - _splash_button_h * 0.5, _splash_button_w, _splash_button_h)) {
            _hit_menu_index = 0;
        }
    } else if (menu_state == menu_title) {
        for (var _t_hit = 0; _t_hit < 4; _t_hit++) {
            var _ty_hit = 286 + _t_hit * 124;
            if (scr_gui_point_in_rect(_touch, _touch_content_x + 48, _ty_hit - 58, 640, 116)) {
                _hit_menu_index = _t_hit;
                break;
            }
        }
    } else if (menu_state == menu_mode) {
        for (var _m_hit = 0; _m_hit < array_length(mode_items); _m_hit++) {
            var _my_hit = 278 + _m_hit * 125;
            if (scr_gui_point_in_rect(_touch, _touch_content_x + 48, _my_hit - 58, 640, 116)) {
                _hit_menu_index = _m_hit;
                break;
            }
        }
    } else if (menu_state == menu_players) {
        for (var _p_hit = 0; _p_hit < array_length(player_items); _p_hit++) {
            var _py_hit = 300 + _p_hit * 130;
            if (scr_gui_point_in_rect(_touch, _touch_content_x + 48, _py_hit - 58, 640, 116)) {
                _hit_menu_index = _p_hit;
                break;
            }
        }
    } else if (menu_state == menu_options) {
        for (var _o_hit = 0; _o_hit < array_length(options_items); _o_hit++) {
            var _oy_hit = 330 + _o_hit * 125;
            if (scr_gui_point_in_rect(_touch, _touch_content_x + 48, _oy_hit - 58, 640, 116)) {
                _hit_menu_index = _o_hit;
                break;
            }
        }
    } else if (menu_state == menu_files) {
        for (var _slot_hit = 0; _slot_hit < 3; _slot_hit++) {
            var _fy_hit = 250 + _slot_hit * 125;
            if (scr_gui_point_in_rect(_touch, _touch_content_x + 48, _fy_hit - 48, 500, 96)) {
                _hit_menu_index = _slot_hit;
                break;
            }
        }

        if (menu_file_action == 0 && _hit_menu_index == -1) {
            if (scr_gui_point_in_rect(_touch, _touch_content_x + 48, 650 - 37, 230, 74)) {
                _hit_menu_index = 3;
            } else if (scr_gui_point_in_rect(_touch, _touch_content_x + 294, 650 - 37, 255, 74)) {
                _hit_menu_index = 4;
            } else if (scr_gui_point_in_rect(_touch, _touch_content_x + 48, 720 - 35, 380, 70)) {
                _hit_menu_index = 5;
            }
        }
    } else if (variable_instance_exists(id, "menu_coop_join") && menu_state == menu_coop_join) {
        if (menu_coop_mario_joined && menu_coop_dk_joined) {
            var _ready_x = _touch_content_x + 12 + 650 * 0.5 - 150;
            var _ready_y = 142 + 462;
            if (scr_gui_point_in_rect(_touch, _ready_x, _ready_y - 39, 300, 78)) {
                _hit_menu_index = 0;
            }
        }
    } else if (variable_instance_exists(id, "menu_online_lobby") && menu_state == menu_online_lobby) {
        for (var _on_hit = 0; _on_hit < 6; _on_hit++) {
            var _on_y_hit = 240 + _on_hit * 76;
            if (scr_gui_point_in_rect(_touch, _touch_content_x + 48, _on_y_hit - 40, 520, 80)) {
                _hit_menu_index = _on_hit;
                break;
            }
        }
    }

    if (_hit_menu_index != -1) {
        var _old_touch_index = menu_index;
        menu_index = _hit_menu_index;
        if (_old_touch_index != menu_index) {
            _menu_begin_indicator_anim(_old_touch_index, menu_index, (_old_touch_index < menu_index) ? 1 : -1);
        }
        _select = true;
    }
}

if (variable_instance_exists(id, "menu_coop_join") && menu_state == menu_coop_join) {
    if (menu_coop_mario_joined) menu_coop_mario_anim = min(1, menu_coop_mario_anim + 1 / 28);
    if (menu_coop_dk_joined) menu_coop_dk_anim = min(1, menu_coop_dk_anim + 1 / 28);
    menu_coop_ready_pulse++;

    if (_back && enter_cooldown <= 0) {
        menu_coop_mario_joined = false;
        menu_coop_dk_joined = false;
        menu_coop_mario_anim = 0;
        menu_coop_dk_anim = 0;
        global.coop_enabled = false;
        global.coop_p1_device = -1;
        global.coop_p2_device = -999;
        global.coop_mario_input_slot = 1;
        global.coop_dk_input_slot = 2;
        _menu_begin_screen_anim(-1);
        menu_state = menu_players;
        menu_index = 1;

        var _coop_back_snd = asset_get_index("menu_switch_sound");
        if (_coop_back_snd != -1) audio_play_sound(_coop_back_snd, 4, false);
        enter_cooldown = 10;
        exit;
    }

    var _join_device = -999;
    if (!menu_coop_mario_joined) {
        _join_device = scr_multiplayer_join_input(-999);
        if (_join_device != -999) {
            menu_coop_mario_joined = true;
            menu_coop_mario_anim = 0;
            var _mario_slot = (_join_device == -2) ? 2 : 1;
            global.coop_mario_input_slot = _mario_slot;
            global.coop_dk_input_slot = 3 - _mario_slot;
            scr_multiplayer_slot_device_set(_mario_slot, _join_device);
            scr_multiplayer_slot_device_set(3 - _mario_slot, -999);

            var _mario_join_snd = asset_get_index("other_menu_switch");
            if (_mario_join_snd != -1) audio_play_sound(_mario_join_snd, 4, false);
        }
    } else if (!menu_coop_dk_joined) {
        var _mario_taken_slot = scr_coop_actor_input_slot("mario");
        var _mario_taken_device = scr_multiplayer_slot_device_get(_mario_taken_slot);
        _join_device = scr_multiplayer_join_input(_mario_taken_device);
        if (_join_device != -999) {
            menu_coop_dk_joined = true;
            menu_coop_dk_anim = 0;
            var _dk_slot = 3 - _mario_taken_slot;
            global.coop_dk_input_slot = _dk_slot;
            scr_multiplayer_slot_device_set(_dk_slot, _join_device);

            var _dk_join_snd = asset_get_index("other_menu_switch");
            if (_dk_join_snd != -1) audio_play_sound(_dk_join_snd, 4, false);
        }
    }

    if (menu_coop_mario_joined && menu_coop_dk_joined && _select && enter_cooldown <= 0) {
        global.coop_enabled = true;
        global.noDK = false;
        global.current_save_slot = variable_global_exists("current_save_slot") ? global.current_save_slot : 1;
        global.save_slot = global.current_save_slot;

        if (os_type == os_switch) {
            load_game_switch(global.current_save_slot);
        } else {
            load_game(global.current_save_slot);
        }

        global.coop_life_p1 = variable_global_exists("life") ? global.life : 5;
        global.coop_life_p2 = variable_global_exists("life") ? global.life : 5;

        var _dk_world_obj = asset_get_index("oDonkey_kong_world");
        if (_dk_world_obj != -1 && !instance_exists(_dk_world_obj) && instance_exists(oPlayer_world)) {
            var _wm_player = instance_find(oPlayer_world, 0);
            instance_create_layer(_wm_player.x - 24, _wm_player.y - 1, _wm_player.layer, _dk_world_obj);
        }

        _menu_place_world_party();
        menu_transitioning = true;
        menu_transition_timer = 0;
        enter_cooldown = menu_transition_duration;
        global.start_menu_camera_transition_active = true;
        global.start_menu_camera_transition_progress = 0;
        global.start_menu_fade_out_active = false;

        var _coop_start_snd = asset_get_index("entering_sound");
        if (_coop_start_snd != -1) audio_play_sound(_coop_start_snd, 4, false);
    }

    exit;
}

if (variable_instance_exists(id, "menu_online_lobby") && menu_state == menu_online_lobby) {
    scr_online_ensure();

    if (global.online_role == "client"
        && global.online_connect_started_at > 0
        && !global.online_connected
        && current_time - global.online_connect_started_at > global.online_connect_timeout_ms) {
        if (scr_online_socket_valid(global.online_socket)) {
            network_destroy(global.online_socket);
        }

        global.online_socket = noone;
        global.online_peer_socket = noone;
        global.online_enabled = false;
        global.online_connect_started_at = 0;
        global.online_last_error = "Timeout vers " + scr_online_endpoint_text();
        scr_online_set_status("TIMEOUT - VERIFIE RADMIN/IP", "TIMEOUT - CHECK RADMIN/IP");
    }

    if (global.online_pending_save_slot > 0 && global.online_role == "client") {
        var _client_start_slot = global.online_pending_save_slot;
        global.online_pending_save_slot = 0;
        _menu_start_save_slot(_client_start_slot);
        exit;
    }

    // --- Virtual keyboard open shortcuts (F2 or A x4) ---
    if (!vk_open && !menu_online_edit_ip && enter_cooldown <= 0) {
        if (keyboard_check_pressed(vk_f2)) {
            vk_from_menu_index = menu_index;
            vk_open = true;
            vk_text = scr_online_endpoint_text();
            vk_cursor = string_length(vk_text);
            vk_row = 0;
            vk_col = 0;
            vk_nav_cooldown = 0;
            vk_modified = false;
            enter_cooldown = 10;
            vk_open_cooldown = 15;
        }

        var _a_dev = scr_gamepad_active_device();
        if (scr_gamepad_slot_readable(_a_dev) && scr_gamepad_button_check_pressed(_a_dev, gp_face1)) {
            vk_a_timer = 60;
            vk_a_count++;
            if (vk_a_count >= 4) {
                vk_from_menu_index = menu_index;
                vk_open = true;
                vk_text = scr_online_endpoint_text();
                vk_cursor = string_length(vk_text);
                vk_row = 0;
                vk_col = 0;
                vk_nav_cooldown = 0;
                vk_modified = false;
                enter_cooldown = 10;
                vk_open_cooldown = 15;
                vk_a_count = 0;
            }
        }
        if (vk_a_timer > 0) {
            vk_a_timer--;
        } else {
            vk_a_count = 0;
        }
    }

    // --- Virtual keyboard navigation ---
    if (vk_open) {
        if (vk_nav_cooldown > 0) vk_nav_cooldown--;
        if (vk_open_cooldown > 0) vk_open_cooldown--;

        var _vk_up = keyboard_check_pressed(vk_up) || _play_dpad_up || (_play_stick_v < -0.5);
        var _vk_down = keyboard_check_pressed(vk_down) || _play_dpad_down || (_play_stick_v > 0.5);
        var _vk_left = keyboard_check_pressed(vk_left) || _play_dpad_left || (_play_stick_h < -0.5);
        var _vk_right = keyboard_check_pressed(vk_right) || _play_dpad_right || (_play_stick_h > 0.5);
        var _vk_confirm = _select;
        var _vk_cancel = _back;

        // Navigation cooldown for held directions
        var _vk_dir_held = false;
        if (abs(_play_stick_h) > 0.5 || abs(_play_stick_v) > 0.5) _vk_dir_held = true;
        if (_play_dpad_up || _play_dpad_down || _play_dpad_left || _play_dpad_right) _vk_dir_held = true;
        if (keyboard_check(vk_up) || keyboard_check(vk_down) || keyboard_check(vk_left) || keyboard_check(vk_right)) _vk_dir_held = true;

        var _vk_move = false;
        if (vk_nav_cooldown <= 0 && _vk_dir_held) {
            _vk_move = true;
            vk_nav_cooldown = 8;
        }

        if (_vk_move || (_vk_up && vk_nav_cooldown <= 0) || (_vk_down && vk_nav_cooldown <= 0)
            || (_vk_left && vk_nav_cooldown <= 0) || (_vk_right && vk_nav_cooldown <= 0)) {

            if (_vk_up && vk_row > 0) { vk_row--; vk_col = min(vk_col, array_length(vk_keys[vk_row]) - 1); }
            if (_vk_down && vk_row < array_length(vk_keys) - 1) { vk_row++; vk_col = min(vk_col, array_length(vk_keys[vk_row]) - 1); }
            if (_vk_left && vk_col > 0) vk_col--;
            if (_vk_right && vk_col < array_length(vk_keys[vk_row]) - 1) vk_col++;

            var _vk_nav_snd = asset_get_index("menu_switch_sound");
            if (_vk_nav_snd != -1) audio_play_sound(_vk_nav_snd, 4, false);
        }

        // Confirm key
        if (_vk_confirm && enter_cooldown <= 0 && vk_open_cooldown <= 0) {
            var _key = vk_keys[vk_row][vk_col];

            if (_key == "<-") {
                if (vk_cursor > 0) {
                    vk_text = string_delete(vk_text, vk_cursor, 1);
                    vk_cursor--;
                }
            } else if (_key == "OK") {
                var _ep = scr_online_parse_endpoint(vk_text);
                global.online_join_ip = string(_ep[0]);
                global.online_port = _ep[1];
                scr_online_set_status("ADRESSE: " + scr_online_endpoint_text(), "ADDRESS: " + scr_online_endpoint_text());
                vk_open = false;
                keyboard_string = "";
                enter_cooldown = 12;
                var _vk_snd = asset_get_index("menu_switch_sound");
                if (_vk_snd != -1) audio_play_sound(_vk_snd, 4, false);
            } else if (_key == "CLR") {
                vk_text = "";
                vk_cursor = 0;
            } else {
                if (string_length(vk_text) < 30) {
                    if (!vk_modified) { vk_text = ""; vk_cursor = 0; vk_modified = true; }
                    vk_text += _key;
                    vk_cursor++;
                }
            }

            var _vk_select_snd = asset_get_index("menu_switch_sound");
            if (_vk_select_snd != -1 && _key != "OK") audio_play_sound(_vk_select_snd, 4, false);
        }

        // Cancel
        if (_vk_cancel && enter_cooldown <= 0 && vk_open_cooldown <= 0) {
            vk_open = false;
            enter_cooldown = 10;
            var _vk_back_snd = asset_get_index("menu_switch_sound");
            if (_vk_back_snd != -1) audio_play_sound(_vk_back_snd, 4, false);
        }

        // Keyboard text input (physical keyboard)
        var _raw_key = keyboard_lastkey;
        var _key_just_pressed = (_raw_key != -1 && _raw_key != vk_last_key);
        vk_last_key = _raw_key;

        if (_key_just_pressed && _raw_key != vk_left && _raw_key != vk_right
            && _raw_key != vk_up && _raw_key != vk_down
            && _raw_key != vk_enter && _raw_key != vk_escape) {
            var _ch = _raw_key;
            var _add_ch = "";
            if (_ch >= ord("0") && _ch <= ord("9")) _add_ch = chr(_ch);
            else if (_ch >= ord("a") && _ch <= ord("z")) _add_ch = chr(_ch);
            else if (_ch >= ord("A") && _ch <= ord("Z")) _add_ch = chr(_ch + 32);
            else if (_ch == ord(".")) _add_ch = ".";
            else if (_ch == ord(":")) _add_ch = ":";
            else if (_ch == ord("-")) _add_ch = "-";
            else if (_ch == ord(" ")) _add_ch = " ";

            if (_add_ch != "") {
                if (!vk_modified) { vk_text = ""; vk_cursor = 0; vk_modified = true; }
                if (string_length(vk_text) < 30) {
                    vk_text += _add_ch;
                    vk_cursor++;
                }
            } else if (_ch == vk_backspace || _ch == vk_delete) {
                if (vk_cursor > 0) {
                    vk_text = string_delete(vk_text, vk_cursor, 1);
                    vk_cursor--;
                }
            }
            keyboard_clear(_raw_key);
        }

        exit;
    }

    if (menu_online_edit_ip) {
        if ((_select || _back) && enter_cooldown <= 0) {
            if (_select) {
                var _endpoint_done = scr_online_parse_endpoint(keyboard_string);
                global.online_join_ip = string(_endpoint_done[0]);
                global.online_port = _endpoint_done[1];
                scr_online_set_status("ADRESSE: " + scr_online_endpoint_text(), "ADDRESS: " + scr_online_endpoint_text());
            }

            menu_online_edit_ip = false;
            keyboard_string = "";
            enter_cooldown = 10;

            var _ip_done_snd = asset_get_index("menu_switch_sound");
            if (_ip_done_snd != -1) audio_play_sound(_ip_done_snd, 4, false);
        }

        exit;
    }

    if (global.online_role == "host"
        && global.online_connected
        && global.online_local_ready
        && global.online_peer_ready
        && !global.online_host_choosing_save) {
        scr_online_send_peer("HOST_SAVE");
        global.online_host_choosing_save = true;
        global.online_waiting_for_host_save = false;
        global.online_enabled = true;
        global.noDK = false;
        _menu_begin_screen_anim(1);
        menu_state = menu_files;
        menu_index = 0;
        _menu_snap_indicator();
        enter_cooldown = 10;
        exit;
    } else if (global.online_role == "client"
        && global.online_connected
        && global.online_local_ready
        && global.online_peer_ready) {
        global.online_waiting_for_host_save = true;
        scr_online_set_status("EN ATTENTE DE LA SAVE DU HOST", "WAITING FOR HOST SAVE");
    }
}

if (menu_state == menu_files && menu_file_action == 4) {
    if (nav_cooldown <= 0 && (_left || _right || _up || _down)) {
        menu_confirm_index = 1 - menu_confirm_index;
        var _confirm_nav_snd = asset_get_index("menu_switch_sound");
        if (_confirm_nav_snd != -1) audio_play_sound(_confirm_nav_snd, 4, false);
        nav_cooldown = nav_delay;
    }

    if (_back && enter_cooldown <= 0) {
        menu_file_action = 3;
        menu_confirm_index = 1;
        var _confirm_back_snd = asset_get_index("menu_switch_sound");
        if (_confirm_back_snd != -1) audio_play_sound(_confirm_back_snd, 4, false);
        enter_cooldown = 10;
        exit;
    }

    if (!_select || enter_cooldown > 0) exit;

    var _confirm_select_snd = asset_get_index("other_menu_switch");
    if (_confirm_select_snd != -1) audio_play_sound(_confirm_select_snd, 4, false);

    if (menu_confirm_index == 0) {
        if (menu_delete_slot >= 0 && save_slot_delete(menu_delete_slot + 1)) {
            _menu_refresh_file_slots();
            menu_file_notice = scr_tr("SAUVEGARDE SUPPRIMEE", "SAVE DELETED");
        } else {
            menu_file_notice = scr_tr("AUCUNE SAUVEGARDE", "NO SAVE DATA");
        }

        menu_file_notice_timer = 90;
    }

    menu_index = clamp(menu_delete_slot, 0, 2);
    menu_file_action = 0;
    menu_delete_slot = -1;
    menu_confirm_index = 1;
    _menu_snap_indicator();
    enter_cooldown = 10;
    exit;
}

if (menu_state == menu_option_settings) {
    if (menu_options_exiting) {
        if (scr_options_menu_exit_step(0.2)) {
            menu_state = menu_submenu_return_state;
            menu_index = menu_submenu_return_index;
            _menu_begin_screen_anim(-1);
            menu_options_active = false;
            menu_options_exiting = false;
            enter_cooldown = 10;
        }

        exit;
    }

    if (!menu_options_active) {
        scr_options_menu_begin();
        menu_options_active = true;
    }

    if (scr_options_menu_step(_back) && enter_cooldown <= 0) {
        menu_options_exiting = true;

        var _options_back_snd = asset_get_index("menu_switch_sound");
        if (_options_back_snd != -1) audio_play_sound(_options_back_snd, 4, false);

        enter_cooldown = 10;
    }

    exit;
} else {
    menu_options_active = false;
    menu_options_exiting = false;
}

if (menu_state == menu_rebind) {
    if (menu_rebind_exiting) {
        if (scr_controls_menu_exit_step(0.2)) {
            menu_state = menu_submenu_return_state;
            menu_index = menu_submenu_return_index;
            _menu_begin_screen_anim(-1);
            menu_rebind_active = false;
            menu_rebind_exiting = false;
            if (variable_global_exists("controls_menu_context")) global.controls_menu_context = undefined;
            enter_cooldown = 10;
        }

        exit;
    }

    if (!menu_rebind_active) {
        if (menu_submenu_return_state == menu_title) {
            global.controls_menu_context = 0;
        }
        scr_controls_menu_begin();
        menu_rebind_active = true;
    }

    if (scr_controls_menu_step(_back) && enter_cooldown <= 0) {
        menu_rebind_exiting = true;

        var _rebind_back_snd = asset_get_index("menu_switch_sound");
        if (_rebind_back_snd != -1) audio_play_sound(_rebind_back_snd, 4, false);

        enter_cooldown = 10;
    }

    exit;
} else {
    menu_rebind_active = false;
    menu_rebind_exiting = false;
}

var _item_count = 1;
if (variable_instance_exists(id, "menu_splash") && menu_state == menu_splash) _item_count = 1;
else if (menu_state == menu_title) _item_count = 4;
else if (menu_state == menu_mode) _item_count = array_length(mode_items);
else if (menu_state == menu_players) _item_count = array_length(player_items);
else if (menu_state == menu_files) _item_count = (menu_file_action == 0) ? 6 : 3;
else if (menu_state == menu_options) _item_count = array_length(options_items);
else if (variable_instance_exists(id, "menu_coop_join") && menu_state == menu_coop_join) _item_count = 1;
else if (variable_instance_exists(id, "menu_online_lobby") && menu_state == menu_online_lobby) _item_count = 6;

if (nav_cooldown <= 0 && _item_count > 1) {
    if (menu_state == menu_files && menu_file_action == 0) {
        var _old_file_index = menu_index;
        var _file_nav_dir = 0;

        if (_left || _right) {
            if (menu_index == 3 || menu_index == 4) {
                menu_index = (menu_index == 3) ? 4 : 3;
                _file_nav_dir = _right ? 1 : -1;
            }
        } else if (_down) {
            if (menu_index < 2) {
                menu_index++;
            } else if (menu_index == 2) {
                menu_index = 3;
            } else if (menu_index == 3 || menu_index == 4) {
                menu_index = 5;
            } else {
                menu_index = 0;
            }

            _file_nav_dir = 1;
        } else if (_up) {
            if (menu_index == 0) {
                menu_index = 5;
            } else if (menu_index <= 2) {
                menu_index--;
            } else if (menu_index == 3 || menu_index == 4) {
                menu_index = 2;
            } else {
                menu_index = 3;
            }

            _file_nav_dir = -1;
        }

        if (menu_index != _old_file_index) {
            _menu_begin_indicator_anim(_old_file_index, menu_index, _file_nav_dir);
            var _nav_file_snd = asset_get_index("menu_switch_sound");
            if (_nav_file_snd != -1) audio_play_sound(_nav_file_snd, 4, false);
            nav_cooldown = nav_delay;
        }
    } else if (_down) {
        var _old_down_index = menu_index;
        menu_index = (menu_index + 1) mod _item_count;
        _menu_begin_indicator_anim(_old_down_index, menu_index, 1);
        var _nav_down_snd = asset_get_index("menu_switch_sound");
        if (_nav_down_snd != -1) audio_play_sound(_nav_down_snd, 4, false);
        nav_cooldown = nav_delay;
    } else if (_up) {
        var _old_up_index = menu_index;
        menu_index = (menu_index + _item_count - 1) mod _item_count;
        _menu_begin_indicator_anim(_old_up_index, menu_index, -1);
        var _nav_up_snd = asset_get_index("menu_switch_sound");
        if (_nav_up_snd != -1) audio_play_sound(_nav_up_snd, 4, false);
        nav_cooldown = nav_delay;
    }
}

if (_back && enter_cooldown <= 0) {
    var _handled_back = true;

    if (menu_state == menu_files && menu_file_action != 0) {
        menu_file_action = 0;
        menu_copy_source = -1;
        menu_delete_slot = -1;
        menu_confirm_index = 1;
        _menu_snap_indicator();
    } else if (menu_state == menu_files) {
        if (variable_global_exists("online_enabled") && global.online_enabled && global.online_role == "host" && global.online_host_choosing_save) {
            global.online_host_choosing_save = false;
            global.online_local_ready = false;
            scr_online_send_ready();
            _menu_begin_screen_anim(-1);
            menu_state = menu_online_lobby;
            menu_index = 4;
        } else {
            _menu_begin_screen_anim(-1);
            menu_state = menu_players;
            menu_index = menu_player_choice;
        }
    } else if (menu_state == menu_players) {
        _menu_begin_screen_anim(-1);
        menu_state = menu_mode;
        menu_index = menu_mode_choice;
    } else if (variable_instance_exists(id, "menu_online_lobby") && menu_state == menu_online_lobby) {
        _menu_begin_screen_anim(-1);
        menu_state = menu_players;
        menu_index = 2;
    } else if (menu_state == menu_options) {
        _menu_begin_screen_anim(-1);
        menu_state = menu_options_return_state;
        menu_index = (menu_state == menu_title || (variable_instance_exists(id, "menu_splash") && menu_state == menu_splash)) ? 1 : 2;
    } else if (menu_state == menu_mode) {
        _menu_begin_screen_anim(-1);
        menu_state = menu_title;
        menu_index = 0;
    } else if (menu_state == menu_title) {
        _menu_begin_screen_anim(-1);
        menu_state = menu_splash;
        menu_index = 0;
    } else {
        _handled_back = false;
    }

    if (_handled_back) {
        var _back_snd = asset_get_index("menu_switch_sound");
        if (_back_snd != -1) audio_play_sound(_back_snd, 4, false);
        enter_cooldown = 10;
        exit;
    }
}

if (!_select || enter_cooldown > 0) exit;

var _launching_save = (menu_state == menu_files && menu_file_action == 0 && menu_index < 3);
var _select_snd = asset_get_index(_launching_save ? "entering_sound" : "other_menu_switch");
if (_select_snd != -1) audio_play_sound(_select_snd, 4, false);

switch (menu_state) {
    case menu_splash:
        _menu_begin_screen_anim(1);
        menu_state = menu_title;
        menu_index = 0;
        menu_timer = 0;
        break;

    case menu_title:
        if (menu_index == 0) {
            _menu_begin_screen_anim(1);
            menu_state = menu_mode;
            menu_index = 0;
        } else if (menu_index == 1) {
            menu_submenu_return_state = menu_title;
            menu_submenu_return_index = 1;
            menu_state = menu_option_settings;
            menu_options_active = false;
            menu_options_exiting = false;
            scr_options_menu_begin();
            menu_options_active = true;
        } else if (menu_index == 2) {
            menu_submenu_return_state = menu_title;
            menu_submenu_return_index = 2;
            menu_state = menu_rebind;
            menu_rebind_active = false;
            menu_rebind_exiting = false;
            scr_controls_menu_begin();
            menu_rebind_active = true;
        } else {
            game_end();
        }
        break;

    case menu_mode:
        menu_mode_choice = menu_index;
        if (menu_index == 3) {
            _menu_begin_screen_anim(-1);
            menu_state = menu_title;
            menu_index = 0;
        } else if (menu_index == 2) {
            _menu_begin_screen_anim(1);
            menu_options_return_state = menu_mode;
            menu_state = menu_options;
            menu_options_active = false;
            menu_rebind_active = false;
            menu_index = 0;
        } else {
            _menu_begin_screen_anim(1);
            menu_state = menu_players;
            menu_index = 0;
        }
        break;

    case menu_players:
        if (menu_index == array_length(player_items) - 1) {
            _menu_begin_screen_anim(-1);
            menu_state = menu_mode;
            menu_index = menu_mode_choice;
            break;
        }

        menu_player_choice = menu_index;
        _menu_begin_screen_anim(1);
        if (menu_index == 1) {
            menu_state = menu_coop_join;
            menu_index = 0;
            menu_coop_mario_joined = false;
            menu_coop_dk_joined = false;
            menu_coop_mario_anim = 0;
            menu_coop_dk_anim = 0;
            global.coop_enabled = false;
            global.coop_p1_device = -999;
            global.coop_p2_device = -999;
            global.coop_mario_input_slot = 1;
            global.coop_dk_input_slot = 2;
        } else if (menu_index == 2) {
            menu_state = menu_online_lobby;
            menu_index = 0;
            menu_online_edit_ip = false;
            scr_online_ensure();
        } else {
            global.coop_enabled = false;
            global.coop_mario_input_slot = 1;
            global.coop_dk_input_slot = 2;
            menu_state = menu_files;
            menu_index = 0;
        }
        break;

    case menu_online_lobby:
        scr_online_ensure();

        if (menu_index == 0) {
            scr_online_begin_host(global.online_port);
        } else if (menu_index == 1) {
            scr_online_begin_client(global.online_join_ip, global.online_port);
        } else if (menu_index == 2) {
            keyboard_string = scr_online_endpoint_text();
            menu_online_edit_ip = true;
            enter_cooldown = 12;
        } else if (menu_index == 3) {
            scr_online_set_local_character(scr_online_other_character(global.online_local_character), true);
            scr_online_set_status("PERSONNAGE CHANGE", "CHARACTER CHANGED");
        } else if (menu_index == 4) {
            if (global.online_connected) {
                global.online_local_ready = !global.online_local_ready;
                scr_online_send_ready();
                if (global.online_local_ready) {
                    scr_online_set_status("PRET", "READY");
                } else {
                    scr_online_set_status("PAS PRET", "NOT READY");
                }
            } else if (global.online_role == "host") {
                scr_online_set_status("EN ATTENTE D'UN JOUEUR", "WAITING FOR PLAYER");
            } else {
                scr_online_set_status("CONNECTE-TOI D'ABORD", "CONNECT FIRST");
            }
        } else {
            scr_online_shutdown();
            _menu_begin_screen_anim(-1);
            menu_state = menu_players;
            menu_index = 2;
        }
        break;

    case menu_files:
        if (menu_file_action == 1) {
            if (menu_index < 3 && slot_exists[menu_index]) {
                menu_copy_source = menu_index;
                menu_file_action = 2;
                menu_file_notice = scr_tr("CHOISIS LA DESTINATION", "CHOOSE DESTINATION");
                menu_file_notice_timer = 90;
            } else {
                menu_file_notice = scr_tr("FICHIER VIDE", "EMPTY FILE");
                menu_file_notice_timer = 70;
            }
            break;
        }

        if (menu_file_action == 2) {
            if (menu_copy_source >= 0 && slot_exists[menu_copy_source]) {
                if (save_slot_copy(menu_copy_source + 1, menu_index + 1)) {
                    _menu_refresh_file_slots();
                    menu_file_notice = scr_tr("SAUVEGARDE COPIEE", "SAVE COPIED");
                } else {
                    menu_file_notice = scr_tr("COPIE IMPOSSIBLE", "COPY FAILED");
                }
            } else {
                menu_file_notice = scr_tr("SOURCE VIDE", "EMPTY SOURCE");
            }

            menu_file_notice_timer = 90;
            menu_file_action = 0;
            menu_copy_source = -1;
            break;
        }

        if (menu_file_action == 3) {
            if (menu_index < 3 && slot_exists[menu_index]) {
                menu_delete_slot = menu_index;
                menu_confirm_index = 1;
                menu_file_action = 4;
            } else {
                menu_file_notice = scr_tr("FICHIER VIDE", "EMPTY FILE");
                menu_file_notice_timer = 70;
            }
            break;
        }

        if (menu_index == 3) {
            menu_file_action = 1;
            menu_copy_source = -1;
            menu_index = 0;
            _menu_snap_indicator();
            menu_file_notice = scr_tr("CHOISIS LA SAUVEGARDE A COPIER", "CHOOSE SAVE TO COPY");
            menu_file_notice_timer = 90;
            break;
        }

        if (menu_index == 4) {
            menu_file_action = 3;
            menu_delete_slot = -1;
            menu_index = 0;
            _menu_snap_indicator();
            menu_file_notice = scr_tr("CHOISIS LA SAUVEGARDE A SUPPRIMER", "CHOOSE SAVE TO DELETE");
            menu_file_notice_timer = 90;
            break;
        }

        if (menu_index == 5) {
            if (variable_global_exists("online_enabled") && global.online_enabled && global.online_role == "host" && global.online_host_choosing_save) {
                global.online_host_choosing_save = false;
                global.online_local_ready = false;
                scr_online_send_ready();
                _menu_begin_screen_anim(-1);
                menu_state = menu_online_lobby;
                menu_index = 4;
            } else {
                _menu_begin_screen_anim(-1);
                menu_state = menu_players;
                menu_index = menu_player_choice;
            }
            break;
        }

        if (variable_global_exists("online_enabled") && global.online_enabled && global.online_connected && global.online_role == "host") {
            scr_online_send_peer("SAVE|" + string(menu_index + 1));
        }

        _menu_start_save_slot(menu_index + 1);
        break;

    case menu_options:
        if (menu_index == 0) {
            menu_submenu_return_state = menu_options;
            menu_submenu_return_index = 0;
            menu_state = menu_option_settings;
            menu_options_active = false;
            menu_options_exiting = false;
            scr_options_menu_begin();
            menu_options_active = true;
        } else if (menu_index == 1) {
            menu_submenu_return_state = menu_options;
            menu_submenu_return_index = 1;
            menu_state = menu_rebind;
            menu_rebind_active = false;
            menu_rebind_exiting = false;
            scr_controls_menu_begin();
            menu_rebind_active = true;
        } else {
            _menu_begin_screen_anim(-1);
            menu_state = menu_options_return_state;
            menu_index = (menu_state == menu_title || (variable_instance_exists(id, "menu_splash") && menu_state == menu_splash)) ? 1 : 2;
        }
        break;
}

if (!menu_transitioning) {
    enter_cooldown = 10;
}
