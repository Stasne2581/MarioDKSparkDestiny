function scr_helpers(){

}

function scr_audio_sound_valid(_sound) {
    return !is_undefined(_sound) && _sound != noone && _sound != -1;
}

function scr_audio_gain_if_valid(_sound, _gain, _time = 0) {
    if (scr_audio_sound_valid(_sound)) {
        audio_sound_gain(_sound, _gain, _time);
    }
}

function scr_audio_play_asset_if_valid(_asset_name, _priority = 1, _loop = false, _gain = 1) {
    var _asset = asset_get_index(_asset_name);
    if (_asset == -1) return noone;

    var _handle = audio_play_sound(_asset, _priority, _loop);
    if (scr_audio_sound_valid(_handle)) {
        audio_sound_gain(_handle, _gain, 0);
    }

    return _handle;
}

function scr_enemy_combo_sound(_prefix, _combo, _max_sounds, _gain) {
    var _sound_index = clamp(_combo, 1, _max_sounds);
    var _sound = asset_get_index(_prefix + string(_sound_index));

    if (_sound == -1) {
        _sound = asset_get_index("enemy_hit_sfx");
    }

    if (_sound != -1) {
        var _handle = audio_play_sound(_sound, 8, false);
        if (scr_audio_sound_valid(_handle)) {
            audio_sound_gain(_handle, _gain, 0);
        }
    }
}

function scr_enemy_combo_add_life(_actor) {
    if (scr_player_health_actor_valid(_actor) && scr_multiplayer_active()) {
        var _slot = scr_coop_actor_slot(_actor);
        scr_coop_life_set(_slot, scr_coop_life_get(_slot) + 1);

        if (variable_instance_exists(_actor, "life")) {
            _actor.life = scr_coop_life_get(_slot);
        }
    } else {
        if (!variable_global_exists("life")) global.life = 0;
        global.life += 1;

        with (oPlayer) {
            if (variable_instance_exists(id, "life")) life = global.life;
        }

        with (oDonkey_kong) {
            if (variable_instance_exists(id, "life")) life = global.life;
        }
    }

    scr_audio_play_asset_if_valid("one_up_sound", 4, false, 1.25);

    if (!variable_global_exists("life_bar_shake_timer")) global.life_bar_shake_timer = 0;
    if (!variable_global_exists("life_bar_shake_power")) global.life_bar_shake_power = 0;
    global.life_bar_shake_timer = max(global.life_bar_shake_timer, 14);
    global.life_bar_shake_power = max(global.life_bar_shake_power, 4);
}

function scr_enemy_combo_reset_if_grounded(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return;

    if ((variable_instance_exists(_actor, "coop_state") && _actor.coop_state != "alive")
        || (variable_instance_exists(_actor, "on_ground") && _actor.on_ground)) {
        _actor.enemy_air_combo = 0;
    }
}

function scr_enemy_combo_register(_actor) {
    if (!scr_player_health_actor_valid(_actor)) {
        scr_enemy_combo_sound("hit", 1, 7, 1.35);
        return 1;
    }

    if (variable_instance_exists(_actor, "on_ground") && _actor.on_ground) {
        _actor.enemy_air_combo = 0;
    }

    if (!variable_instance_exists(_actor, "enemy_air_combo")) {
        _actor.enemy_air_combo = 0;
    }

    _actor.enemy_air_combo += 1;
    var _combo = _actor.enemy_air_combo;
    var _max_sounds = 7;

    scr_enemy_combo_sound("hit", _combo, _max_sounds, 1.45);

    if (_combo >= _max_sounds) {
        scr_enemy_combo_add_life(_actor);
    }

    return _combo;
}

function scr_koopa_shell_combo_register(_shell, _owner) {
    if (_shell == noone || !instance_exists(_shell)) {
        scr_enemy_combo_sound("koopa_hit", 1, 8, 2.6);
        return 1;
    }

    if (!variable_instance_exists(_shell, "koopa_shell_combo")) {
        _shell.koopa_shell_combo = 0;
    }

    _shell.koopa_shell_combo += 1;
    var _combo = _shell.koopa_shell_combo;
    var _max_sounds = 8;

    scr_enemy_combo_sound("koopa_hit", _combo, _max_sounds, 2.8);

    if (_combo >= _max_sounds && scr_player_health_actor_valid(_owner)) {
        scr_enemy_combo_add_life(_owner);
    }

    return _combo;
}

function scr_gamepad_device_count_safe() {
    var _count = gamepad_get_device_count();

    if (os_type == os_switch) {
        _count = max(_count, 8);
    } else {
        _count = max(_count, 4);
    }

    return _count;
}

function scr_gamepad_slot_readable(_device) {
    return os_type == os_switch || gamepad_is_connected(_device);
}

function scr_gamepad_any_connected() {
    if (os_type == os_switch) return true;

    var _count = scr_gamepad_device_count_safe();
    for (var _i = 0; _i < _count; _i++) {
        if (gamepad_is_connected(_i)) return true;
    }

    return false;
}

function scr_gamepad_active_device() {
    if (!variable_global_exists("input_gamepad_device")) {
        global.input_gamepad_device = 0;
    }

    var _active = clamp(round(global.input_gamepad_device), 0, max(0, scr_gamepad_device_count_safe() - 1));
    if (scr_gamepad_slot_readable(_active)) {
        return _active;
    }

    var _count = scr_gamepad_device_count_safe();
    for (var _i = 0; _i < _count; _i++) {
        if (scr_gamepad_slot_readable(_i)) {
            global.input_gamepad_device = _i;
            return _i;
        }
    }

    global.input_gamepad_device = 0;
    return 0;
}

function scr_gamepad_button_check(_button) {
    var _active = scr_gamepad_active_device();
    if (scr_gamepad_slot_readable(_active) && gamepad_button_check(_active, _button)) return true;

    var _count = scr_gamepad_device_count_safe();
    for (var _i = 0; _i < _count; _i++) {
        if (_i == _active || !scr_gamepad_slot_readable(_i)) continue;
        if (gamepad_button_check(_i, _button)) {
            global.input_gamepad_device = _i;
            return true;
        }
    }

    return false;
}

function scr_gamepad_button_check_pressed(_button) {
    var _active = scr_gamepad_active_device();
    if (scr_gamepad_slot_readable(_active) && gamepad_button_check_pressed(_active, _button)) return true;

    var _count = scr_gamepad_device_count_safe();
    for (var _i = 0; _i < _count; _i++) {
        if (_i == _active || !scr_gamepad_slot_readable(_i)) continue;
        if (gamepad_button_check_pressed(_i, _button)) {
            global.input_gamepad_device = _i;
            return true;
        }
    }

    return false;
}

function scr_gamepad_button_check_released(_button) {
    var _active = scr_gamepad_active_device();
    if (scr_gamepad_slot_readable(_active) && gamepad_button_check_released(_active, _button)) return true;

    var _count = scr_gamepad_device_count_safe();
    for (var _i = 0; _i < _count; _i++) {
        if (_i == _active || !scr_gamepad_slot_readable(_i)) continue;
        if (gamepad_button_check_released(_i, _button)) {
            global.input_gamepad_device = _i;
            return true;
        }
    }

    return false;
}

function scr_gamepad_axis_value(_axis) {
    var _active = scr_gamepad_active_device();
    var _value = 0;

    if (scr_gamepad_slot_readable(_active)) {
        _value = gamepad_axis_value(_active, _axis);
        if (abs(_value) > 0.18) return _value;
    }

    var _count = scr_gamepad_device_count_safe();
    for (var _i = 0; _i < _count; _i++) {
        if (_i == _active || !scr_gamepad_slot_readable(_i)) continue;

        var _candidate = gamepad_axis_value(_i, _axis);
        if (abs(_candidate) > 0.18) {
            global.input_gamepad_device = _i;
            return _candidate;
        }
    }

    return _value;
}

function scr_gamepad_button_check_device(_device, _button) {
    if (_device < 0 || !scr_gamepad_slot_readable(_device)) return false;
    return gamepad_button_check(_device, _button);
}

function scr_gamepad_button_check_pressed_device(_device, _button) {
    if (_device < 0 || !scr_gamepad_slot_readable(_device)) return false;
    return gamepad_button_check_pressed(_device, _button);
}

function scr_gamepad_button_check_released_device(_device, _button) {
    if (_device < 0 || !scr_gamepad_slot_readable(_device)) return false;
    return gamepad_button_check_released(_device, _button);
}

function scr_gamepad_axis_value_device(_device, _axis) {
    if (_device < 0 || !scr_gamepad_slot_readable(_device)) return 0;
    return gamepad_axis_value(_device, _axis);
}

function scr_multiplayer_ensure() {
    if (!variable_global_exists("coop_enabled")) global.coop_enabled = false;
    if (!variable_global_exists("coop_p1_device")) global.coop_p1_device = -1;
    if (!variable_global_exists("coop_p2_device")) global.coop_p2_device = -999;
    if (!variable_global_exists("coop_mario_input_slot")) global.coop_mario_input_slot = 1;
    if (!variable_global_exists("coop_dk_input_slot")) global.coop_dk_input_slot = 2;
    if (!variable_global_exists("controls_menu_player")) global.controls_menu_player = 1;

    if (!variable_global_exists("bind_p2_jump")) global.bind_p2_jump = ord("W");
    if (!variable_global_exists("bind_p2_crouch")) global.bind_p2_crouch = ord("S");
    if (!variable_global_exists("bind_p2_up")) global.bind_p2_up = ord("W");
    if (!variable_global_exists("bind_p2_down")) global.bind_p2_down = ord("S");
    if (!variable_global_exists("bind_p2_left")) global.bind_p2_left = ord("A");
    if (!variable_global_exists("bind_p2_right")) global.bind_p2_right = ord("D");
    if (!variable_global_exists("bind_p2_sprint")) global.bind_p2_sprint = vk_shift;
    if (!variable_global_exists("bind_p2_ability_dk")) global.bind_p2_ability_dk = ord("F");
    if (!variable_global_exists("bind_p2_ability_mario")) global.bind_p2_ability_mario = ord("F");
    if (!variable_global_exists("bind_p2_dive")) global.bind_p2_dive = ord("S");
    if (!variable_global_exists("bind_p2_dk_launch")) global.bind_p2_dk_launch = ord("F");
    else if (global.bind_p2_dk_launch == ord("Q")) global.bind_p2_dk_launch = ord("F");
    if (!variable_global_exists("bind_p2_select")) global.bind_p2_select = ord("E");
    if (!variable_global_exists("bind_p2_world_jump")) global.bind_p2_world_jump = ord("F");
    else if (global.bind_p2_world_jump == ord("W")) global.bind_p2_world_jump = ord("F");
    if (!variable_global_exists("bind_p2_world_sprint")) global.bind_p2_world_sprint = vk_shift;
    if (!variable_global_exists("coop_life_p1")) global.coop_life_p1 = variable_global_exists("life") ? global.life : 5;
    if (!variable_global_exists("coop_life_p2")) global.coop_life_p2 = variable_global_exists("life") ? global.life : 5;
}

function scr_multiplayer_active() {
    return variable_global_exists("coop_enabled") && global.coop_enabled;
}

function scr_multiplayer_slot_device_get(_slot) {
    scr_multiplayer_ensure();
    return (_slot == 2) ? global.coop_p2_device : global.coop_p1_device;
}

function scr_multiplayer_slot_device_set(_slot, _device) {
    scr_multiplayer_ensure();
    if (_slot == 2) global.coop_p2_device = _device;
    else global.coop_p1_device = _device;
}

function scr_coop_actor_input_slot(_actor_name) {
    scr_multiplayer_ensure();
    if (_actor_name == "dk") return clamp(global.coop_dk_input_slot, 1, 2);
    return clamp(global.coop_mario_input_slot, 1, 2);
}

function scr_bind_select_pressed() {
    if (variable_global_exists("key_select") && global.key_select) return true;
    if (variable_global_exists("bind_select") && global.bind_select > 0 && global.bind_select != vk_anykey) {
        if (keyboard_check_pressed(global.bind_select)) return true;
    }
    if (variable_global_exists("bind_gp_select")) {
        // force-clean corrupted values
        if (global.bind_gp_select < 1000 || global.bind_gp_select >= 2000) {
            show_debug_message("SELECT: fixing corrupted bind_gp_select=" + string(global.bind_gp_select));
            global.bind_gp_select = 1000;
        }
        return scr_gamepad_button_check_pressed(global.bind_gp_select - 1000);
    }
    return scr_gamepad_button_check_pressed(0);
}

function scr_bind_back_pressed() {
    if (variable_global_exists("key_return_pressed") && global.key_return_pressed) return true;
    if (variable_global_exists("bind_return") && global.bind_return > 0 && global.bind_return != vk_anykey) {
        if (keyboard_check_pressed(global.bind_return)) return true;
    }
    if (variable_global_exists("bind_gp_return") && global.bind_gp_return >= 1000 && global.bind_gp_return < 2000) {
        return scr_gamepad_button_check_pressed(global.bind_gp_return - 1000);
    }
    return false;
}

function scr_bind_map_pressed() {
    if (variable_global_exists("key_map_pressed") && global.key_map_pressed) return true;
    if (variable_global_exists("bind_map") && global.bind_map > 0 && global.bind_map != vk_anykey) {
        if (keyboard_check_pressed(global.bind_map)) return true;
    }
    if (variable_global_exists("bind_gp_map") && global.bind_gp_map >= 1000 && global.bind_gp_map < 2000) {
        return scr_gamepad_button_check_pressed(global.bind_gp_map - 1000);
    }
    return false;
}

function scr_multiplayer_join_input(_exclude_device) {
    if (keyboard_check_pressed(ord("Z")) || keyboard_check_pressed(vk_enter)) {
        if (_exclude_device != -1) return -1;
    }

    if (keyboard_check_pressed(ord("Q"))
        || keyboard_check_pressed(ord("E"))
        || keyboard_check_pressed(vk_shift)
        || keyboard_check_pressed(ord("F"))) {
        if (_exclude_device != -2) return -2;
    }

    var _count = scr_gamepad_device_count_safe();
    for (var _i = 0; _i < _count; _i++) {
        if (_i == _exclude_device || !scr_gamepad_slot_readable(_i)) continue;
        if (gamepad_button_check_pressed(_i, gp_face1)) return _i;
    }

    return -999;
}

function scr_multiplayer_bind_is_gamepad(_bind) {
    return _bind >= 1000 && _bind < 2000;
}

function scr_multiplayer_bind_is_joystick_axis(_bind) {
    return _bind >= 2000 && _bind < 2004;
}

function scr_multiplayer_bind_axis_held_device(_device, _bind) {
    if (!scr_multiplayer_bind_is_joystick_axis(_bind)) return false;
    var _id = _bind - 2000;
    switch (_id) {
        case 0: return scr_gamepad_axis_value_device(_device, gp_axislh) < -0.5;
        case 1: return scr_gamepad_axis_value_device(_device, gp_axislh) > 0.5;
        case 2: return scr_gamepad_axis_value_device(_device, gp_axislv) < -0.5;
        case 3: return scr_gamepad_axis_value_device(_device, gp_axislv) > 0.5;
    }
    return false;
}

function scr_multiplayer_bind_pressed(_bind, _device, _default_button) {
    if (_bind <= 0 || _bind == vk_anykey) return false;

    if (scr_multiplayer_bind_is_joystick_axis(_bind)) return false;

    if (_device == -1 || _device == -2) {
        return !scr_multiplayer_bind_is_gamepad(_bind) && keyboard_check_pressed(_bind);
    }

    if (_device >= 0) {
        if (scr_multiplayer_bind_is_gamepad(_bind)) {
            return scr_gamepad_button_check_pressed_device(_device, _bind - 1000);
        }

        return _default_button != -1 && scr_gamepad_button_check_pressed_device(_device, _default_button);
    }

    return false;
}

function scr_multiplayer_bind_held(_bind, _device, _default_button) {
    if (_bind <= 0 || _bind == vk_anykey) return false;

    if (scr_multiplayer_bind_is_joystick_axis(_bind)) {
        return _device >= 0 && scr_multiplayer_bind_axis_held_device(_device, _bind);
    }

    if (_device == -1 || _device == -2) {
        return !scr_multiplayer_bind_is_gamepad(_bind) && keyboard_check(_bind);
    }

    if (_device >= 0) {
        if (scr_multiplayer_bind_is_gamepad(_bind)) {
            return scr_gamepad_button_check_device(_device, _bind - 1000);
        }

        return _default_button != -1 && scr_gamepad_button_check_device(_device, _default_button);
    }

    return false;
}

function scr_multiplayer_bind_released(_bind, _device, _default_button) {
    if (_bind <= 0 || _bind == vk_anykey) return false;

    if (scr_multiplayer_bind_is_joystick_axis(_bind)) return false;

    if (_device == -1 || _device == -2) {
        return !scr_multiplayer_bind_is_gamepad(_bind) && keyboard_check_released(_bind);
    }

    if (_device >= 0) {
        if (scr_multiplayer_bind_is_gamepad(_bind)) {
            return scr_gamepad_button_check_released_device(_device, _bind - 1000);
        }

        return _default_button != -1 && scr_gamepad_button_check_released_device(_device, _default_button);
    }

    return false;
}

function scr_control_bind_value(_player, _bind_index) {
    var _use_gp = scr_gamepad_any_connected();

    if (_player == 2) {
        switch (_bind_index) {
            case 0: return global.bind_p2_jump;
            case 1: return global.bind_p2_down;
            case 2: return global.bind_p2_up;
            case 3: return global.bind_p2_down;
            case 4: return global.bind_p2_left;
            case 5: return global.bind_p2_right;
            case 6: return global.bind_p2_sprint;
            case 7: return global.bind_p2_ability_dk;
            case 8: return global.bind_p2_ability_mario;
            case 9: return global.bind_p2_dive;
            case 10: return global.bind_p2_dk_launch;
            case 11: return global.bind_p2_select;
            case 12: return global.bind_p2_world_jump;
            case 13: return global.bind_p2_world_sprint;
            case 14: return global.bind_p2_return;
            case 15: return global.bind_p2_map;
            case 16: return global.bind_p2_dk_punch;
        }
    }

    if (_use_gp) {
        switch (_bind_index) {
            case 0: return global.bind_gp_jump;
            case 1: return global.bind_gp_down;
            case 2: return global.bind_gp_up;
            case 3: return global.bind_gp_down;
            case 4: return global.bind_gp_left;
            case 5: return global.bind_gp_right;
            case 6: return global.bind_gp_sprint;
            case 7: return global.bind_gp_ability_dk;
            case 8: return global.bind_gp_ability_mario;
            case 9: return global.bind_gp_dive;
            case 10: return global.bind_gp_dk_launch;
            case 11: return global.bind_gp_select;
            case 12: return global.bind_gp_world_jump;
            case 13: return global.bind_gp_world_sprint;
            case 14: return global.bind_gp_return;
            case 15: return global.bind_gp_map;
            case 16: return global.bind_gp_dk_punch;
        }
    }

    switch (_bind_index) {
        case 0: return global.bind_jump;
        case 1: return global.bind_down;
        case 2: return global.bind_up;
        case 3: return global.bind_down;
        case 4: return global.bind_left;
        case 5: return global.bind_right;
        case 6: return global.bind_sprint;
        case 7: return global.bind_ability_dk;
        case 8: return global.bind_ability_mario;
        case 9: return global.bind_dive;
        case 10: return global.bind_dk_launch;
        case 11: return global.bind_select;
        case 12: return global.bind_world_jump;
        case 13: return global.bind_world_sprint;
        case 14: return global.bind_return;
        case 15: return global.bind_map;
        case 16: return global.bind_dk_punch;
    }

    return -1;
}

function scr_multiplayer_input_state(_slot, _actor) {
    scr_multiplayer_ensure();
    scr_online_ensure();

    if (scr_online_gameplay_active()) {
        if (scr_online_actor_is_remote(_actor)) {
            return scr_online_empty_input_state();
        }

        if (scr_online_actor_is_local(_actor)) {
            _slot = 1;
        }
    }

    var _device = (_slot == 2) ? global.coop_p2_device : global.coop_p1_device;
    var _bind_player = (_slot == 2) ? 2 : 1;
    var _pad_axis_h = (_device >= 0) ? scr_gamepad_axis_value_device(_device, gp_axislh) : 0;
    var _pad_axis_v = (_device >= 0) ? scr_gamepad_axis_value_device(_device, gp_axislv) : 0;
    var _bind_jump = scr_control_bind_value(_bind_player, 0);
    var _bind_crouch = scr_control_bind_value(_bind_player, 1);
    var _bind_up = scr_control_bind_value(_bind_player, 2);
    var _bind_down = scr_control_bind_value(_bind_player, 3);
    var _bind_left = scr_control_bind_value(_bind_player, 4);
    var _bind_right = scr_control_bind_value(_bind_player, 5);
    var _bind_sprint = scr_control_bind_value(_bind_player, 6);
    var _bind_ability_dk = scr_control_bind_value(_bind_player, 7);
    var _bind_ability_mario = scr_control_bind_value(_bind_player, 8);
    var _bind_dive = scr_control_bind_value(_bind_player, 9);
    var _bind_dk_launch = scr_control_bind_value(_bind_player, 10);
    var _bind_select = scr_control_bind_value(_bind_player, 11);
    var _bind_world_jump = scr_control_bind_value(_bind_player, 12);
    var _bind_world_sprint = scr_control_bind_value(_bind_player, 13);
    var _bind_dk_punch = scr_control_bind_value(_bind_player, 16);

    var _jump_pressed = scr_multiplayer_bind_pressed(_bind_jump, _device, gp_face1);
    var _jump_held = scr_multiplayer_bind_held(_bind_jump, _device, gp_face1);
    var _jump_released = scr_multiplayer_bind_released(_bind_jump, _device, gp_face1);

    function _mp_axis_fallback(_bind, _axis_val, _sign, _dev) {
        return _dev >= 0
            && !scr_multiplayer_bind_is_gamepad(_bind)
            && !scr_multiplayer_bind_is_joystick_axis(_bind)
            && (_axis_val * _sign) > 0.5;
    }

    var _crouch_held = scr_multiplayer_bind_held(_bind_crouch, _device, -1)
        || _mp_axis_fallback(_bind_crouch, _pad_axis_v, 1, _device);

    var _up = scr_multiplayer_bind_held(_bind_up, _device, -1)
        || _mp_axis_fallback(_bind_up, _pad_axis_v, -1, _device);
    var _down = scr_multiplayer_bind_held(_bind_down, _device, -1)
        || _mp_axis_fallback(_bind_down, _pad_axis_v, 1, _device);
    var _left = scr_multiplayer_bind_held(_bind_left, _device, -1)
        || _mp_axis_fallback(_bind_left, _pad_axis_h, -1, _device);
    var _right = scr_multiplayer_bind_held(_bind_right, _device, -1)
        || _mp_axis_fallback(_bind_right, _pad_axis_h, 1, _device);

    var _sprint_pressed = scr_multiplayer_bind_pressed(_bind_sprint, _device, gp_face3);
    var _sprint_held = scr_multiplayer_bind_held(_bind_sprint, _device, gp_face3);
    var _sprint_released = scr_multiplayer_bind_released(_bind_sprint, _device, gp_face3);

    var _dk_punch_pressed = scr_multiplayer_bind_pressed(_bind_dk_punch, _device, gp_face3);
    var _dk_punch_held = scr_multiplayer_bind_held(_bind_dk_punch, _device, gp_face3);
    var _dk_punch_released = scr_multiplayer_bind_released(_bind_dk_punch, _device, gp_face3);

    var _ability_dk_pressed = scr_multiplayer_bind_pressed(_bind_ability_dk, _device, gp_face3);
    var _ability_dk_held = scr_multiplayer_bind_held(_bind_ability_dk, _device, gp_face3);
    var _ability_dk_released = scr_multiplayer_bind_released(_bind_ability_dk, _device, gp_face3);
    var _ability_mario_pressed = scr_multiplayer_bind_pressed(_bind_ability_mario, _device, gp_shoulderrb);

    var _dive_pressed = scr_multiplayer_bind_pressed(_bind_dive, _device, gp_shoulderr);
    var _dk_launch_pressed = scr_multiplayer_bind_pressed(_bind_dk_launch, _device, gp_shoulderlb);
    var _dk_launch_held = scr_multiplayer_bind_held(_bind_dk_launch, _device, gp_shoulderlb);
    var _dk_launch_released = scr_multiplayer_bind_released(_bind_dk_launch, _device, gp_shoulderlb);
    var _select_pressed = scr_multiplayer_bind_pressed(_bind_select, _device, gp_face1);
    var _lb_held = _device >= 0 && scr_gamepad_button_check_device(_device, gp_shoulderl);
    var _rb_held = _device >= 0 && scr_gamepad_button_check_device(_device, gp_shoulderr);
    var _lb_pressed = _device >= 0 && scr_gamepad_button_check_pressed_device(_device, gp_shoulderl);
    var _rb_pressed = _device >= 0 && scr_gamepad_button_check_pressed_device(_device, gp_shoulderr);
    var _pad_bubble_held = _lb_held;
    var _pad_bubble_pressed = _lb_pressed;
    var _p2_keyboard_bubble_pressed = (_slot == 2 && _device == -2) ? keyboard_check_pressed(ord("Q")) : false;
    var _p2_keyboard_bubble_held = (_slot == 2 && _device == -2) ? keyboard_check(ord("Q")) : false;
    var _bubble_pressed = (_actor != "dk" && _dk_launch_pressed) || _pad_bubble_pressed || _p2_keyboard_bubble_pressed;
    var _bubble_held = (_actor != "dk" && _dk_launch_held) || _pad_bubble_held || _p2_keyboard_bubble_held;
    var _bubble_boost_pressed = _sprint_pressed || _rb_pressed;
    var _bubble_boost_held = _sprint_held || _rb_held;

    var _world_jump_pressed = scr_multiplayer_bind_pressed(_bind_world_jump, _device, gp_face1);
    var _world_jump_held = scr_multiplayer_bind_held(_bind_world_jump, _device, gp_face1);
    var _world_jump_released = scr_multiplayer_bind_released(_bind_world_jump, _device, gp_face1);
    var _world_sprint_pressed = scr_multiplayer_bind_pressed(_bind_world_sprint, _device, gp_face3);
    var _world_sprint_held = scr_multiplayer_bind_held(_bind_world_sprint, _device, gp_face3);
    var _world_sprint_released = scr_multiplayer_bind_released(_bind_world_sprint, _device, gp_face3);

    if (_actor == "mario") {
        _ability_dk_pressed = false;
        _ability_dk_held = false;
        _ability_dk_released = false;
        _dk_launch_pressed = false;
        _dk_launch_held = false;
        _dk_launch_released = false;
    } else if (_actor == "dk") {
        _ability_mario_pressed = false;
    }

    var _state = {
        jump_pressed: _jump_pressed,
        jump_held: _jump_held,
        jump_released: _jump_released,
        crouch_pressed: _crouch_held,
        crouch_held: _crouch_held,
        crouch_released: false,
        up: _up,
        down: _down,
        left: _left,
        right: _right,
        sprint_pressed: _sprint_pressed,
        sprint_held: _sprint_held,
        sprint_released: _sprint_released,
        dk_punch_pressed: _dk_punch_pressed,
        dk_punch_held: _dk_punch_held,
        dk_punch_released: _dk_punch_released,
        ability_dk: _ability_dk_pressed,
        ability_dk_held: _ability_dk_held,
        ability_dk_released: _ability_dk_released,
        ability_mario: _ability_mario_pressed,
        dive: _dive_pressed,
        dk_launch_pressed: _dk_launch_pressed,
        dk_launch_held: _dk_launch_held,
        dk_launch_released: _dk_launch_released,
        bubble_pressed: _bubble_pressed,
        bubble_held: _bubble_held,
        bubble_boost_pressed: _bubble_boost_pressed,
        bubble_boost_held: _bubble_boost_held,
        select: _select_pressed,
        world_jump_pressed: _world_jump_pressed,
        world_jump_held: _world_jump_held,
        world_jump_released: _world_jump_released,
        world_sprint_pressed: _world_sprint_pressed,
        world_sprint_held: _world_sprint_held,
        world_sprint_released: _world_sprint_released
    };

    return _state;
}

function scr_multiplayer_apply_input_state(_state) {
    global.key_jump_pressed = _state.jump_pressed;
    global.key_jump_held = _state.jump_held;
    global.key_jump_released = _state.jump_released;
    global.key_crouch_pressed = _state.crouch_pressed;
    global.key_crouch_held = _state.crouch_held;
    global.key_crouch_released = _state.crouch_released;
    global.key_up = _state.up;
    global.key_down = _state.down;
    global.key_left = _state.left;
    global.key_right = _state.right;
    global.key_sprint_pressed = _state.sprint_pressed;
    global.key_sprint_held = _state.sprint_held;
    global.key_sprint_released = _state.sprint_released;
    global.key_dk_punch_pressed = variable_struct_exists(_state, "dk_punch_pressed") && _state.dk_punch_pressed;
    global.key_dk_punch_held = variable_struct_exists(_state, "dk_punch_held") && _state.dk_punch_held;
    global.key_dk_punch_released = variable_struct_exists(_state, "dk_punch_released") && _state.dk_punch_released;
    global.key_ability_dk = _state.ability_dk;
    global.key_ability_dk_held = _state.ability_dk_held;
    global.key_ability_dk_released = _state.ability_dk_released;
    global.key_ability_mario = _state.ability_mario;
    global.key_dive = _state.dive;
    global.key_dk_launch_pressed = _state.dk_launch_pressed;
    global.key_dk_launch_held = _state.dk_launch_held;
    global.key_dk_launch_released = _state.dk_launch_released;
    global.key_bubble_pressed = variable_struct_exists(_state, "bubble_pressed") && _state.bubble_pressed;
    global.key_bubble_held = variable_struct_exists(_state, "bubble_held") && _state.bubble_held;
    global.key_bubble_boost_pressed = variable_struct_exists(_state, "bubble_boost_pressed") && _state.bubble_boost_pressed;
    global.key_bubble_boost_held = variable_struct_exists(_state, "bubble_boost_held") && _state.bubble_boost_held;
    global.key_select = _state.select;
    global.key_world_jump_pressed = _state.world_jump_pressed;
    global.key_world_jump_held = _state.world_jump_held;
    global.key_world_jump_released = _state.world_jump_released;
    global.key_world_sprint_pressed = _state.world_sprint_pressed;
    global.key_world_sprint_held = _state.world_sprint_held;
    global.key_world_sprint_released = _state.world_sprint_released;
}

function scr_multiplayer_apply_player_input(_slot, _actor) {
    scr_multiplayer_apply_input_state(scr_multiplayer_input_state(_slot, _actor));
}

function scr_online_other_character(_actor) {
    return (_actor == "dk") ? "mario" : "dk";
}

function scr_online_empty_input_state() {
    return {
        jump_pressed: false,
        jump_held: false,
        jump_released: false,
        crouch_pressed: false,
        crouch_held: false,
        crouch_released: false,
        up: false,
        down: false,
        left: false,
        right: false,
        sprint_pressed: false,
        sprint_held: false,
        sprint_released: false,
        dk_punch_pressed: false,
        dk_punch_held: false,
        dk_punch_released: false,
        ability_dk: false,
        ability_dk_held: false,
        ability_dk_released: false,
        ability_mario: false,
        dive: false,
        dk_launch_pressed: false,
        dk_launch_held: false,
        dk_launch_released: false,
        bubble_pressed: false,
        bubble_held: false,
        bubble_boost_pressed: false,
        bubble_boost_held: false,
        select: false,
        world_jump_pressed: false,
        world_jump_held: false,
        world_jump_released: false,
        world_sprint_pressed: false,
        world_sprint_held: false,
        world_sprint_released: false
    };
}

function scr_online_gameplay_active() {
    return variable_global_exists("online_gameplay_enabled") && global.online_gameplay_enabled
        && variable_global_exists("online_enabled") && global.online_enabled
        && variable_global_exists("online_connected") && global.online_connected;
}

function scr_online_actor_is_local(_actor) {
    return scr_online_gameplay_active()
        && variable_global_exists("online_local_character")
        && string(global.online_local_character) == string(_actor);
}

function scr_online_actor_is_remote(_actor) {
    return scr_online_gameplay_active()
        && variable_global_exists("online_peer_character")
        && string(global.online_peer_character) == string(_actor);
}

function scr_online_remote_input_state(_actor) {
    scr_online_ensure();

    if (_actor == "dk") {
        return global.online_remote_input_dk;
    }

    return global.online_remote_input_mario;
}

function scr_online_bool_to_packet(_value) {
    return _value ? "1" : "0";
}

function scr_online_packet_to_bool(_value) {
    return real(_value) >= 1;
}

function scr_online_empty_actor_state() {
    return {
        valid: false,
        room_name: "",
        x: 0,
        y: 0,
        z: 0,
        xspd: 0,
        yspd: 0,
        zspd: 0,
        sprite_index: -1,
        image_index: 0,
        image_speed: 0,
        image_xscale: 1,
        image_yscale: 1,
        image_angle: 0,
        image_alpha: 1,
        visible: true,
        facing: 1,
        hp: 0,
        ground_z: 0,
        is_jumping: false,
        on_ground_z: true,
        invincible: false,
        inv_timer: 0,
        air_attack_type: "",
        ground_pound_draw_angle: 0,
        coop_state: "alive"
    };
}

function scr_online_remote_actor_state(_actor) {
    scr_online_ensure();
    return (_actor == "dk") ? global.online_remote_state_dk : global.online_remote_state_mario;
}

function scr_online_sprite_from_packet(_value) {
    var _text = string(_value);
    var _sprite = asset_get_index(_text);
    if (_sprite != -1) return _sprite;

    var _prefix = "ref sprite ";
    if (string_copy(_text, 1, string_length(_prefix)) == _prefix) {
        _sprite = asset_get_index(string_copy(_text, string_length(_prefix) + 1, string_length(_text) - string_length(_prefix)));
        if (_sprite != -1) return _sprite;
    }

    if (string_length(_text) > 0) {
        var _first = string_char_at(_text, 1);
        if (_first == "-" || (_first >= "0" && _first <= "9")) {
            return round(real(_text));
        }
    }

    return -1;
}

function scr_online_apply_remote_actor_packet(_parts) {
    scr_online_ensure();
    if (array_length(_parts) < 19) return;

    var _actor = string(_parts[1]);
    var _state = {
        valid: true,
        room_name: string(_parts[2]),
        x: real(_parts[3]),
        y: real(_parts[4]),
        z: real(_parts[5]),
        xspd: real(_parts[6]),
        yspd: real(_parts[7]),
        zspd: real(_parts[8]),
        sprite_index: scr_online_sprite_from_packet(_parts[9]),
        image_index: real(_parts[10]),
        image_speed: real(_parts[11]),
        image_xscale: real(_parts[12]),
        image_yscale: real(_parts[13]),
        image_angle: real(_parts[14]),
        image_alpha: real(_parts[15]),
        visible: scr_online_packet_to_bool(_parts[16]),
        facing: real(_parts[17]),
        hp: real(_parts[18]),
        ground_z: array_length(_parts) > 19 ? real(_parts[19]) : real(_parts[5]),
        is_jumping: array_length(_parts) > 20 ? scr_online_packet_to_bool(_parts[20]) : false,
        on_ground_z: array_length(_parts) > 21 ? scr_online_packet_to_bool(_parts[21]) : true,
        invincible: array_length(_parts) > 22 ? scr_online_packet_to_bool(_parts[22]) : false,
        inv_timer: array_length(_parts) > 23 ? real(_parts[23]) : 0,
        air_attack_type: array_length(_parts) > 24 ? string(_parts[24]) : "",
        ground_pound_draw_angle: array_length(_parts) > 25 ? real(_parts[25]) : 0,
        coop_state: array_length(_parts) > 26 ? string(_parts[26]) : "alive"
    };

    if (_actor == "dk") {
        global.online_remote_state_dk = _state;
    } else {
        global.online_remote_state_mario = _state;
    }
}

function scr_online_send_actor_state(_actor, _inst) {
    scr_online_ensure();
    if (!scr_online_gameplay_active() || !scr_online_actor_is_local(_actor)) return false;
    if (!instance_exists(_inst)) return false;

    if (variable_instance_exists(_inst, "image_alpha")) _inst.image_alpha = 1;

    var _z = variable_instance_exists(_inst, "z") ? _inst.z : 0;
    var _xspd = variable_instance_exists(_inst, "xspd") ? _inst.xspd : 0;
    var _yspd = variable_instance_exists(_inst, "yspd") ? _inst.yspd : 0;
    var _zspd = variable_instance_exists(_inst, "zspd") ? _inst.zspd : 0;
    var _ground_z = variable_instance_exists(_inst, "ground_z") ? _inst.ground_z : _z;
    var _is_jumping = variable_instance_exists(_inst, "is_jumping") && _inst.is_jumping;
    var _on_ground_z = !variable_instance_exists(_inst, "on_ground_z") || _inst.on_ground_z;
    var _invincible = variable_instance_exists(_inst, "invincible") && _inst.invincible;
    var _inv_timer = variable_instance_exists(_inst, "inv_timer") ? _inst.inv_timer : 0;
    var _air_attack_type = variable_instance_exists(_inst, "air_attack_type") ? string(_inst.air_attack_type) : "";
    var _ground_pound_draw_angle = variable_instance_exists(_inst, "ground_pound_draw_angle") ? _inst.ground_pound_draw_angle : _inst.image_angle;
    var _coop_state = variable_instance_exists(_inst, "coop_state") ? string(_inst.coop_state) : "alive";
    var _facing = 1;

    if (variable_instance_exists(_inst, "facing")) {
        _facing = _inst.facing;
    } else if (variable_instance_exists(_inst, "going_left")) {
        _facing = _inst.going_left ? -1 : 1;
    } else if (variable_instance_exists(_inst, "facing_left")) {
        _facing = _inst.facing_left ? -1 : 1;
    }

    var _hp = variable_instance_exists(_inst, "hp") ? _inst.hp : 0;
    var _sprite_name = sprite_exists(_inst.sprite_index) ? sprite_get_name(_inst.sprite_index) : string(_inst.sprite_index);
    var _packet = "STATE|" + string(_actor)
        + "|" + room_get_name(room)
        + "|" + string(_inst.x)
        + "|" + string(_inst.y)
        + "|" + string(_z)
        + "|" + string(_xspd)
        + "|" + string(_yspd)
        + "|" + string(_zspd)
        + "|" + _sprite_name
        + "|" + string(_inst.image_index)
        + "|" + string(_inst.image_speed)
        + "|" + string(_inst.image_xscale)
        + "|" + string(_inst.image_yscale)
        + "|" + string(_inst.image_angle)
        + "|" + string(_inst.image_alpha)
        + "|" + scr_online_bool_to_packet(_inst.visible)
        + "|" + string(_facing)
        + "|" + string(_hp)
        + "|" + string(_ground_z)
        + "|" + scr_online_bool_to_packet(_is_jumping)
        + "|" + scr_online_bool_to_packet(_on_ground_z)
        + "|" + scr_online_bool_to_packet(_invincible)
        + "|" + string(_inv_timer)
        + "|" + _air_attack_type
        + "|" + string(_ground_pound_draw_angle)
        + "|" + _coop_state;

    var _now = current_time;
    if (_actor == "dk") {
        if (_now - global.online_last_state_time_dk < global.online_state_send_interval_ms && global.online_last_state_packet_dk == _packet) return true;
        global.online_last_state_packet_dk = _packet;
        global.online_last_state_time_dk = _now;
    } else {
        if (_now - global.online_last_state_time_mario < global.online_state_send_interval_ms && global.online_last_state_packet_mario == _packet) return true;
        global.online_last_state_packet_mario = _packet;
        global.online_last_state_time_mario = _now;
    }

    return scr_online_send_peer(_packet);
}

function scr_online_apply_remote_actor_state(_inst, _actor) {
    scr_online_ensure();
    if (!scr_online_gameplay_active() || !scr_online_actor_is_remote(_actor)) return false;
    if (!instance_exists(_inst)) return true;

    var _state = scr_online_remote_actor_state(_actor);
    if (!_state.valid) {
        _inst.image_speed = 0;
        return true;
    }

    if (_state.room_name != room_get_name(room)) {
        _inst.image_speed = 0;
        return true;
    }

    _inst.x = _state.x;
    _inst.y = _state.y;
    if (variable_instance_exists(_inst, "z")) _inst.z = _state.z;
    if (variable_instance_exists(_inst, "xspd")) _inst.xspd = _state.xspd;
    if (variable_instance_exists(_inst, "yspd")) _inst.yspd = _state.yspd;
    if (variable_instance_exists(_inst, "zspd")) _inst.zspd = _state.zspd;
    if (variable_instance_exists(_inst, "ground_z")) _inst.ground_z = _state.ground_z;
    if (variable_instance_exists(_inst, "is_jumping")) _inst.is_jumping = _state.is_jumping;
    if (variable_instance_exists(_inst, "on_ground_z")) _inst.on_ground_z = _state.on_ground_z;

    if (sprite_exists(_state.sprite_index)) {
        _inst.sprite_index = _state.sprite_index;
    }

    _inst.image_index = _state.image_index;
    _inst.image_speed = _state.image_speed;
    _inst.image_xscale = _state.image_xscale;
    _inst.image_yscale = _state.image_yscale;
    _inst.image_angle = _state.image_angle;
    _inst.image_alpha = 1;
    _inst.visible = _state.visible;

    if (variable_instance_exists(_inst, "facing")) _inst.facing = _state.facing;
    if (variable_instance_exists(_inst, "going_left")) _inst.going_left = _state.facing < 0;
    if (variable_instance_exists(_inst, "facing_left")) _inst.facing_left = _state.facing < 0;
    if (variable_instance_exists(_inst, "hp")) _inst.hp = _state.hp;
    if (variable_instance_exists(_inst, "hp_old")) _inst.hp_old = _state.hp;
    if (variable_instance_exists(_inst, "invincible")) _inst.invincible = _state.invincible;
    if (variable_instance_exists(_inst, "inv_timer")) _inst.inv_timer = _state.inv_timer;
    if (variable_instance_exists(_inst, "air_attack_type")) _inst.air_attack_type = _state.air_attack_type;
    if (variable_instance_exists(_inst, "ground_pound_draw_angle")) _inst.ground_pound_draw_angle = _state.ground_pound_draw_angle;
    if (variable_instance_exists(_inst, "coop_state") && _state.coop_state != "death" && _state.coop_state != "bubble") {
        _inst.coop_state = "alive";
    }

    return true;
}

function scr_online_clear_actor_bubble_visual(_inst) {
    if (_inst == noone || !instance_exists(_inst)) return false;
    if (!scr_online_gameplay_active()) return false;

    if (variable_instance_exists(_inst, "coop_state") && (_inst.coop_state == "bubble" || _inst.coop_state == "death")) {
        _inst.coop_state = "alive";
        if (variable_instance_exists(_inst, "coop_state_timer")) _inst.coop_state_timer = 0;
        if (variable_instance_exists(_inst, "coop_life_lost")) _inst.coop_life_lost = false;
    }

    _inst.visible = true;
    _inst.image_alpha = 1;
    return true;
}

function scr_online_find_existing_actor(_object_name) {
    var _obj = asset_get_index(_object_name);
    if (_obj == -1) return noone;
    if (!instance_exists(_obj)) return noone;
    return instance_find(_obj, 0);
}

function scr_online_ensure_actor_instances() {
    if (!scr_online_gameplay_active()) return false;

    global.noDK = false;

    var _room_name = room_get_name(room);
    var _mario_world = scr_online_find_existing_actor("oPlayer_world");
    var _dk_world_obj = asset_get_index("oDonkey_kong_world");

    if (_mario_world != noone && _dk_world_obj != -1 && !instance_exists(_dk_world_obj)) {
        var _world_dk_x = _mario_world.x;
        var _world_dk_y = _mario_world.y - 1;
        var _world_dk_z = variable_instance_exists(_mario_world, "z") ? _mario_world.z : 0;
        var _world_dk_state = scr_online_remote_actor_state("dk");

        if (scr_online_actor_is_remote("dk") && _world_dk_state.valid && _world_dk_state.room_name == _room_name) {
            _world_dk_x = _world_dk_state.x;
            _world_dk_y = _world_dk_state.y;
            _world_dk_z = _world_dk_state.z;
        }

        var _world_dk = instance_create_layer(_world_dk_x, _world_dk_y, _mario_world.layer, _dk_world_obj);
        if (_world_dk != noone) {
            _world_dk.coop_player_slot = scr_coop_actor_input_slot("dk");
            if (variable_instance_exists(_world_dk, "z")) _world_dk.z = _world_dk_z;
            if (variable_instance_exists(_world_dk, "ground_z")) _world_dk.ground_z = _world_dk_z;
            scr_online_clear_actor_bubble_visual(_world_dk);
        }
    }

    var _mario = scr_online_find_existing_actor("oPlayer");
    var _dk_obj = asset_get_index("oDonkey_kong");

    if (_mario != noone && _dk_obj != -1 && !instance_exists(_dk_obj)) {
        var _dk_x = _mario.x + 32;
        var _dk_y = _mario.y;
        var _dk_state = scr_online_remote_actor_state("dk");

        if (scr_online_actor_is_remote("dk") && _dk_state.valid && _dk_state.room_name == _room_name) {
            _dk_x = _dk_state.x;
            _dk_y = _dk_state.y;
        }

        var _dk = instance_create_layer(_dk_x, _dk_y, _mario.layer, _dk_obj);
        if (_dk != noone) {
            _dk.dk_is_controlled = scr_online_actor_is_local("dk");
            _dk.coop_player_slot = scr_coop_actor_input_slot("dk");
            scr_online_clear_actor_bubble_visual(_dk);
        }
    }

    var _existing_mario = scr_online_find_existing_actor("oPlayer");
    if (_existing_mario == noone) _existing_mario = scr_online_find_existing_actor("oPlayer_world");
    scr_online_clear_actor_bubble_visual(_existing_mario);

    var _existing_dk = scr_online_find_existing_actor("oDonkey_kong");
    if (_existing_dk == noone) _existing_dk = scr_online_find_existing_actor("oDonkey_kong_world");
    scr_online_clear_actor_bubble_visual(_existing_dk);

    return true;
}

function scr_online_tick_actor_presence() {
    if (!scr_online_gameplay_active()) return false;

    scr_online_ensure_actor_instances();

    var _local = string(global.online_local_character);
    var _local_inst = scr_online_actor_instance_by_name(_local);
    if (_local_inst != noone) {
        scr_online_send_actor_state(_local, _local_inst);
    }

    var _remote = string(global.online_peer_character);
    var _remote_state = scr_online_remote_actor_state(_remote);

    if (_remote_state.valid && _remote_state.room_name == room_get_name(room)) {
        var _remote_inst = scr_online_actor_instance_by_name(_remote);

        if (_remote_inst == noone) {
            scr_online_ensure_actor_instances();
            _remote_inst = scr_online_actor_instance_by_name(_remote);
        }

        if (_remote_inst != noone) {
            scr_online_apply_remote_actor_state(_remote_inst, _remote);
        }
    }

    return true;
}

function scr_online_actor_name_for_instance(_inst) {
    if (_inst == noone || !instance_exists(_inst)) return "";
    if (_inst.object_index == asset_get_index("oDonkey_kong") || _inst.object_index == asset_get_index("oDonkey_kong_world")) return "dk";
    if (_inst.object_index == asset_get_index("oPlayer") || _inst.object_index == asset_get_index("oPlayer_world")) return "mario";
    return "";
}

function scr_online_actor_instance_by_name(_actor) {
    if (_actor == "dk") {
        var _dk = scr_online_find_existing_actor("oDonkey_kong");
        if (_dk != noone) return _dk;
        return scr_online_find_existing_actor("oDonkey_kong_world");
    }

    var _mario = scr_online_find_existing_actor("oPlayer");
    if (_mario != noone) return _mario;
    return scr_online_find_existing_actor("oPlayer_world");
}

function scr_online_object_prepare_key(_inst) {
    if (_inst == noone || !instance_exists(_inst)) return false;
    if (!variable_instance_exists(_inst, "online_sync_start_x")) _inst.online_sync_start_x = round(_inst.xstart);
    if (!variable_instance_exists(_inst, "online_sync_start_y")) _inst.online_sync_start_y = round(_inst.ystart);
    return true;
}

function scr_online_object_packet_header(_inst, _kind) {
    scr_online_object_prepare_key(_inst);
    return "OBJ|" + room_get_name(room)
        + "|" + object_get_name(_inst.object_index)
        + "|" + string(_inst.online_sync_start_x)
        + "|" + string(_inst.online_sync_start_y)
        + "|" + string(_kind);
}

function scr_online_find_object_by_key(_object_name, _start_x, _start_y) {
    var _obj = asset_get_index(_object_name);
    if (_obj == -1) return noone;

    _start_x = round(real(_start_x));
    _start_y = round(real(_start_y));

    var _best = noone;
    var _best_dist = 999999;
    var _count = instance_number(_obj);

    for (var _i = 0; _i < _count; _i++) {
        var _inst = instance_find(_obj, _i);
        if (_inst == noone || !instance_exists(_inst)) continue;
        scr_online_object_prepare_key(_inst);

        var _dx = abs(_inst.online_sync_start_x - _start_x);
        var _dy = abs(_inst.online_sync_start_y - _start_y);
        var _dist = _dx + _dy;

        if (_dx <= 2 && _dy <= 2) {
            return _inst;
        }

        if (_dist < _best_dist) {
            _best = _inst;
            _best_dist = _dist;
        }
    }

    return (_best_dist <= 8) ? _best : noone;
}

function scr_online_object_remote_locked(_inst) {
    return scr_online_gameplay_active()
        && variable_instance_exists(_inst, "online_remote_control_until")
        && current_time < _inst.online_remote_control_until;
}

function scr_online_burst_brick_particles(_block) {
    if (_block == noone || !instance_exists(_block)) return false;

    var _burst_x = _block.x;
    var _burst_y = _block.y;
    if (sprite_exists(spr_Brick_no_hit)) {
        _burst_x -= sprite_get_xoffset(spr_Brick_no_hit);
        _burst_y -= sprite_get_yoffset(spr_Brick_no_hit);
    }

    var _ps;
    if (_block.layer != -1 && layer_exists(_block.layer)) {
        _ps = part_system_create_layer(_block.layer, false);
    } else {
        _ps = part_system_create();
        part_system_depth(_ps, _block.depth);
    }

    part_particles_burst(_ps, _burst_x, _burst_y, brick_tombe);
    if (scr_audio_sound_valid(snd_break)) audio_play_sound(snd_break, 1, false);
    return true;
}

function scr_online_find_nearby_object(_obj, _x, _y, _radius) {
    if (_obj == -1) return noone;

    var _count = instance_number(_obj);
    for (var _i = 0; _i < _count; _i++) {
        var _inst = instance_find(_obj, _i);
        if (_inst == noone || !instance_exists(_inst)) continue;
        if (point_distance(_inst.x, _inst.y, _x, _y) <= _radius) return _inst;
    }

    return noone;
}

function scr_online_spawn_mushroom_from_block(_block, _ground_pound) {
    if (_block == noone || !instance_exists(_block)) return false;

    var _mushroom_obj = asset_get_index("mushroom");
    if (_mushroom_obj == -1) return false;

    var _spawn_y = _ground_pound
        ? ((variable_instance_exists(_block, "y_start") ? _block.y_start : _block.ystart) + 20)
        : (_block.y - 20);
    var _spawn_x = _block.x;

    if (scr_online_find_nearby_object(_mushroom_obj, _spawn_x, _spawn_y, 28) != noone) {
        return true;
    }

    var _player_layer = layer_get_id("player");
    if (_player_layer != -1) {
        instance_create_layer(_spawn_x, _spawn_y, _player_layer, _mushroom_obj);
    } else if (_block.layer != -1 && layer_exists(_block.layer)) {
        instance_create_layer(_spawn_x, _spawn_y, _block.layer, _mushroom_obj);
    } else {
        instance_create_depth(_spawn_x, _spawn_y, _block.depth, _mushroom_obj);
    }

    return true;
}

function scr_online_send_block_state(_block, _destroyed = false) {
    if (!scr_online_gameplay_active()) return false;
    if (_block == noone || !instance_exists(_block)) return false;
    if (scr_online_object_remote_locked(_block)) return false;

    var _sprite_name = sprite_exists(_block.sprite_index) ? sprite_get_name(_block.sprite_index) : string(_block.sprite_index);
    var _packet = scr_online_object_packet_header(_block, "BLOCK")
        + "|" + scr_online_bool_to_packet(_destroyed)
        + "|" + scr_online_bool_to_packet(variable_instance_exists(_block, "got_hit") && _block.got_hit)
        + "|" + scr_online_bool_to_packet(variable_instance_exists(_block, "is_hit") && _block.is_hit)
        + "|" + scr_online_bool_to_packet(variable_instance_exists(_block, "block_hit_active") && _block.block_hit_active)
        + "|" + scr_online_bool_to_packet(variable_instance_exists(_block, "block_action_done") && _block.block_action_done)
        + "|" + string(variable_instance_exists(_block, "anim_timer") ? _block.anim_timer : 0)
        + "|" + scr_online_bool_to_packet(variable_instance_exists(_block, "hit_from_ground_pound") && _block.hit_from_ground_pound)
        + "|" + string(variable_instance_exists(_block, "block_hits") ? _block.block_hits : 0)
        + "|" + scr_online_bool_to_packet(variable_instance_exists(_block, "champi_spawned") && _block.champi_spawned)
        + "|" + _sprite_name
        + "|" + string(_block.image_index)
        + "|" + string(_block.image_speed)
        + "|" + string(_block.x)
        + "|" + string(_block.y)
        + "|" + scr_online_bool_to_packet(_block.visible);

    if (!_destroyed && variable_instance_exists(_block, "online_last_state_packet") && _block.online_last_state_packet == _packet) {
        return true;
    }

    _block.online_last_state_packet = _packet;
    return scr_online_send_peer(_packet);
}

function scr_online_track_block_state(_block) {
    if (!scr_online_gameplay_active()) return false;
    if (_block == noone || !instance_exists(_block)) return false;
    if (scr_online_object_remote_locked(_block)) return false;

    var _active = (variable_instance_exists(_block, "got_hit") && _block.got_hit)
        || (variable_instance_exists(_block, "is_hit") && _block.is_hit)
        || (variable_instance_exists(_block, "block_hit_active") && _block.block_hit_active)
        || (variable_instance_exists(_block, "anim_timer") && _block.anim_timer > 0);

    if (!_active) return false;
    return scr_online_send_block_state(_block, false);
}

function scr_online_apply_block_packet(_parts) {
    if (array_length(_parts) < 21) return false;
    if (string(_parts[1]) != room_get_name(room)) return false;

    var _block = scr_online_find_object_by_key(string(_parts[2]), _parts[3], _parts[4]);
    if (_block == noone) return false;

    _block.online_remote_control_until = current_time + 450;

    var _destroyed = scr_online_packet_to_bool(_parts[6]);
    if (_destroyed) {
        scr_online_burst_brick_particles(_block);
        with (_block) instance_destroy();
        return true;
    }

    var _was_got_hit = variable_instance_exists(_block, "got_hit") && _block.got_hit;
    var _was_champi_spawned = variable_instance_exists(_block, "champi_spawned") && _block.champi_spawned;

    if (variable_instance_exists(_block, "got_hit")) _block.got_hit = scr_online_packet_to_bool(_parts[7]);
    if (variable_instance_exists(_block, "is_hit")) _block.is_hit = scr_online_packet_to_bool(_parts[8]);
    if (variable_instance_exists(_block, "block_hit_active")) _block.block_hit_active = scr_online_packet_to_bool(_parts[9]);
    if (variable_instance_exists(_block, "block_action_done")) _block.block_action_done = scr_online_packet_to_bool(_parts[10]);
    if (variable_instance_exists(_block, "anim_timer")) _block.anim_timer = real(_parts[11]);
    if (variable_instance_exists(_block, "hit_from_ground_pound")) _block.hit_from_ground_pound = scr_online_packet_to_bool(_parts[12]);
    if (variable_instance_exists(_block, "block_hits")) _block.block_hits = real(_parts[13]);
    if (variable_instance_exists(_block, "champi_spawned")) _block.champi_spawned = scr_online_packet_to_bool(_parts[14]);

    var _sprite = scr_online_sprite_from_packet(_parts[15]);
    if (sprite_exists(_sprite)) _block.sprite_index = _sprite;
    _block.image_index = real(_parts[16]);
    _block.image_speed = real(_parts[17]);
    _block.x = real(_parts[18]);
    _block.y = real(_parts[19]);
    _block.visible = scr_online_packet_to_bool(_parts[20]);

    if (variable_instance_exists(_block, "y_start")) _block.y_start = round(_block.ystart);

    var _ground_pound = scr_online_packet_to_bool(_parts[12]);
    var _got_hit_now = scr_online_packet_to_bool(_parts[7]);
    var _champi_now = scr_online_packet_to_bool(_parts[14]);
    var _obj_name = string(_parts[2]);

    if (_obj_name == "oQblock_mushroom" && !_was_champi_spawned && _champi_now) {
        scr_online_spawn_mushroom_from_block(_block, _ground_pound);
    }

    if (_obj_name == "oLevelBlock" && !_was_got_hit && _got_hit_now && variable_instance_exists(_block, "block_type") && round(_block.block_type) == 5) {
        scr_online_spawn_mushroom_from_block(_block, _ground_pound);
    }

    if (_got_hit_now) {
        if (_obj_name == "oQblock" || _obj_name == "oQblock_piece" || _obj_name == "oQblock_mushroom" || _obj_name == "oQblock_vine") {
            _block.sprite_index = Q_block_dead;
            _block.image_index = 0;
            _block.image_speed = 0;
        } else if (_obj_name == "oLevelBlock" && variable_instance_exists(_block, "got_hit") && variable_instance_exists(_block, "block_type") && round(_block.block_type) != 0) {
            scr_level_block_apply_idle_sprite(_block);
        }
    }

    return true;
}

function scr_online_send_onoff_state() {
    if (!scr_online_gameplay_active()) return false;
    if (!variable_global_exists("on_off_state")) global.on_off_state = true;
    if (!variable_global_exists("on_off_toggle_count")) global.on_off_toggle_count = 0;

    var _packet = "OBJ|" + room_get_name(room)
        + "|oOnOffSwitch|0|0|ONOFF"
        + "|" + scr_online_bool_to_packet(global.on_off_state)
        + "|" + string(global.on_off_toggle_count);

    return scr_online_send_peer(_packet);
}

function scr_online_apply_onoff_packet(_parts) {
    if (array_length(_parts) < 8) return false;
    if (string(_parts[1]) != room_get_name(room)) return false;

    global.on_off_state = scr_online_packet_to_bool(_parts[6]);
    global.on_off_toggle_count = real(_parts[7]);
    return true;
}

function scr_online_koopa_mark_local_control(_koopa, _actor = noone) {
    if (_koopa == noone || !instance_exists(_koopa)) return false;
    if (!scr_online_gameplay_active()) return false;

    var _actor_name = scr_online_actor_name_for_instance(_actor);
    if (_actor_name == "") _actor_name = variable_global_exists("online_local_character") ? string(global.online_local_character) : "mario";

    _koopa.online_local_control_actor = _actor_name;
    _koopa.online_local_control_until = current_time + 2500;
    _koopa.online_remote_control_until = 0;
    return true;
}

function scr_online_koopa_holder_name(_koopa) {
    if (_koopa == noone || !instance_exists(_koopa)) return "";
    if (!variable_instance_exists(_koopa, "held_by")) return "";
    return scr_online_actor_name_for_instance(_koopa.held_by);
}

function scr_online_send_koopa_state(_koopa) {
    if (!scr_online_gameplay_active()) return false;
    if (_koopa == noone || !instance_exists(_koopa)) return false;
    if (scr_online_object_remote_locked(_koopa)) return false;

    var _owner = variable_instance_exists(_koopa, "online_local_control_actor") ? string(_koopa.online_local_control_actor) : "";
    var _local_until = variable_instance_exists(_koopa, "online_local_control_until") ? _koopa.online_local_control_until : 0;
    var _holder = scr_online_koopa_holder_name(_koopa);

    if (_holder != "") _owner = _holder;
    if (_owner == "" && current_time >= _local_until) return false;

    var _sprite_name = sprite_exists(_koopa.sprite_index) ? sprite_get_name(_koopa.sprite_index) : string(_koopa.sprite_index);
    var _packet = scr_online_object_packet_header(_koopa, "KOOPA")
        + "|" + _owner
        + "|" + string(_koopa.x)
        + "|" + string(_koopa.y)
        + "|" + string(variable_instance_exists(_koopa, "xspd") ? _koopa.xspd : 0)
        + "|" + string(variable_instance_exists(_koopa, "yspd") ? _koopa.yspd : 0)
        + "|" + string(variable_instance_exists(_koopa, "facing") ? _koopa.facing : 1)
        + "|" + scr_online_bool_to_packet(variable_instance_exists(_koopa, "is_shell") && _koopa.is_shell)
        + "|" + scr_online_bool_to_packet(variable_instance_exists(_koopa, "is_shell_moving") && _koopa.is_shell_moving)
        + "|" + scr_online_bool_to_packet(variable_instance_exists(_koopa, "is_dead") && _koopa.is_dead)
        + "|" + string(variable_instance_exists(_koopa, "koopa_type") ? _koopa.koopa_type : 0)
        + "|" + string(variable_instance_exists(_koopa, "koopa_color") ? _koopa.koopa_color : 0)
        + "|" + string(variable_instance_exists(_koopa, "shell_timer") ? _koopa.shell_timer : 0)
        + "|" + _sprite_name
        + "|" + string(_koopa.image_index)
        + "|" + string(_koopa.image_speed)
        + "|" + string(_koopa.image_xscale)
        + "|" + string(_koopa.image_yscale)
        + "|" + string(_koopa.image_angle)
        + "|" + scr_online_bool_to_packet(_koopa.visible)
        + "|" + _holder;

    if (variable_instance_exists(_koopa, "online_last_state_packet") && _koopa.online_last_state_packet == _packet) {
        return true;
    }

    _koopa.online_last_state_packet = _packet;
    return scr_online_send_peer(_packet);
}

function scr_online_apply_koopa_packet(_parts) {
    if (array_length(_parts) < 26) return false;
    if (string(_parts[1]) != room_get_name(room)) return false;

    var _koopa = scr_online_find_object_by_key(string(_parts[2]), _parts[3], _parts[4]);
    if (_koopa == noone) return false;

    var _owner = string(_parts[6]);
    _koopa.online_remote_control_actor = _owner;
    _koopa.online_remote_control_until = current_time + 650;

    _koopa.x = real(_parts[7]);
    _koopa.y = real(_parts[8]);
    if (variable_instance_exists(_koopa, "xspd")) _koopa.xspd = real(_parts[9]);
    if (variable_instance_exists(_koopa, "yspd")) _koopa.yspd = real(_parts[10]);
    if (variable_instance_exists(_koopa, "facing")) _koopa.facing = real(_parts[11]);
    if (variable_instance_exists(_koopa, "is_shell")) _koopa.is_shell = scr_online_packet_to_bool(_parts[12]);
    if (variable_instance_exists(_koopa, "is_shell_moving")) _koopa.is_shell_moving = scr_online_packet_to_bool(_parts[13]);
    if (variable_instance_exists(_koopa, "is_dead")) _koopa.is_dead = scr_online_packet_to_bool(_parts[14]);
    if (variable_instance_exists(_koopa, "koopa_type")) _koopa.koopa_type = real(_parts[15]);
    if (variable_instance_exists(_koopa, "koopa_color")) _koopa.koopa_color = real(_parts[16]);
    if (variable_instance_exists(_koopa, "shell_timer")) _koopa.shell_timer = real(_parts[17]);

    var _sprite = scr_online_sprite_from_packet(_parts[18]);
    if (sprite_exists(_sprite)) _koopa.sprite_index = _sprite;
    if (variable_instance_exists(_koopa, "mask_index")) {
        _koopa.mask_index = (variable_instance_exists(_koopa, "is_shell") && _koopa.is_shell) ? koopa_green_in_shell : spr_mask_goomba;
    }
    _koopa.image_index = real(_parts[19]);
    _koopa.image_speed = real(_parts[20]);
    _koopa.image_xscale = real(_parts[21]);
    _koopa.image_yscale = real(_parts[22]);
    _koopa.image_angle = real(_parts[23]);
    _koopa.visible = scr_online_packet_to_bool(_parts[24]);

    var _holder_name = string(_parts[25]);
    var _holder = scr_online_actor_instance_by_name(_holder_name);
    if (_holder_name != "" && _holder != noone) {
        _koopa.held_by = _holder;
        if (variable_instance_exists(_holder, "held_shell")) _holder.held_shell = _koopa;
    } else if (variable_instance_exists(_koopa, "held_by")) {
        if (_koopa.held_by != noone && instance_exists(_koopa.held_by) && variable_instance_exists(_koopa.held_by, "held_shell") && _koopa.held_by.held_shell == _koopa) {
            _koopa.held_by.held_shell = noone;
        }
        _koopa.held_by = noone;
    }

    return true;
}

function scr_online_apply_remote_koopa_control(_koopa) {
    if (!scr_online_gameplay_active()) return false;
    if (_koopa == noone || !instance_exists(_koopa)) return true;
    if (!scr_online_object_remote_locked(_koopa)) return false;

    var _owner = variable_instance_exists(_koopa, "online_remote_control_actor") ? string(_koopa.online_remote_control_actor) : "";
    if (_owner == "" || _owner == string(global.online_local_character)) return false;

    if (variable_instance_exists(_koopa, "image_speed") && variable_instance_exists(_koopa, "is_dead") && _koopa.is_dead) {
        _koopa.image_speed = 0;
    }

    return true;
}

function scr_online_apply_object_packet(_parts) {
    if (array_length(_parts) < 6) return false;

    var _kind = string(_parts[5]);
    if (_kind == "BLOCK") return scr_online_apply_block_packet(_parts);
    if (_kind == "KOOPA") return scr_online_apply_koopa_packet(_parts);
    if (_kind == "ONOFF") return scr_online_apply_onoff_packet(_parts);

    return false;
}

function scr_online_sync_room_goto(_target_room) {
    scr_online_ensure();

    if (scr_online_gameplay_active()) {
        var _room_name = room_get_name(_target_room);
        scr_online_send_peer("ROOM|" + _room_name);
        show_debug_message("[ONLINE] Room sync -> " + _room_name);
    }

    room_goto(_target_room);
}

function scr_online_start_received_room_transition(_target_room) {
    global.checkpoint_active = false;
    global.coop_level_spawn_sync_room = noone;
    scr_online_prepare_gameplay();

    global.circle_transition_kind = "online_room";
    global.circle_transition_next_room = _target_room;
    global.circle_transition_close_sprite = transition_in_level_round;
    global.circle_transition_open_sprite = transition_after_level_round;
    global.circle_transition_speed = 0.55;

    if (!instance_exists(oCircleTransition)) {
        instance_create_depth(0, 0, -1000000, oCircleTransition);
    }
}

function scr_online_apply_remote_input_packet(_parts) {
    scr_online_ensure();
    if (array_length(_parts) < 34) return;

    var _actor = string(_parts[1]);
    var _state = scr_online_empty_input_state();
    _state.jump_pressed = scr_online_packet_to_bool(_parts[2]);
    _state.jump_held = scr_online_packet_to_bool(_parts[3]);
    _state.jump_released = scr_online_packet_to_bool(_parts[4]);
    _state.crouch_pressed = scr_online_packet_to_bool(_parts[5]);
    _state.crouch_held = scr_online_packet_to_bool(_parts[6]);
    _state.crouch_released = scr_online_packet_to_bool(_parts[7]);
    _state.up = scr_online_packet_to_bool(_parts[8]);
    _state.down = scr_online_packet_to_bool(_parts[9]);
    _state.left = scr_online_packet_to_bool(_parts[10]);
    _state.right = scr_online_packet_to_bool(_parts[11]);
    _state.sprint_pressed = scr_online_packet_to_bool(_parts[12]);
    _state.sprint_held = scr_online_packet_to_bool(_parts[13]);
    _state.sprint_released = scr_online_packet_to_bool(_parts[14]);
    _state.ability_dk = scr_online_packet_to_bool(_parts[15]);
    _state.ability_dk_held = scr_online_packet_to_bool(_parts[16]);
    _state.ability_dk_released = scr_online_packet_to_bool(_parts[17]);
    _state.ability_mario = scr_online_packet_to_bool(_parts[18]);
    _state.dive = scr_online_packet_to_bool(_parts[19]);
    _state.dk_launch_pressed = scr_online_packet_to_bool(_parts[20]);
    _state.dk_launch_held = scr_online_packet_to_bool(_parts[21]);
    _state.dk_launch_released = scr_online_packet_to_bool(_parts[22]);
    _state.bubble_pressed = scr_online_packet_to_bool(_parts[23]);
    _state.bubble_held = scr_online_packet_to_bool(_parts[24]);
    _state.bubble_boost_pressed = scr_online_packet_to_bool(_parts[25]);
    _state.bubble_boost_held = scr_online_packet_to_bool(_parts[26]);
    _state.select = scr_online_packet_to_bool(_parts[27]);
    _state.world_jump_pressed = scr_online_packet_to_bool(_parts[28]);
    _state.world_jump_held = scr_online_packet_to_bool(_parts[29]);
    _state.world_jump_released = scr_online_packet_to_bool(_parts[30]);
    _state.world_sprint_pressed = scr_online_packet_to_bool(_parts[31]);
    _state.world_sprint_held = scr_online_packet_to_bool(_parts[32]);
    _state.world_sprint_released = scr_online_packet_to_bool(_parts[33]);
    if (array_length(_parts) >= 37) {
        _state.dk_punch_pressed = scr_online_packet_to_bool(_parts[34]);
        _state.dk_punch_held = scr_online_packet_to_bool(_parts[35]);
        _state.dk_punch_released = scr_online_packet_to_bool(_parts[36]);
    }

    if (_actor == "dk") {
        global.online_remote_input_dk = _state;
    } else {
        global.online_remote_input_mario = _state;
    }
}

function scr_online_send_input_state(_actor, _state) {
    scr_online_ensure();
    if (!scr_online_gameplay_active()) return false;

    var _packet = "INPUT|" + string(_actor)
        + "|" + scr_online_bool_to_packet(_state.jump_pressed)
        + "|" + scr_online_bool_to_packet(_state.jump_held)
        + "|" + scr_online_bool_to_packet(_state.jump_released)
        + "|" + scr_online_bool_to_packet(_state.crouch_pressed)
        + "|" + scr_online_bool_to_packet(_state.crouch_held)
        + "|" + scr_online_bool_to_packet(_state.crouch_released)
        + "|" + scr_online_bool_to_packet(_state.up)
        + "|" + scr_online_bool_to_packet(_state.down)
        + "|" + scr_online_bool_to_packet(_state.left)
        + "|" + scr_online_bool_to_packet(_state.right)
        + "|" + scr_online_bool_to_packet(_state.sprint_pressed)
        + "|" + scr_online_bool_to_packet(_state.sprint_held)
        + "|" + scr_online_bool_to_packet(_state.sprint_released)
        + "|" + scr_online_bool_to_packet(_state.ability_dk)
        + "|" + scr_online_bool_to_packet(_state.ability_dk_held)
        + "|" + scr_online_bool_to_packet(_state.ability_dk_released)
        + "|" + scr_online_bool_to_packet(_state.ability_mario)
        + "|" + scr_online_bool_to_packet(_state.dive)
        + "|" + scr_online_bool_to_packet(_state.dk_launch_pressed)
        + "|" + scr_online_bool_to_packet(_state.dk_launch_held)
        + "|" + scr_online_bool_to_packet(_state.dk_launch_released)
        + "|" + scr_online_bool_to_packet(variable_struct_exists(_state, "bubble_pressed") && _state.bubble_pressed)
        + "|" + scr_online_bool_to_packet(variable_struct_exists(_state, "bubble_held") && _state.bubble_held)
        + "|" + scr_online_bool_to_packet(variable_struct_exists(_state, "bubble_boost_pressed") && _state.bubble_boost_pressed)
        + "|" + scr_online_bool_to_packet(variable_struct_exists(_state, "bubble_boost_held") && _state.bubble_boost_held)
        + "|" + scr_online_bool_to_packet(_state.select)
        + "|" + scr_online_bool_to_packet(_state.world_jump_pressed)
        + "|" + scr_online_bool_to_packet(_state.world_jump_held)
        + "|" + scr_online_bool_to_packet(_state.world_jump_released)
        + "|" + scr_online_bool_to_packet(_state.world_sprint_pressed)
        + "|" + scr_online_bool_to_packet(_state.world_sprint_held)
        + "|" + scr_online_bool_to_packet(_state.world_sprint_released)
        + "|" + scr_online_bool_to_packet(variable_struct_exists(_state, "dk_punch_pressed") && _state.dk_punch_pressed)
        + "|" + scr_online_bool_to_packet(variable_struct_exists(_state, "dk_punch_held") && _state.dk_punch_held)
        + "|" + scr_online_bool_to_packet(variable_struct_exists(_state, "dk_punch_released") && _state.dk_punch_released);

    var _now = current_time;
    if (_actor == "dk") {
        if (global.online_last_input_packet_dk == _packet && _now - global.online_last_input_time_dk < 80) return true;
        global.online_last_input_packet_dk = _packet;
        global.online_last_input_time_dk = _now;
    } else {
        if (global.online_last_input_packet_mario == _packet && _now - global.online_last_input_time_mario < 80) return true;
        global.online_last_input_packet_mario = _packet;
        global.online_last_input_time_mario = _now;
    }

    return scr_online_send_peer(_packet);
}

function scr_online_set_local_character(_actor, _send = true) {
    scr_online_ensure();
    _actor = (_actor == "dk") ? "dk" : "mario";

    global.online_local_character = _actor;
    if (global.online_peer_character == _actor) {
        global.online_peer_character = scr_online_other_character(_actor);
    }

    global.online_local_ready = false;

    if (_send && global.online_connected) {
        scr_online_send_peer("CHAR|" + _actor);
        scr_online_send_ready();
    }
}

function scr_online_prepare_gameplay() {
    scr_online_ensure();
    scr_multiplayer_ensure();

    if (global.online_local_character != "dk") {
        global.online_local_character = "mario";
    }

    global.online_peer_character = scr_online_other_character(global.online_local_character);
    global.online_gameplay_enabled = true;
    global.online_waiting_for_host_save = false;
    global.online_host_choosing_save = false;
    global.online_enabled = true;
    global.coop_enabled = true;
    global.noDK = false;
    global.coop_p1_device = -1;
    global.coop_p2_device = -999;

    if (global.online_local_character == "dk") {
        global.coop_dk_input_slot = 1;
        global.coop_mario_input_slot = 2;
    } else {
        global.coop_mario_input_slot = 1;
        global.coop_dk_input_slot = 2;
    }

    global.coop_life_p1 = variable_global_exists("life") ? global.life : 5;
    global.coop_life_p2 = variable_global_exists("life") ? global.life : 5;
    global.online_remote_input_mario = scr_online_empty_input_state();
    global.online_remote_input_dk = scr_online_empty_input_state();
    global.online_remote_state_mario = scr_online_empty_actor_state();
    global.online_remote_state_dk = scr_online_empty_actor_state();
    global.online_last_state_packet_mario = "";
    global.online_last_state_packet_dk = "";
    global.online_last_state_time_mario = 0;
    global.online_last_state_time_dk = 0;
}

function scr_online_socket_valid(_socket) {
    return !is_undefined(_socket) && _socket != noone && _socket >= 0;
}

function scr_online_ensure() {
    if (!variable_global_exists("online_enabled")) global.online_enabled = false;
    if (!variable_global_exists("online_role")) global.online_role = "none";
    if (!variable_global_exists("online_port")) global.online_port = 1027;
    if (!variable_global_exists("online_join_ip")) global.online_join_ip = "10.0.0.25";
    if (!variable_global_exists("online_server_socket")) global.online_server_socket = noone;
    if (!variable_global_exists("online_socket")) global.online_socket = noone;
    if (!variable_global_exists("online_peer_socket")) global.online_peer_socket = noone;
    if (!variable_global_exists("online_connected")) global.online_connected = false;
    if (!variable_global_exists("online_local_ready")) global.online_local_ready = false;
    if (!variable_global_exists("online_peer_ready")) global.online_peer_ready = false;
    if (!variable_global_exists("online_start_requested")) global.online_start_requested = false;
    if (!variable_global_exists("online_status")) global.online_status = scr_tr("HORS LIGNE", "OFFLINE");
    if (!variable_global_exists("online_local_character")) global.online_local_character = "mario";
    if (!variable_global_exists("online_peer_character")) global.online_peer_character = "dk";
    if (!variable_global_exists("online_gameplay_enabled")) global.online_gameplay_enabled = false;
    if (!variable_global_exists("online_waiting_for_host_save")) global.online_waiting_for_host_save = false;
    if (!variable_global_exists("online_host_choosing_save")) global.online_host_choosing_save = false;
    if (!variable_global_exists("online_pending_save_slot")) global.online_pending_save_slot = 0;
    if (!variable_global_exists("online_remote_input_mario")) global.online_remote_input_mario = scr_online_empty_input_state();
    if (!variable_global_exists("online_remote_input_dk")) global.online_remote_input_dk = scr_online_empty_input_state();
    if (!variable_global_exists("online_remote_state_mario")) global.online_remote_state_mario = scr_online_empty_actor_state();
    if (!variable_global_exists("online_remote_state_dk")) global.online_remote_state_dk = scr_online_empty_actor_state();
    if (!variable_global_exists("online_last_input_packet_mario")) global.online_last_input_packet_mario = "";
    if (!variable_global_exists("online_last_input_packet_dk")) global.online_last_input_packet_dk = "";
    if (!variable_global_exists("online_last_input_time_mario")) global.online_last_input_time_mario = 0;
    if (!variable_global_exists("online_last_input_time_dk")) global.online_last_input_time_dk = 0;
    if (!variable_global_exists("online_last_state_packet_mario")) global.online_last_state_packet_mario = "";
    if (!variable_global_exists("online_last_state_packet_dk")) global.online_last_state_packet_dk = "";
    if (!variable_global_exists("online_last_state_time_mario")) global.online_last_state_time_mario = 0;
    if (!variable_global_exists("online_last_state_time_dk")) global.online_last_state_time_dk = 0;
    if (!variable_global_exists("online_state_send_interval_ms")) global.online_state_send_interval_ms = 16;
    if (!variable_global_exists("online_connect_started_at")) global.online_connect_started_at = 0;
    if (!variable_global_exists("online_connect_timeout_ms")) global.online_connect_timeout_ms = 9000;
    if (!variable_global_exists("online_last_error")) global.online_last_error = "";
}

function scr_online_clamp_port(_port) {
    var _value = round(real(_port));
    if (_value < 1 || _value > 65535) _value = 45444;
    return _value;
}

function scr_online_parse_endpoint(_endpoint) {
    scr_online_ensure();

    var _text = string(_endpoint);
    var _ip = _text;
    var _port = scr_online_clamp_port(global.online_port);
    var _colon = string_pos(":", _text);

    if (_colon > 0) {
        _ip = string_copy(_text, 1, _colon - 1);

        var _port_text = string_copy(_text, _colon + 1, string_length(_text) - _colon);
        if (string_length(_port_text) > 0) {
            _port = scr_online_clamp_port(_port_text);
        }
    }

    if (string_length(_ip) <= 0) _ip = "127.0.0.1";
    return [_ip, _port];
}

function scr_online_endpoint_text() {
    scr_online_ensure();
    return string(global.online_join_ip) + ":" + string(scr_online_clamp_port(global.online_port));
}

function scr_online_set_status(_fr, _en) {
    global.online_status = scr_tr(_fr, _en);
}

function scr_online_shutdown() {
    scr_online_ensure();

    if (scr_online_socket_valid(global.online_peer_socket)) {
        network_destroy(global.online_peer_socket);
    }

    if (scr_online_socket_valid(global.online_socket)
        && global.online_socket != global.online_peer_socket
        && global.online_socket != global.online_server_socket) {
        network_destroy(global.online_socket);
    }

    if (scr_online_socket_valid(global.online_server_socket)
        && global.online_server_socket != global.online_peer_socket) {
        network_destroy(global.online_server_socket);
    }

    global.online_enabled = false;
    global.online_role = "none";
    global.online_server_socket = noone;
    global.online_socket = noone;
    global.online_peer_socket = noone;
    global.online_connected = false;
    global.online_local_ready = false;
    global.online_peer_ready = false;
    global.online_start_requested = false;
    global.online_local_character = "mario";
    global.online_peer_character = "dk";
    global.online_gameplay_enabled = false;
    global.online_waiting_for_host_save = false;
    global.online_host_choosing_save = false;
    global.online_pending_save_slot = 0;
    global.online_connect_started_at = 0;
    global.online_last_error = "";
    global.online_remote_input_mario = scr_online_empty_input_state();
    global.online_remote_input_dk = scr_online_empty_input_state();
    global.online_remote_state_mario = scr_online_empty_actor_state();
    global.online_remote_state_dk = scr_online_empty_actor_state();
    global.online_last_state_packet_mario = "";
    global.online_last_state_packet_dk = "";
    global.online_last_state_time_mario = 0;
    global.online_last_state_time_dk = 0;
    scr_online_set_status("HORS LIGNE", "OFFLINE");
}

function scr_online_send_socket(_socket, _message) {
    if (!scr_online_socket_valid(_socket)) return false;

    var _buffer = buffer_create(256, buffer_grow, 1);
    buffer_write(_buffer, buffer_string, string(_message));
    var _size = buffer_tell(_buffer);
    var _sent = network_send_packet(_socket, _buffer, _size);
    buffer_delete(_buffer);

    return _sent >= 0;
}

function scr_online_send_peer(_message) {
    scr_online_ensure();

    if (global.online_role == "host") {
        return scr_online_send_socket(global.online_peer_socket, _message);
    }

    if (global.online_role == "client") {
        return scr_online_send_socket(global.online_socket, _message);
    }

    return false;
}

function scr_online_send_ready() {
    scr_online_send_peer("READY|" + string(global.online_local_ready ? 1 : 0));
}

function scr_online_begin_host(_port = 45444) {
    scr_online_shutdown();
    scr_online_ensure();

    _port = scr_online_clamp_port(_port);
    global.online_port = _port;
    var _server = network_create_server(network_socket_tcp, _port, 2);

    if (!scr_online_socket_valid(_server)) {
        global.online_last_error = "Impossible d'ouvrir le port TCP " + string(_port);
        scr_online_set_status("HOST IMPOSSIBLE - PORT " + string(_port), "HOST FAILED - PORT " + string(_port));
        show_debug_message("[ONLINE] Host failed on TCP port " + string(_port));
        return false;
    }

    global.online_role = "host";
    global.online_server_socket = _server;
    global.online_socket = _server;
    global.online_enabled = true;
    global.online_connected = false;
    global.online_local_ready = false;
    global.online_peer_ready = false;
    global.online_start_requested = false;
    global.online_local_character = "mario";
    global.online_peer_character = "dk";
    global.online_gameplay_enabled = false;
    global.online_waiting_for_host_save = false;
    global.online_host_choosing_save = false;
    global.online_pending_save_slot = 0;
    global.online_connect_started_at = 0;
    global.online_last_error = "";
    scr_online_set_status("LOBBY CREE - TCP " + string(_port), "LOBBY OPEN - TCP " + string(_port));
    show_debug_message("[ONLINE] Host lobby open on TCP port " + string(_port));
    return true;
}

function scr_online_begin_client(_ip, _port = 45444) {
    scr_online_shutdown();
    scr_online_ensure();

    var _endpoint = scr_online_parse_endpoint(_ip);
    _ip = string(_endpoint[0]);
    _port = scr_online_clamp_port(_endpoint[1]);
    if (string_length(_ip) <= 0) _ip = "127.0.0.1";

    global.online_join_ip = _ip;
    global.online_port = _port;

    var _socket = network_create_socket(network_socket_tcp);
    if (!scr_online_socket_valid(_socket)) {
        global.online_last_error = "Socket TCP impossible";
        scr_online_set_status("SOCKET IMPOSSIBLE", "SOCKET FAILED");
        show_debug_message("[ONLINE] Client socket failed");
        return false;
    }

    var _connect = network_connect_async(_socket, _ip, _port);
    if (_connect < 0) {
        network_destroy(_socket);
        global.online_last_error = "Connexion impossible vers " + _ip + ":" + string(_port);
        scr_online_set_status("CONNEXION IMPOSSIBLE", "CONNECT FAILED");
        show_debug_message("[ONLINE] Client async connect failed to " + _ip + ":" + string(_port));
        return false;
    }

    global.online_role = "client";
    global.online_socket = _socket;
    global.online_peer_socket = _socket;
    global.online_enabled = true;
    global.online_connected = false;
    global.online_local_ready = false;
    global.online_peer_ready = false;
    global.online_start_requested = false;
    global.online_local_character = "dk";
    global.online_peer_character = "mario";
    global.online_gameplay_enabled = false;
    global.online_waiting_for_host_save = false;
    global.online_host_choosing_save = false;
    global.online_pending_save_slot = 0;
    global.online_connect_started_at = current_time;
    global.online_last_error = "";
    scr_online_set_status("CONNEXION A " + _ip + ":" + string(_port), "CONNECTING TO " + _ip + ":" + string(_port));
    show_debug_message("[ONLINE] Connecting to " + _ip + ":" + string(_port));
    return true;
}

function scr_online_handle_message(_message, _socket) {
    scr_online_ensure();
    _message = string(_message);

    if (string_copy(_message, 1, 5) == "JOIN|") {
        global.online_peer_socket = _socket;
        global.online_connected = true;
        global.online_peer_ready = false;
        scr_online_set_status("JOUEUR CONNECTE", "PLAYER CONNECTED");
        scr_online_send_socket(_socket, "WELCOME|1");
        scr_online_send_socket(_socket, "CHAR|" + string(global.online_local_character));
        scr_online_send_ready();
        return;
    }

    if (string_copy(_message, 1, 8) == "WELCOME|") {
        global.online_connected = true;
        scr_online_set_status("CONNECTE AU LOBBY", "CONNECTED TO LOBBY");
        scr_online_send_peer("CHAR|" + string(global.online_local_character));
        scr_online_send_ready();
        return;
    }

    if (string_copy(_message, 1, 5) == "CHAR|") {
        var _peer_actor = string_copy(_message, 6, string_length(_message) - 5);
        _peer_actor = (_peer_actor == "dk") ? "dk" : "mario";
        global.online_peer_character = _peer_actor;

        if (global.online_local_character == _peer_actor) {
            global.online_local_character = scr_online_other_character(_peer_actor);
            global.online_local_ready = false;
            scr_online_send_peer("CHAR|" + string(global.online_local_character));
            scr_online_send_ready();
        }

        return;
    }

    if (string_copy(_message, 1, 6) == "READY|") {
        var _ready_value = real(string_copy(_message, 7, string_length(_message) - 6));
        global.online_peer_ready = _ready_value >= 1;

        if (global.online_peer_ready) {
            scr_online_set_status("AUTRE JOUEUR PRET", "OTHER PLAYER READY");
        } else {
            scr_online_set_status("AUTRE JOUEUR PAS PRET", "OTHER PLAYER NOT READY");
        }
        return;
    }

    if (_message == "START") {
        global.online_waiting_for_host_save = true;
        scr_online_set_status("EN ATTENTE DE LA SAVE DU HOST", "WAITING FOR HOST SAVE");
        return;
    }

    if (_message == "HOST_SAVE") {
        global.online_waiting_for_host_save = true;
        scr_online_set_status("EN ATTENTE DE LA SAVE DU HOST", "WAITING FOR HOST SAVE");
        return;
    }

    if (string_copy(_message, 1, 5) == "SAVE|") {
        var _slot_value = real(string_copy(_message, 6, string_length(_message) - 5));
        global.online_pending_save_slot = clamp(round(_slot_value), 1, 3);
        global.online_waiting_for_host_save = false;
        scr_online_set_status("SAVE RECUE - LANCEMENT", "SAVE RECEIVED - STARTING");
        return;
    }

    if (string_copy(_message, 1, 6) == "INPUT|") {
        var _parts = string_split(_message, "|");
        scr_online_apply_remote_input_packet(_parts);
        return;
    }

    if (string_copy(_message, 1, 6) == "STATE|") {
        var _state_parts = string_split(_message, "|");
        scr_online_apply_remote_actor_packet(_state_parts);
        return;
    }

    if (string_copy(_message, 1, 4) == "OBJ|") {
        var _obj_parts = string_split(_message, "|");
        scr_online_apply_object_packet(_obj_parts);
        return;
    }

    if (string_copy(_message, 1, 5) == "ROOM|") {
        var _room_name = string_copy(_message, 6, string_length(_message) - 5);
        var _room_asset = asset_get_index(_room_name);

        if (_room_asset != -1 && room != _room_asset) {
            show_debug_message("[ONLINE] Room sync received -> " + _room_name);
            scr_online_start_received_room_transition(_room_asset);
        }

        return;
    }
}

function scr_online_network_async() {
    scr_online_ensure();
    if (!global.online_enabled) return;

    var _type = ds_map_find_value(async_load, "type");
    var _id = ds_map_find_value(async_load, "id");

    if (_type == network_type_connect) {
        if (global.online_role == "host") {
            var _socket = ds_map_exists(async_load, "socket") ? ds_map_find_value(async_load, "socket") : _id;
            global.online_peer_socket = _socket;
            global.online_connected = true;
            global.online_peer_ready = false;
            global.online_connect_started_at = 0;
            scr_online_set_status("JOUEUR CONNECTE", "PLAYER CONNECTED");
            show_debug_message("[ONLINE] Peer connected to host");
            scr_online_send_socket(_socket, "WELCOME|1");
            scr_online_send_socket(_socket, "CHAR|" + string(global.online_local_character));
            scr_online_send_ready();
        }
        return;
    }

    if (_type == network_type_non_blocking_connect) {
        var _succeeded = ds_map_exists(async_load, "succeeded") ? ds_map_find_value(async_load, "succeeded") : 0;

        if (_succeeded) {
            global.online_connected = true;
            global.online_peer_socket = global.online_socket;
            global.online_connect_started_at = 0;
            scr_online_set_status("CONNECTE AU LOBBY", "CONNECTED TO LOBBY");
            show_debug_message("[ONLINE] Client connected to lobby");
            scr_online_send_peer("JOIN|PLAYER");
            scr_online_send_peer("CHAR|" + string(global.online_local_character));
            scr_online_send_ready();
        } else {
            global.online_connect_started_at = 0;
            global.online_last_error = "Connexion ratee vers " + scr_online_endpoint_text();
            scr_online_set_status("CONNEXION RATEE", "CONNECTION FAILED");
            show_debug_message("[ONLINE] Client connection failed to " + scr_online_endpoint_text());
            global.online_connected = false;
        }
        return;
    }

    if (_type == network_type_data) {
        if (!ds_map_exists(async_load, "buffer")) return;

        var _buffer = ds_map_find_value(async_load, "buffer");
        buffer_seek(_buffer, buffer_seek_start, 0);
        var _message = buffer_read(_buffer, buffer_string);
        scr_online_handle_message(_message, _id);
        return;
    }

    if (_type == network_type_disconnect) {
        global.online_connected = false;
        global.online_peer_ready = false;
        global.online_peer_socket = noone;
        global.online_connect_started_at = 0;
        scr_online_set_status("JOUEUR DECONNECTE", "PLAYER DISCONNECTED");
        show_debug_message("[ONLINE] Peer disconnected");
    }
}

function scr_worldmap_music_ensure() {
    var _theme = asset_get_index("world1theme");
    if (_theme == -1) return;

    if (!audio_is_playing(_theme)) {
        var _music = audio_play_sound(_theme, 2, true);
        scr_audio_gain_if_valid(_music, 1, 0);
    }
}

function scr_controls_menu_labels() {
    scr_game_options_ensure();

    var _base;
    if (global.option_language == 0) {
        _base = [
            "saut",               // 0
            "accroupi",           // 1
            "haut",               // 2
            "bas",                // 3
            "gauche",             // 4
            "droite",             // 5
            "sprint",             // 6
            "pouvoir DK",         // 7
            "grab",               // 8
            "dive / charge",      // 9
            "DK trow",            // 10
            "selection",          // 11
            "saut map",           // 12
            "sprint map",         // 13
            "retour",             // 14
            "carte",              // 15
            "coup de poing DK"    // 16
        ];
    } else {
        _base = [
            "jump",               // 0
            "crouch",             // 1
            "up",                 // 2
            "down",               // 3
            "left",               // 4
            "right",              // 5
            "sprint",             // 6
            "partner ability",    // 7
            "grab",               // 8
            "dive / charge",      // 9
            "DK throw",           // 10
            "select",             // 11
            "jump world map",     // 12
            "sprint world map",   // 13
            "return",             // 14
            "map",                // 15
            "DK punch"            // 16
        ];
    }

    var _indices = scr_controls_menu_bind_indices();
    var _labels = [];
    for (var _i = 0; _i < array_length(_indices); _i++) {
        array_push(_labels, _base[_indices[_i]]);
    }

    return _labels;
}

function scr_controls_menu_bind_indices() {
    scr_multiplayer_ensure();

    if (variable_global_exists("controls_menu_context")) {
        if (global.controls_menu_context == 0) {
            return [2, 3, 4, 5, 12, 13, 15, 11, 14];
        } else         if (global.controls_menu_context == 1) {
            if (!scr_multiplayer_active()) {
                return [2, 3, 4, 5, 0, 6, 7, 9, 10, 16, 11, 14];
            }
            if (global.controls_menu_player == 2) {
                return [2, 3, 4, 5, 0, 6, 7, 9, 10, 16];
            }
            return [2, 3, 4, 5, 0, 6, 7, 9, 16];
        }
    }

    if (room == worldmap1) {
        return [2, 3, 4, 5, 12, 13, 15, 11, 14];
    }

    if (!scr_multiplayer_active()) {
        return [2, 3, 4, 5, 0, 6, 7, 9, 10, 16, 11, 14];
    }

    if (global.controls_menu_player == 2) {
        return [2, 3, 4, 5, 0, 6, 7, 9, 10, 16];
    }

    return [2, 3, 4, 5, 0, 6, 7, 9, 16];
}

function scr_controls_menu_bind_index(_index) {
    var _indices = scr_controls_menu_bind_indices();
    if (_index >= 0 && _index < array_length(_indices)) return _indices[_index];
    return -1;
}

function scr_controls_menu_ensure_controller() {
    var _controls_obj = asset_get_index("oControls");
    if (_controls_obj != -1 && !instance_exists(_controls_obj)) {
        instance_create_depth(0, 0, -1000000, _controls_obj);
    }

    if (!instance_exists(oControls)) return noone;
    return instance_find(oControls, 0);
}

function scr_controls_menu_key_name(_key) {
    if (_key == -1) return "None";

    if (_key >= 2000 && _key < 2004) {
        var _axis_id = _key - 2000;
        switch (_axis_id) {
            case 0: return "L-Stick Left";
            case 1: return "L-Stick Right";
            case 2: return "L-Stick Up";
            case 3: return "L-Stick Down";
        }
    }

    if (_key >= 1000) {
        var _button = _key - 1000;

        switch (_button) {
            case 0: return "A";
            case 1: return "B";
            case 2: return "X";
            case 3: return "Y";
            case 4: return "LB";
            case 5: return "RB";
            case 6: return "LT";
            case 7: return "RT";
            case 8: return "Select";
            case 9: return "Start";
            case 10: return "L3";
            case 11: return "R3";
            case 12: return "DPad Up";
            case 13: return "DPad Down";
            case 14: return "DPad Left";
            case 15: return "DPad Right";
            default: return "Pad " + string(_button);
        }
    }

    switch (_key) {
        case vk_up: return "Up";
        case vk_down: return "Down";
        case vk_left: return "Left";
        case vk_right: return "Right";
        case vk_space: return "Space";
        case vk_shift: return "Shift";
        case vk_control: return "Ctrl";
        case vk_alt: return "Alt";
        case vk_enter: return "Enter";
        case vk_escape: return "Escape";
        case vk_tab: return "Tab";
        case vk_backspace: return "Backspace";
        case vk_delete: return "Delete";
    }

    if (_key >= ord("A") && _key <= ord("Z")) return chr(_key);
    if (_key >= ord("0") && _key <= ord("9")) return chr(_key);

    return "[" + string(_key) + "]";
}

function scr_controls_menu_default_gamepad_for(_bind_index) {
    switch (_bind_index) {
        case 0: return 0;
        case 2: return 12;
        case 3: return 13;
        case 4: return 14;
        case 5: return 15;
        case 6: return 2;
        case 7: return 2;
        case 8: return 7;
        case 9: return 5;
        case 10: return 6;
        case 11: return 0;
        case 12: return 0;
        case 13: return 2;
        case 15: return 3;
        case 16: return 2;
    }
    return -1;
}

function scr_controls_menu_effective_key_name(_key, _bind_index) {
    if (scr_gamepad_any_connected() && _key >= 0 && _key < 1000) {
        var _gp = scr_controls_menu_default_gamepad_for(_bind_index);
        if (_gp >= 0) return scr_controls_menu_key_name(1000 + _gp);
    }
    return scr_controls_menu_key_name(_key);
}

function scr_controls_menu_key_value(_index) {
    var _bind_index = scr_controls_menu_bind_index(_index);
    return scr_control_bind_value(global.controls_menu_player, _bind_index);
}

function scr_controls_menu_begin() {
    var _controls = scr_controls_menu_ensure_controller();

    controls_menu_axis = "x";
    controls_menu_offset_x = -display_get_gui_width() * 1.18;
    controls_menu_offset_y = 0;
    controls_menu_exit_progress = 0;
    controls_menu_nav_cooldown = 10;
    controls_menu_entry_timer = 0;
    controls_menu_cursor_x = -1;
    controls_menu_cursor_y = -1;
    controls_menu_panel_scale = 1;

    if (_controls != noone) {
        _controls.controls_index = 0;
        _controls.rebinding_index = -1;
        _controls.block_all_input = false;
    }
}


function scr_controls_menu_begin_horizontal() {
    var _controls = scr_controls_menu_ensure_controller();

    controls_menu_axis = "x";
    controls_menu_offset_x = -display_get_gui_width() * 1.18;
    controls_menu_offset_y = 0;
    controls_menu_exit_progress = 0;
    controls_menu_nav_cooldown = 10;

    if (_controls != noone) {
        _controls.controls_index = 0;
        _controls.rebinding_index = -1;
        _controls.block_all_input = false;
    }
}

function scr_controls_menu_step(_close_pressed) {
    var _controls = scr_controls_menu_ensure_controller();
    if (_controls == noone) return _close_pressed;
    var _coop_controls = scr_multiplayer_active();
    if (!_coop_controls) global.controls_menu_player = 1;

    if (!variable_instance_exists(id, "controls_menu_offset_y")) controls_menu_offset_y = display_get_gui_height();
    if (!variable_instance_exists(id, "controls_menu_offset_x")) controls_menu_offset_x = 0;
    if (!variable_instance_exists(id, "controls_menu_nav_cooldown")) controls_menu_nav_cooldown = 0;
    if (!variable_instance_exists(id, "controls_menu_entry_timer")) controls_menu_entry_timer = 0;

    var _horizontal = variable_instance_exists(id, "controls_menu_axis") && controls_menu_axis == "x";
    if (_horizontal) {
        controls_menu_offset_x = lerp(controls_menu_offset_x, 0, 0.32);
    } else {
        controls_menu_offset_y = lerp(controls_menu_offset_y, 0, 0.32);
    }

    if (_controls.block_all_input) {
        return false;
    }

    if (_close_pressed && _controls.rebinding_index == -1) {
        return true;
    }

    if (controls_menu_nav_cooldown > 0) controls_menu_nav_cooldown--;

    var _dpad_up = scr_gamepad_button_check_pressed(gp_padu);
    var _dpad_down = scr_gamepad_button_check_pressed(gp_padd);
    var _dpad_left = scr_gamepad_button_check_pressed(gp_padl);
    var _dpad_right = scr_gamepad_button_check_pressed(gp_padr);

    var _stick_h = 0;
    var _stick_v = 0;
    var _active_device = scr_gamepad_active_device();
    if (scr_gamepad_slot_readable(_active_device)) {
        _stick_h = gamepad_axis_value(_active_device, gp_axislh);
        _stick_v = gamepad_axis_value(_active_device, gp_axislv);
    }
    if (abs(_stick_v) < 0.5 && abs(_stick_h) < 0.5) {
        var _count = scr_gamepad_device_count_safe();
        for (var _di = 0; _di < _count; _di++) {
            if (_di == _active_device || !scr_gamepad_slot_readable(_di)) continue;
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
    var _touch = scr_gui_touch_pressed();
    var _player_toggle = _coop_controls
        && (keyboard_check_pressed(ord("1"))
        || keyboard_check_pressed(ord("2"))
        || scr_gamepad_button_check_pressed(4)
        || scr_gamepad_button_check_pressed(5));

    var _controls_count = array_length(scr_controls_menu_labels());
    var _col_count = 3;
    var _items_per_col = ceil(_controls_count / _col_count);
    if (_controls_count > 4) _items_per_col = max(_items_per_col, 4);
    var _reset_index = _controls_count;

    if (controls_menu_nav_cooldown <= 0) {
        var _moved = false;

        if (!is_undefined(_touch)) {
            var _hit_index = -1;
            var _gw = display_get_gui_width();
            var _gh = display_get_gui_height();
            var _layouts = ["level", "center"];

            for (var _layout_i = 0; _layout_i < array_length(_layouts); _layout_i++) {
                var _layout = _layouts[_layout_i];
                var _is_compact = (_layout == "level");
                var _panel_w = _is_compact ? 760 : 1080;
                var _panel_h = 650;
                var _panel_x = _is_compact ? 24 : (_gw * 0.5 - _panel_w * 0.5);
                _panel_x += controls_menu_offset_x;
                var _panel_y = _gh * 0.5 - _panel_h * 0.5 + (_is_compact ? 0 : controls_menu_offset_y * 0.48);
                var _start_y = _panel_y + 148;
                var _col_w = _panel_w / _col_count;
                var _label_w = _is_compact ? 140 : 160;
                var _row_w = _col_w - 10;
                var _spacing_y = 70;

                if (_coop_controls) {
                    var _player_chip_y = _panel_y + 92;
                    var _player_chip_w = 178;
                    var _player_1_x = _panel_x + _panel_w * 0.5 - _player_chip_w - 12;
                    var _player_2_x = _panel_x + _panel_w * 0.5 + 12;

                    if (scr_gui_point_in_rect(_touch, _player_1_x, _player_chip_y - 25, _player_chip_w, 50)) {
                        global.controls_menu_player = 1;
                        _hit_index = _controls.controls_index;
                    } else if (scr_gui_point_in_rect(_touch, _player_2_x, _player_chip_y - 25, _player_chip_w, 50)) {
                        global.controls_menu_player = 2;
                        _hit_index = _controls.controls_index;
                    }
                }

                if (_hit_index == -1) {
                    for (var _hit_i = 0; _hit_i < _controls_count; _hit_i++) {
                        var _touch_col = floor(_hit_i / _items_per_col);
                        var _touch_row = _hit_i mod _items_per_col;
                        var _col_x = _panel_x + 20 + _col_w * _touch_col;
                        var _row_y = _start_y + _spacing_y * _touch_row;

                        if (scr_gui_point_in_rect(_touch, _col_x - 12, _row_y - 28, _row_w, 56)) {
                            _hit_index = _hit_i;
                            break;
                        }
                    }
                }

                if (_hit_index == -1) {
                    var _reset_y = _start_y + _spacing_y * _items_per_col;
                    var _col3_x = _panel_x + 20 + _col_w * 2;
                    if (scr_gui_point_in_rect(_touch, _col3_x - 12, _reset_y - 28, _row_w, 56)) {
                        _hit_index = _reset_index;
                    }
                }

                if (_hit_index != -1) break;
            }

            if (_hit_index != -1) {
                _controls.controls_index = _hit_index;
                _select = true;
            }
        }

        if (_player_toggle || (_coop_controls && _controls.controls_index == 0 && (_left || _right))) {
            global.controls_menu_player = (global.controls_menu_player == 1) ? 2 : 1;
            _controls.controls_index = min(_controls.controls_index, array_length(scr_controls_menu_labels()));
            var _player_snd = asset_get_index("menu_switch_sound");
            if (_player_snd != -1) audio_play_sound(_player_snd, 4, false);
            controls_menu_nav_cooldown = 10;
            return false;
        }

        if (!_coop_controls && variable_global_exists("controls_menu_context") && _controls.controls_index == 0 && (_left || _right)) {
            global.controls_menu_context = (_left) ? max(0, global.controls_menu_context - 1) : min(1, global.controls_menu_context + 1);
            _controls.controls_index = min(_controls.controls_index, array_length(scr_controls_menu_labels()));
            var _ctx_snd = asset_get_index("menu_switch_sound");
            if (_ctx_snd != -1) audio_play_sound(_ctx_snd, 4, false);
            controls_menu_nav_cooldown = 10;
            return false;
        }

        if (_controls.controls_index == _reset_index) {
            if (_up) {
                _controls.controls_index = _controls_count - 1;
                _moved = true;
            }
        } else {
            var _col = floor(_controls.controls_index / _items_per_col);
            var _row = _controls.controls_index mod _items_per_col;
            var _col_items = (_col < _col_count - 1) ? _items_per_col : (_controls_count - _col * _items_per_col);
            var _max_row = _col_items - 1;

            if (_up) {
                _row = max(_row - 1, 0);
                _moved = true;
            }

            if (_down) {
                if (_row >= _max_row) {
                    _controls.controls_index = _reset_index;
                    _moved = true;
                } else {
                    _row++;
                    _moved = true;
                }
            }

            if (_left && _col > 0) {
                _col--;
                var _new_col_items = (_col < _col_count - 1) ? _items_per_col : (_controls_count - _col * _items_per_col);
                _row = min(_row, _new_col_items - 1);
                _moved = true;
            }

            if (_right && _col < _col_count - 1) {
                _col++;
                var _new_col_items2 = (_col < _col_count - 1) ? _items_per_col : (_controls_count - _col * _items_per_col);
                _row = min(_row, _new_col_items2 - 1);
                _moved = true;
            }

            if (_controls.controls_index != _reset_index) {
                _controls.controls_index = _row + _col * _items_per_col;
            }
        }

        if (_moved) {
            var _move_snd = asset_get_index("menu_switch_sound");
            if (_move_snd != -1) audio_play_sound(_move_snd, 4, false);
            controls_menu_nav_cooldown = 10;
        }

        if (_select) {
            if (_controls.controls_index == _reset_index) {
                _controls.reset_default_binds();
            } else {
                _controls.start_rebind(scr_controls_menu_bind_index(_controls.controls_index));
            }

            controls_menu_nav_cooldown = 10;
        }
    }

    controls_menu_entry_timer = min(controls_menu_entry_timer + 1, 300);

    return false;
}

function scr_controls_menu_exit_step(_speed = 0.18) {
    if (!variable_instance_exists(id, "controls_menu_offset_y")) controls_menu_offset_y = 0;
    if (!variable_instance_exists(id, "controls_menu_offset_x")) controls_menu_offset_x = 0;
    if (!variable_instance_exists(id, "controls_menu_exit_progress")) controls_menu_exit_progress = 0;
    if (!variable_instance_exists(id, "controls_menu_entry_timer")) controls_menu_entry_timer = 0;
    if (!variable_instance_exists(id, "controls_menu_cursor_x")) controls_menu_cursor_x = -1;
    if (!variable_instance_exists(id, "controls_menu_cursor_y")) controls_menu_cursor_y = -1;
    controls_menu_entry_timer = 0;
    controls_menu_cursor_x = -1;
    controls_menu_cursor_y = -1;

    var _duration = max(1, room_speed * 0.22);
    controls_menu_exit_progress = min(1, controls_menu_exit_progress + 1 / _duration);

    var _p = controls_menu_exit_progress;
    var _back = _p * _p * (2.65 * _p - 1.65);
    var _bounce = sin(_p * 6.28318) * (1 - _p) * 0.075;

    var _target_x = -display_get_gui_width() * 1.18;
    controls_menu_offset_x = _target_x * (_back + _bounce);

    if (_p >= 1) {
        controls_menu_offset_x = _target_x;
        return true;
    }

    return false;
}

function scr_controls_menu_draw(_alpha, _title = "OPTIONS", _layout = "center") {
    var _controls = scr_controls_menu_ensure_controller();
    if (_controls == noone) return;
    var _coop_controls = scr_multiplayer_active();
    if (!_coop_controls) global.controls_menu_player = 1;

    if (!variable_instance_exists(id, "controls_menu_offset_y")) controls_menu_offset_y = 0;
    if (!variable_instance_exists(id, "controls_menu_offset_x")) controls_menu_offset_x = 0;
    if (!variable_instance_exists(id, "controls_menu_entry_timer")) controls_menu_entry_timer = 0;
    if (!variable_instance_exists(id, "controls_menu_cursor_x")) controls_menu_cursor_x = -1;
    if (!variable_instance_exists(id, "controls_menu_cursor_y")) controls_menu_cursor_y = -1;
    if (!variable_instance_exists(id, "controls_menu_panel_scale")) controls_menu_panel_scale = 1;

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _labels = scr_controls_menu_labels();
    var _count = array_length(_labels);
    var _col_count = 3;
    var _items_per_col = ceil(_count / _col_count);
    if (_count > 4) _items_per_col = max(_items_per_col, 4);
    var _is_compact = (_layout == "right" || _layout == "level");
    var _panel_w = _is_compact ? 800 : min(_gw - 80, 1160);
    var _panel_h = _is_compact ? 600 : min(_gh - 60, 700);
    var _panel_x = (_layout == "right") ? (_gw - _panel_w - 24) : (_gw * 0.5 - _panel_w * 0.5);
    if (_layout == "level") _panel_x = 24;
    _panel_x += controls_menu_offset_x;
    var _panel_y = _gh * 0.5 - _panel_h * 0.5 + ((_layout == "level") ? 0 : controls_menu_offset_y * 0.48);
    var _start_y = _panel_y + 170;
    var _spacing_y = 70;
    var _reset_index = _count;
    var _row_h = 56;
    var _col_w = (_panel_w - 40) / _col_count;
    var _label_w = _is_compact ? 140 : 160;
    var _chip_x = _label_w;
    var _chip_w = _col_w - _label_w - 16;
    var _key_center = _chip_x + _chip_w * 0.5;
    var _label_scale = _is_compact ? 0.42 : 0.52;
    var _key_scale = _is_compact ? 0.45 : 0.55;
    var _col_x_arr = [];
    for (var _c = 0; _c < _col_count; _c++) {
        array_push(_col_x_arr, _panel_x + 24 + _col_w * _c);
    }
    var _player_chip_y = _panel_y + 100;
    var _player_chip_w = 178;
    var _player_1_x = _panel_x + _panel_w * 0.5 - _player_chip_w - 12;
    var _player_2_x = _panel_x + _panel_w * 0.5 + 12;

    var _panel_s = 1;

    draw_set_alpha(0.72 * _alpha);
    draw_set_color(make_color_rgb(10, 10, 20));
    draw_roundrect(_panel_x, _panel_y, _panel_x + _panel_w, _panel_y + _panel_h, false);

    draw_set_alpha(0.35 * _alpha);
    draw_set_color(make_color_rgb(200, 220, 255));
    draw_roundrect(_panel_x + 2, _panel_y + 2, _panel_x + _panel_w - 2, _panel_y + _panel_h - 2, true);

    draw_set_font(mario_ds);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);

    draw_set_alpha(_alpha);
    draw_set_color(c_white);
    draw_text_transformed(_panel_x + 40, _panel_y + 56, scr_tr("CONTROLES", "CONTROLS"), 0.85, 0.85, 0);

    var _gamepad_name = "";
    if (scr_gamepad_any_connected()) {
        _gamepad_name = "Controller";
    }
    if (_gamepad_name != "") {
        draw_set_halign(fa_right);
        draw_set_alpha(0.65 * _alpha);
        draw_set_color(make_color_rgb(180, 200, 230));
        draw_text_transformed(_panel_x + _panel_w - 40, _panel_y + 56, _gamepad_name, 0.40, 0.40, 0);
        draw_set_halign(fa_left);
    }

    if (_coop_controls) {
        for (var _player_chip = 1; _player_chip <= 2; _player_chip++) {
            var _chip_sel = global.controls_menu_player == _player_chip;
            var _px = (_player_chip == 1) ? _player_1_x : _player_2_x;
            draw_set_alpha((_chip_sel ? 0.60 : 0.18) * _alpha * _panel_s);
            draw_set_color(_chip_sel ? make_color_rgb(255, 232, 60) : make_color_rgb(40, 40, 50));
            draw_roundrect(_px, _player_chip_y - 22, _px + _player_chip_w, _player_chip_y + 22, false);
            draw_set_alpha(_alpha * _panel_s);
            draw_set_color(_chip_sel ? c_black : make_color_rgb(180, 180, 180));
            draw_set_halign(fa_center);
            draw_text_transformed(_px + _player_chip_w * 0.5, _player_chip_y, "PLAYER " + string(_player_chip), 0.40, 0.40, 0);
            draw_set_halign(fa_left);
        }
    } else if (variable_global_exists("controls_menu_context")) {
        var _ctx_chip_w = 178;
        for (var _ctx_i = 0; _ctx_i < 2; _ctx_i++) {
            var _ctx_sel = global.controls_menu_context == _ctx_i;
            var _ctx_px = _panel_x + _panel_w * 0.5 - _ctx_chip_w - 12 + (_ctx_i * (_ctx_chip_w + 24));
            draw_set_alpha((_ctx_sel ? 0.60 : 0.18) * _alpha * _panel_s);
            draw_set_color(_ctx_sel ? make_color_rgb(255, 232, 60) : make_color_rgb(40, 40, 50));
            draw_roundrect(_ctx_px, _player_chip_y - 22, _ctx_px + _ctx_chip_w, _player_chip_y + 22, false);
            draw_set_alpha(_alpha * _panel_s);
            draw_set_color(_ctx_sel ? c_black : make_color_rgb(180, 180, 180));
            draw_set_halign(fa_center);
            var _ctx_label = (_ctx_i == 0) ? scr_tr("WORLDMAP", "WORLDMAP") : scr_tr("NIVEAUX", "LEVELS");
            draw_text_transformed(_ctx_px + _ctx_chip_w * 0.5, _player_chip_y, _ctx_label, 0.40, 0.40, 0);
            draw_set_halign(fa_left);
        }
    }

    draw_set_alpha(0.15 * _alpha * _panel_s);
    draw_set_color(make_color_rgb(160, 180, 220));
    draw_roundrect(_panel_x + 20, _panel_y + 132, _panel_x + _panel_w - 20, _panel_y + 134, false);

    var _sel_col = 0;
    var _sel_row = 0;
    if (_controls.controls_index < _count) {
        _sel_col = floor(_controls.controls_index / _items_per_col);
        _sel_row = _controls.controls_index mod _items_per_col;
    } else {
        _sel_col = 2;
        _sel_row = _items_per_col;
    }
    var _target_cx = _col_x_arr[_sel_col] + _chip_x + _chip_w * 0.5;
    var _target_cy = _start_y + _spacing_y * _sel_row;

    if (controls_menu_cursor_x < 0) controls_menu_cursor_x = _target_cx;
    if (controls_menu_cursor_y < 0) controls_menu_cursor_y = _target_cy;
    controls_menu_cursor_x = lerp(controls_menu_cursor_x, _target_cx, 0.35);
    controls_menu_cursor_y = lerp(controls_menu_cursor_y, _target_cy, 0.35);

    var _cur_x = controls_menu_cursor_x;
    var _cur_y = controls_menu_cursor_y;
    var _sel_full_w = _chip_x + _chip_w + 10;

    if (_controls.controls_index <= _count) {
        draw_set_alpha(0.32 * _alpha * _panel_s);
        draw_set_color(make_color_rgb(255, 224, 48));
        draw_roundrect(_col_x_arr[_sel_col] - 10, _cur_y - _row_h * 0.5, _col_x_arr[_sel_col] - 10 + _sel_full_w, _cur_y + _row_h * 0.5, false);

        draw_set_alpha(0.08 * _alpha * _panel_s);
        draw_set_color(c_white);
        draw_roundrect(_col_x_arr[_sel_col] - 8, _cur_y - _row_h * 0.5 + 2, _col_x_arr[_sel_col] - 8 + _sel_full_w - 4, _cur_y + _row_h * 0.5 - 2, false);
    }

    for (var _i = 0; _i < _count; _i++) {
        var _key_value = scr_controls_menu_key_value(_i);
        var _bind_index = scr_controls_menu_bind_index(_i);
        var _key_text = scr_controls_menu_effective_key_name(_key_value, _bind_index);
        var _col = floor(_i / _items_per_col);
        var _row = _i mod _items_per_col;
        var _col_x = _col_x_arr[_col];
        var _row_y = _start_y + _spacing_y * _row;
        var _selected = _i == _controls.controls_index;
        var _rebinding = _bind_index == _controls.rebinding_index;
        var _full_w = _chip_x + _chip_w + 10;

        if (_rebinding) {
            var _rb_pulse = 0.32 + 0.12 * sin(current_time * 0.012);
            draw_set_alpha(_rb_pulse * _alpha * _panel_s);
            draw_set_color(make_color_rgb(220, 45, 45));
            draw_roundrect(_col_x - 10, _row_y - _row_h * 0.5, _col_x - 10 + _full_w, _row_y + _row_h * 0.5, false);
        }

        draw_set_alpha(0.85 * _alpha * _panel_s);
        draw_set_color(make_color_rgb(15, 15, 25));
        draw_roundrect(_col_x + _chip_x, _row_y - 22, _col_x + _chip_x + _chip_w, _row_y + 22, false);

        draw_set_alpha(_alpha * _panel_s);
        if (_rebinding) {
            draw_set_color(make_color_rgb(255, 80, 80));
        } else if (_selected) {
            draw_set_color(c_white);
        } else {
            draw_set_color(make_color_rgb(200, 210, 230));
        }
        draw_text_transformed(_col_x, _row_y, _labels[_i], _label_scale, _label_scale, 0);

        draw_set_halign(fa_center);
        var _btn_sprite = -1;
        if (_key_value >= 1000) {
            switch (_key_text) {
                case "A": _btn_sprite = A_btn; break;
                case "B": _btn_sprite = B_btn; break;
                case "X": _btn_sprite = X_btn; break;
                case "Y": _btn_sprite = Y_btn; break;
                case "LB": _btn_sprite = lb_btn; break;
                case "LT": _btn_sprite = lt_btn; break;
                case "RB": _btn_sprite = rb_btn; break;
                case "RT": _btn_sprite = rt_btn; break;
                case "Select": _btn_sprite = screen_shot_btn; break;
                case "Start": _btn_sprite = start_btn; break;
            }
        }
        if (_btn_sprite != -1) {
            var _btn_scale = 1.8;
            draw_sprite_ext(_btn_sprite, 0, _col_x + _key_center, _row_y + _row_h * 0.5, _btn_scale, _btn_scale, 0, c_white, _alpha * _panel_s);
        } else {
            draw_set_color(_selected ? c_white : make_color_rgb(160, 175, 200));
            draw_text_transformed(_col_x + _key_center, _row_y, _key_text, _key_scale, _key_scale, 0);
        }
        draw_set_halign(fa_left);
    }

    var _col3_x = _col_x_arr[2];
    var _reset_y = _start_y + _spacing_y * _items_per_col;

    draw_set_halign(fa_left);
    draw_set_alpha(_alpha * _panel_s);
    draw_set_color(_controls.controls_index == _reset_index ? make_color_rgb(255, 224, 48) : make_color_rgb(140, 155, 180));
    draw_text_transformed(_col3_x, _reset_y, scr_tr("controles par defaut", "default controls"), 0.48, 0.48, 0);

    draw_set_alpha(0.15 * _alpha * _panel_s);
    draw_set_color(make_color_rgb(160, 180, 220));
    draw_roundrect(_panel_x + 20, _panel_y + _panel_h - 60, _panel_x + _panel_w - 20, _panel_y + _panel_h - 58, false);

    if (_controls.rebinding_index != -1) {
        var _press_pulse = 1 + 0.04 * sin(current_time * 0.01);
        draw_set_halign(fa_center);
        draw_set_alpha(_alpha * _panel_s);
        draw_set_color(make_color_rgb(255, 80, 80));
        draw_text_transformed(_panel_x + _panel_w * 0.5, _panel_y + _panel_h - 36, scr_tr("Appuie sur une touche...", "Press any input..."), 0.52 * _press_pulse, 0.52 * _press_pulse, 0);
    } else {
        draw_set_halign(fa_center);
        draw_set_alpha(0.55 * _alpha * _panel_s);
        draw_set_color(make_color_rgb(160, 180, 220));
        draw_text_transformed(_panel_x + _panel_w * 0.5, _panel_y + _panel_h - 36, scr_tr("selection pour changer   X / Esc pour retour", "select to change   X / Esc to return"), 0.38, 0.38, 0);
    }

    draw_set_halign(fa_left);
    draw_set_color(c_white);
    draw_set_alpha(1);
}

function scr_game_options_defaults() {
    global.option_master_volume = 1;
    global.option_language = 0;
    global.option_screen_shake = true;
    global.option_auto_sprint = false;
    global.option_vibration = 3;
    global.option_fullscreen = true;
}

function scr_game_options_ensure() {
    if (variable_global_exists("game_options_loaded") && global.game_options_loaded) {
        if (!variable_global_exists("option_auto_sprint")) global.option_auto_sprint = false;
        if (!variable_global_exists("option_vibration")) global.option_vibration = 3;
        if (!variable_global_exists("option_fullscreen")) global.option_fullscreen = true;
        return;
    }

    scr_game_options_defaults();

    if (__save_file_exists("options.ini") && __ini_open_platform("options.ini")) {
        global.option_master_volume = clamp(ini_read_real("options", "sound", 100) / 100, 0, 1);
        global.option_language = clamp(round(ini_read_real("options", "language", 0)), 0, 1);
        global.option_screen_shake = ini_read_real("options", "screen_shake", 1) >= 0.5;
        global.option_auto_sprint = ini_read_real("options", "auto_sprint", 0) >= 0.5;
        global.option_vibration = clamp(round(ini_read_real("options", "vibration", 3)), 0, 3);
        global.option_fullscreen = ini_read_real("options", "fullscreen", 1) >= 0.5;
        __ini_close_platform(false);
    }

    global.game_options_loaded = true;
}

function scr_game_options_save() {
    scr_game_options_ensure();

    if (__ini_open_platform("options.ini")) {
        ini_write_real("options", "sound", round(global.option_master_volume * 100));
        ini_write_real("options", "language", global.option_language);
        ini_write_real("options", "screen_shake", global.option_screen_shake ? 1 : 0);
        ini_write_real("options", "auto_sprint", global.option_auto_sprint ? 1 : 0);
        ini_write_real("options", "vibration", global.option_vibration);
    ini_write_real("options", "fullscreen", global.option_fullscreen ? 1 : 0);
        __ini_close_platform(true);
    }
}

function scr_game_options_apply_audio(_pause_multiplier = 1) {
    scr_game_options_ensure();
    audio_master_gain(clamp(global.option_master_volume * _pause_multiplier, 0, 1));
}

function scr_game_options_apply_fullscreen() {
    scr_game_options_ensure();
    if (os_type != os_switch) {
        window_set_fullscreen(global.option_fullscreen);
    }
}

function scr_tr(_fr, _en) {
    scr_game_options_ensure();
    return (global.option_language == 0) ? _fr : _en;
}

function scr_options_menu_labels() {
    return [
        scr_tr("son", "sound"),
        scr_tr("langue", "language"),
        scr_tr("secousses GUI", "GUI shake"),
        scr_tr("auto-sprint", "auto-sprint"),
        scr_tr("vibration", "vibration"),
        scr_tr("plein ecran", "fullscreen")
    ];
}

function scr_options_menu_vibration_text() {
    switch (global.option_vibration) {
        case 0: return scr_tr("aucune", "none");
        case 1: return scr_tr("faible", "low");
        case 2: return scr_tr("normal", "normal");
        case 3: return scr_tr("fort", "high");
    }
    return scr_tr("normal", "normal");
}

function scr_options_menu_bool_text(_value) {
    return _value ? scr_tr("oui", "on") : scr_tr("non", "off");
}

function scr_options_menu_value(_index) {
    scr_game_options_ensure();

    switch (_index) {
        case 0: return string(round(global.option_master_volume * 100)) + "%";
        case 1: return (global.option_language == 0) ? "FRANCAIS" : "ENGLISH";
        case 2: return scr_options_menu_bool_text(global.option_screen_shake);
        case 3: return scr_options_menu_bool_text(global.option_auto_sprint);
        case 4: return scr_options_menu_vibration_text();
        case 5: return scr_options_menu_bool_text(global.option_fullscreen);
    }

    return "";
}

function scr_options_menu_begin() {
    scr_game_options_ensure();

    options_menu_axis = "x";
    options_menu_offset_x = -display_get_gui_width() * 1.18;
    options_menu_offset_y = 0;
    options_menu_index = 0;
    options_menu_nav_cooldown = 10;
    options_menu_exit_progress = 0;
    options_menu_entry_timer = 0;
    options_menu_flash = 0;
    options_menu_cursor_x = -1;
    options_menu_cursor_y = -1;
    options_menu_panel_scale = 1;
}

function scr_options_menu_begin_horizontal() {
    scr_game_options_ensure();

    options_menu_axis = "x";
    options_menu_offset_x = -display_get_gui_width() * 1.18;
    options_menu_offset_y = 0;
    options_menu_index = 0;
    options_menu_nav_cooldown = 10;
    options_menu_exit_progress = 0;
}

function scr_options_menu_change(_dir) {
    scr_game_options_ensure();

    if (_dir == 0) _dir = 1;

    switch (options_menu_index) {
        case 0:
            global.option_master_volume = clamp(round((global.option_master_volume + 0.05 * _dir) * 20) / 20, 0, 1);
            scr_game_options_apply_audio((variable_global_exists("is_paused") && global.is_paused) ? 0.3 : 1);
        break;

        case 1:
            global.option_language = (global.option_language == 0) ? 1 : 0;
        break;

        case 2:
            global.option_screen_shake = !global.option_screen_shake;
        break;

        case 3:
            global.option_auto_sprint = !global.option_auto_sprint;
        break;

        case 4:
            global.option_vibration = clamp((global.option_vibration + _dir + 4) mod 4, 0, 3);
        break;

        case 5:
            global.option_fullscreen = !global.option_fullscreen;
            window_set_fullscreen(global.option_fullscreen);
        break;
    }

    scr_game_options_save();

    var _snd = asset_get_index("menu_switch_sound");
    if (_snd != -1) audio_play_sound(_snd, 4, false);
}

function scr_options_menu_step(_close_pressed) {
    scr_game_options_ensure();

    if (!variable_instance_exists(id, "options_menu_offset_y")) options_menu_offset_y = 0;
    if (!variable_instance_exists(id, "options_menu_offset_x")) options_menu_offset_x = 0;
    if (!variable_instance_exists(id, "options_menu_nav_cooldown")) options_menu_nav_cooldown = 0;
    if (!variable_instance_exists(id, "options_menu_index")) options_menu_index = 0;
    if (!variable_instance_exists(id, "options_menu_entry_timer")) options_menu_entry_timer = 0;
    if (!variable_instance_exists(id, "options_menu_flash")) options_menu_flash = 0;

    var _horizontal = variable_instance_exists(id, "options_menu_axis") && options_menu_axis == "x";
    if (_horizontal) {
        options_menu_offset_x = lerp(options_menu_offset_x, 0, 0.32);
    } else {
        options_menu_offset_y = lerp(options_menu_offset_y, 0, 0.32);
    }

    if (_close_pressed) return true;
    if (options_menu_nav_cooldown > 0) options_menu_nav_cooldown--;

    var _dpad_up = scr_gamepad_button_check_pressed(gp_padu);
    var _dpad_down = scr_gamepad_button_check_pressed(gp_padd);
    var _dpad_left = scr_gamepad_button_check_pressed(gp_padl);
    var _dpad_right = scr_gamepad_button_check_pressed(gp_padr);

    var _opt_stick_h = 0;
    var _opt_stick_v = 0;
    var _opt_active_dev = scr_gamepad_active_device();
    if (scr_gamepad_slot_readable(_opt_active_dev)) {
        _opt_stick_h = gamepad_axis_value(_opt_active_dev, gp_axislh);
        _opt_stick_v = gamepad_axis_value(_opt_active_dev, gp_axislv);
    }
    if (abs(_opt_stick_v) < 0.5 && abs(_opt_stick_h) < 0.5) {
        var _opt_dev_count = scr_gamepad_device_count_safe();
        for (var _odi = 0; _odi < _opt_dev_count; _odi++) {
            if (_odi == _opt_active_dev || !scr_gamepad_slot_readable(_odi)) continue;
            _opt_stick_h = gamepad_axis_value(_odi, gp_axislh);
            _opt_stick_v = gamepad_axis_value(_odi, gp_axislv);
            if (abs(_opt_stick_v) > 0.5 || abs(_opt_stick_h) > 0.5) break;
        }
    }

    var _up = keyboard_check_pressed(vk_up) || _dpad_up || (_opt_stick_v < -0.5);
    var _down = keyboard_check_pressed(vk_down) || _dpad_down || (_opt_stick_v > 0.5);
    var _left = keyboard_check_pressed(vk_left) || _dpad_left || (_opt_stick_h < -0.5);
    var _right = keyboard_check_pressed(vk_right) || _dpad_right || (_opt_stick_h > 0.5);
    var _select = scr_bind_select_pressed();
    var _touch = scr_gui_touch_pressed();

    var _count = array_length(scr_options_menu_labels());

    if (!is_undefined(_touch) && options_menu_nav_cooldown <= 0) {
        var _touch_index = -1;
        var _gw = display_get_gui_width();
        var _gh = display_get_gui_height();
        var _layouts = ["level", "center"];

        for (var _layout_i = 0; _layout_i < array_length(_layouts); _layout_i++) {
            var _layout = _layouts[_layout_i];
            var _is_compact = (_layout == "level");
            var _panel_w = _is_compact ? 760 : 1040;
            var _panel_h = 650;
            var _panel_x = _is_compact ? 24 : (_gw * 0.5 - _panel_w * 0.5);
            _panel_x += options_menu_offset_x;
            var _panel_y = _gh * 0.5 - _panel_h * 0.5 + (_is_compact ? 0 : options_menu_offset_y * 0.48);
            var _start_y = _panel_y + 170;
            var _row_x = _panel_x + 70;
            var _row_w = _panel_w - 140;

            for (var _hit_i = 0; _hit_i < _count; _hit_i++) {
                var _row_y = _start_y + 78 * _hit_i;

                if (scr_gui_point_in_rect(_touch, _row_x - 18, _row_y - 28, _row_w, 56)) {
                    _touch_index = _hit_i;
                    break;
                }
            }

            if (_touch_index != -1) break;
        }

        if (_touch_index != -1) {
            options_menu_index = _touch_index;
            scr_options_menu_change(1);
            options_menu_nav_cooldown = 10;
            return false;
        }
    }

    if (options_menu_nav_cooldown <= 0) {
        if (_up) {
            options_menu_index = (options_menu_index + _count - 1) mod _count;
            options_menu_nav_cooldown = 10;
            var _move_up_snd = asset_get_index("menu_switch_sound");
            if (_move_up_snd != -1) audio_play_sound(_move_up_snd, 4, false);
        } else if (_down) {
            options_menu_index = (options_menu_index + 1) mod _count;
            options_menu_nav_cooldown = 10;
            var _move_down_snd = asset_get_index("menu_switch_sound");
            if (_move_down_snd != -1) audio_play_sound(_move_down_snd, 4, false);
        } else if (_left) {
            scr_options_menu_change(-1);
            options_menu_nav_cooldown = 10;
        } else if (_right || _select) {
            scr_options_menu_change(1);
            options_menu_nav_cooldown = 10;
            options_menu_flash = 6;
        }
    }

    options_menu_entry_timer = min(options_menu_entry_timer + 1, 300);
    options_menu_flash = max(0, options_menu_flash - 1);

    return false;
}

function scr_options_menu_exit_step(_speed = 0.18) {
    if (!variable_instance_exists(id, "options_menu_offset_y")) options_menu_offset_y = 0;
    if (!variable_instance_exists(id, "options_menu_offset_x")) options_menu_offset_x = 0;
    if (!variable_instance_exists(id, "options_menu_exit_progress")) options_menu_exit_progress = 0;
    if (!variable_instance_exists(id, "options_menu_entry_timer")) options_menu_entry_timer = 0;
    if (!variable_instance_exists(id, "options_menu_cursor_x")) options_menu_cursor_x = -1;
    if (!variable_instance_exists(id, "options_menu_cursor_y")) options_menu_cursor_y = -1;
    if (!variable_instance_exists(id, "options_menu_panel_scale")) options_menu_panel_scale = 1;
    options_menu_entry_timer = 0;
    options_menu_cursor_x = -1;
    options_menu_cursor_y = -1;

    var _duration = max(1, room_speed * 0.22);
    options_menu_exit_progress = min(1, options_menu_exit_progress + 1 / _duration);

    var _p = options_menu_exit_progress;
    var _back = _p * _p * (2.65 * _p - 1.65);
    var _bounce = sin(_p * 6.28318) * (1 - _p) * 0.075;

    var _target_x = -display_get_gui_width() * 1.18;
    options_menu_offset_x = _target_x * (_back + _bounce);

    if (_p >= 1) {
        options_menu_offset_x = _target_x;
        return true;
    }

    return false;
}

function scr_options_menu_draw(_alpha, _title = "OPTION", _layout = "level") {
    scr_game_options_ensure();

    if (!variable_instance_exists(id, "options_menu_offset_y")) options_menu_offset_y = 0;
    if (!variable_instance_exists(id, "options_menu_offset_x")) options_menu_offset_x = 0;
    if (!variable_instance_exists(id, "options_menu_index")) options_menu_index = 0;
    if (!variable_instance_exists(id, "options_menu_entry_timer")) options_menu_entry_timer = 0;
    if (!variable_instance_exists(id, "options_menu_flash")) options_menu_flash = 0;
    if (!variable_instance_exists(id, "options_menu_cursor_x")) options_menu_cursor_x = -1;
    if (!variable_instance_exists(id, "options_menu_cursor_y")) options_menu_cursor_y = -1;
    if (!variable_instance_exists(id, "options_menu_panel_scale")) options_menu_panel_scale = 1;

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _labels = scr_options_menu_labels();
    var _is_compact = (_layout == "right" || _layout == "level");
    var _panel_w = _is_compact ? 760 : 1040;
    var _panel_h = 650;
    var _panel_x = (_layout == "right") ? (_gw - _panel_w - 24) : (_gw * 0.5 - _panel_w * 0.5);
    if (_layout == "level") _panel_x = 24;
    _panel_x += options_menu_offset_x;
    var _panel_y = _gh * 0.5 - _panel_h * 0.5 + ((_layout == "level") ? 0 : options_menu_offset_y * 0.48);
    var _start_y = _panel_y + 170;
    var _spacing_y = 78;
    var _row_x = _panel_x + 70;
    var _row_w = _panel_w - 140;
    var _chip_w = 178;
    var _chip_x = _row_x + _row_w - _chip_w - 20;

    var _panel = asset_get_index("btn_example");
    if (_panel != -1) {
        draw_set_alpha(0.88 * _alpha);
        draw_sprite_stretched(_panel, 0, _panel_x, _panel_y, _panel_w, _panel_h);
    } else {
        draw_set_alpha(0.76 * _alpha);
        draw_set_color(c_black);
        draw_roundrect(_panel_x, _panel_y, _panel_x + _panel_w, _panel_y + _panel_h, false);
    }

    draw_set_font(mario_ds);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_alpha(_alpha);
    draw_set_color(c_white);
    draw_text_transformed(_panel_x + 70, _panel_y + 70, _title, 0.9, 0.9, 0);

    var _target_row_y = _start_y + _spacing_y * options_menu_index;
    if (options_menu_cursor_x < 0) options_menu_cursor_x = _row_x + _row_w * 0.5;
    if (options_menu_cursor_y < 0) options_menu_cursor_y = _target_row_y;
    options_menu_cursor_x = lerp(options_menu_cursor_x, _row_x + _row_w * 0.5, 0.35);
    options_menu_cursor_y = lerp(options_menu_cursor_y, _target_row_y, 0.35);

    var _flash_boost = 0;
    if (options_menu_flash > 0) {
        _flash_boost = (options_menu_flash / 6) * 0.2;
    }

    for (var _i = 0; _i < array_length(_labels); _i++) {
        var _row_y = _start_y + _spacing_y * _i;
        var _selected = _i == options_menu_index;
        var _row_h = 48;

        var _row_alpha = _alpha;

        if (_selected) {
            var _sel_x1 = _row_x - 18;
            var _sel_y1 = options_menu_cursor_y - _row_h * 0.5;
            var _sel_x2 = _row_x - 18 + _row_w;
            var _sel_y2 = options_menu_cursor_y + _row_h * 0.5;
            var _pulse = 1 + 0.015 * sin(current_time * 0.007);

            draw_set_alpha((0.46 + _flash_boost) * _row_alpha);
            draw_set_color(make_color_rgb(255, 224, 48));
            draw_roundrect(_sel_x1, _sel_y1, _sel_x2, _sel_y2, false);

            draw_set_alpha(0.1 * _row_alpha);
            draw_set_color(c_white);
            draw_roundrect(_sel_x1 + 2, _sel_y1 + 2, _sel_x2 - 2, _sel_y2 - 2, false);
        } else {
            draw_set_alpha(0.18 * _row_alpha);
            draw_set_color(c_black);
            draw_roundrect(_row_x - 18, _row_y - _row_h * 0.5, _row_x - 18 + _row_w, _row_y + _row_h * 0.5, false);
        }

        var _chip_h = 36;
        var _chip_y = _row_y - _chip_h * 0.5;

        if (_i == 0 && _panel != -1) {
            var _bar_fill = clamp(global.option_master_volume, 0, 1);
            var _fill_w = max(1, _chip_w * _bar_fill);

            draw_set_alpha((_selected ? 0.22 : 0.12) * _row_alpha);
            draw_set_color(c_black);
            draw_roundrect(_chip_x, _chip_y, _chip_x + _chip_w, _chip_y + _chip_h, false);

            draw_set_alpha(1);
            draw_sprite_stretched_ext(_panel, 0, _chip_x, _chip_y, _chip_w, _chip_h, c_white, (_selected ? 0.22 : 0.13) * _row_alpha);

            if (_bar_fill > 0) {
                draw_sprite_stretched_ext(_panel, 0, _chip_x, _chip_y, _fill_w, _chip_h, make_color_rgb(255, 224, 48), (_selected ? 0.76 : 0.54) * _row_alpha);
            }

            draw_set_alpha((_selected ? 0.26 : 0.13) * _row_alpha);
            draw_set_color(c_black);
            draw_roundrect(_chip_x, _chip_y, _chip_x + _chip_w, _chip_y + _chip_h, true);
        } else {
            draw_set_alpha(0.9 * _row_alpha);
            draw_set_color(c_black);
            draw_roundrect(_chip_x, _chip_y, _chip_x + _chip_w, _chip_y + _chip_h, false);
        }

        var _label_col = _selected ? c_yellow : c_white;
        if (_flash_boost > 0 && _selected) _label_col = merge_color(c_yellow, c_white, _flash_boost * 3);
        draw_set_alpha(_row_alpha);
        draw_set_color(_label_col);
        draw_text_transformed(_row_x, _row_y, _labels[_i], 0.50, 0.50, 0);

        draw_set_halign(fa_center);
        draw_text_transformed(_chip_x + _chip_w * 0.5, _row_y, scr_options_menu_value(_i), 0.46, 0.46, 0);
        draw_set_halign(fa_left);
    }

    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(210, 225, 255));
    draw_set_alpha(_alpha);
    draw_text_transformed(_panel_x + _panel_w * 0.5, _panel_y + _panel_h - 70, scr_tr("gauche / droite pour changer   X / Esc pour retour", "left / right to change   X / Esc to return"), 0.38, 0.38, 0);

    draw_set_halign(fa_left);
    draw_set_color(c_white);
    draw_set_alpha(1);
}

function scr_room_music_ensure_globals() {
    if (!variable_global_exists("music_above")) global.music_above = -1;
    if (!variable_global_exists("music_under")) global.music_under = -1;
    if (!variable_global_exists("rain_above")) global.rain_above = -1;
    if (!variable_global_exists("rain_under")) global.rain_under = -1;
    if (!variable_global_exists("water_ambient")) global.water_ambient = -1;
    if (!variable_global_exists("room_music_above_asset")) global.room_music_above_asset = -1;
    if (!variable_global_exists("room_music_under_asset")) global.room_music_under_asset = -1;
    if (!variable_global_exists("room_water_ambient_asset")) global.room_water_ambient_asset = -1;
    if (!variable_global_exists("room_rain_above_asset")) global.room_rain_above_asset = -1;
    if (!variable_global_exists("room_rain_under_asset")) global.room_rain_under_asset = -1;
}

function scr_room_music_handle_playing(_handle) {
    return scr_audio_sound_valid(_handle) && audio_is_playing(_handle);
}

function scr_room_music_stop_current() {
    scr_room_music_ensure_globals();

    if (scr_audio_sound_valid(global.music_above)) audio_stop_sound(global.music_above);
    if (scr_audio_sound_valid(global.music_under)) audio_stop_sound(global.music_under);
    if (scr_audio_sound_valid(global.rain_above)) audio_stop_sound(global.rain_above);
    if (scr_audio_sound_valid(global.rain_under)) audio_stop_sound(global.rain_under);
    if (scr_audio_sound_valid(global.water_ambient)) audio_stop_sound(global.water_ambient);

    if (asset_get_index("water_waves_bgs") >= 0) audio_stop_sound(water_waves_bgs);
    if (asset_get_index("rain_sfx") >= 0) audio_stop_sound(rain_sfx);
    if (asset_get_index("rain_sfx_underwater") >= 0) audio_stop_sound(rain_sfx_underwater);

    global.music_above = -1;
    global.music_under = -1;
    global.rain_above = -1;
    global.rain_under = -1;
    global.water_ambient = -1;
    global.room_music_above_asset = -1;
    global.room_music_under_asset = -1;
    global.room_water_ambient_asset = -1;
    global.room_rain_above_asset = -1;
    global.room_rain_under_asset = -1;
}

function scr_room_music_play_loop(_asset, _priority, _gain) {
    if (!scr_audio_sound_valid(_asset)) return -1;

    var _handle = audio_play_sound(_asset, _priority, true);
    scr_audio_gain_if_valid(_handle, _gain, 0);
    return _handle;
}

function scr_room_music_start(
    _above_asset,
    _above_priority,
    _above_gain,
    _under_asset = -1,
    _under_priority = 0,
    _under_gain = 0,
    _ambient_asset = -1,
    _ambient_priority = 0,
    _ambient_gain = 0,
    _rain_above_asset = -1,
    _rain_above_priority = 0,
    _rain_above_gain = 0,
    _rain_under_asset = -1,
    _rain_under_priority = 0,
    _rain_under_gain = 0
) {
    scr_room_music_ensure_globals();

    var _same_assets =
        global.room_music_above_asset == _above_asset
        && global.room_music_under_asset == _under_asset
        && global.room_water_ambient_asset == _ambient_asset
        && global.room_rain_above_asset == _rain_above_asset
        && global.room_rain_under_asset == _rain_under_asset;

    var _handles_playing =
        (!scr_audio_sound_valid(_above_asset) || scr_room_music_handle_playing(global.music_above))
        && (!scr_audio_sound_valid(_under_asset) || scr_room_music_handle_playing(global.music_under))
        && (!scr_audio_sound_valid(_ambient_asset) || scr_room_music_handle_playing(global.water_ambient))
        && (!scr_audio_sound_valid(_rain_above_asset) || scr_room_music_handle_playing(global.rain_above))
        && (!scr_audio_sound_valid(_rain_under_asset) || scr_room_music_handle_playing(global.rain_under));

    if (_same_assets && _handles_playing) {
        scr_audio_gain_if_valid(global.music_above, _above_gain, 0);
        scr_audio_gain_if_valid(global.music_under, _under_gain, 0);
        scr_audio_gain_if_valid(global.water_ambient, _ambient_gain, 0);
        scr_audio_gain_if_valid(global.rain_above, _rain_above_gain, 0);
        scr_audio_gain_if_valid(global.rain_under, _rain_under_gain, 0);
        return;
    }

    scr_room_music_stop_current();

    global.music_above = scr_room_music_play_loop(_above_asset, _above_priority, _above_gain);
    global.music_under = scr_room_music_play_loop(_under_asset, _under_priority, _under_gain);
    global.water_ambient = scr_room_music_play_loop(_ambient_asset, _ambient_priority, _ambient_gain);
    global.rain_above = scr_room_music_play_loop(_rain_above_asset, _rain_above_priority, _rain_above_gain);
    global.rain_under = scr_room_music_play_loop(_rain_under_asset, _rain_under_priority, _rain_under_gain);

    global.room_music_above_asset = _above_asset;
    global.room_music_under_asset = _under_asset;
    global.room_water_ambient_asset = _ambient_asset;
    global.room_rain_above_asset = _rain_above_asset;
    global.room_rain_under_asset = _rain_under_asset;
}

function scr_room_music_above_asset() {
    scr_room_music_ensure_globals();
    return global.room_music_above_asset;
}

function scr_block_hitter_ground_pound(_inst) {
    if (_inst == noone || !instance_exists(_inst)) return false;

    return (
        variable_instance_exists(_inst, "is_air_attacking")
        && _inst.is_air_attacking
        && _inst.air_attack_type == "ground_pound"
        && (!variable_instance_exists(_inst, "yspd") || _inst.yspd > 0)
    ) || (
        variable_instance_exists(_inst, "ground_pound_landing")
        && _inst.ground_pound_landing
    );
}

function scr_block_hitter_from_below(_inst, _block) {
    if (_inst == noone || _block == noone) return false;
    if (!instance_exists(_inst) || !instance_exists(_block)) return false;
    if (!variable_instance_exists(_inst, "yspd")) return false;

    return _inst.yspd < 0 && _inst.y < _block.y;
}

function scr_block_hitter_is_shell(_inst) {
    if (_inst == noone || !instance_exists(_inst)) return false;

    return _inst.object_index == obj_koopa
        && variable_instance_exists(_inst, "is_shell")
        && _inst.is_shell
        && variable_instance_exists(_inst, "is_shell_moving")
        && _inst.is_shell_moving;
}

function scr_block_touching_underside(_block, _inst, _x_margin = 8, _y_margin = 10) {
    if (_block == noone || _inst == noone) return false;
    if (!instance_exists(_block) || !instance_exists(_inst)) return false;

    return _inst.bbox_right >= _block.bbox_left - _x_margin
        && _inst.bbox_left <= _block.bbox_right + _x_margin
        && _inst.bbox_bottom >= _block.bbox_bottom - 6
        && _inst.bbox_top <= _block.bbox_bottom + _y_margin;
}

function scr_block_touching_top(_block, _inst, _x_margin = 8, _y_margin = 10) {
    if (_block == noone || _inst == noone) return false;
    if (!instance_exists(_block) || !instance_exists(_inst)) return false;

    return _inst.bbox_right >= _block.bbox_left - _x_margin
        && _inst.bbox_left <= _block.bbox_right + _x_margin
        && _inst.bbox_bottom >= _block.bbox_top - _y_margin
        && _inst.bbox_top <= _block.bbox_top + 6;
}

function scr_block_shell_hits_from_below(_inst, _block, _x_margin = 8, _y_margin = 10) {
    if (!scr_block_hitter_is_shell(_inst)) return false;
    if (!variable_instance_exists(_inst, "yspd")) return false;

    return _inst.yspd < 0 && scr_block_touching_underside(_block, _inst, _x_margin, _y_margin);
}

function scr_block_shell_hits_side(_inst, _block, _x_margin = 4) {
    if (!scr_block_hitter_is_shell(_inst)) return false;
    if (!variable_instance_exists(_inst, "xspd") || abs(_inst.xspd) <= 0.1) return false;
    if (_block == noone || !instance_exists(_block)) return false;

    var _overlaps_y = _inst.bbox_bottom > _block.bbox_top + 2
        && _inst.bbox_top < _block.bbox_bottom - 2;
    var _touches_x = _inst.bbox_right >= _block.bbox_left - _x_margin
        && _inst.bbox_left <= _block.bbox_right + _x_margin;
    var _moving_toward_block = (_inst.xspd > 0 && _inst.x < _block.x)
        || (_inst.xspd < 0 && _inst.x > _block.x);

    return _overlaps_y && _touches_x && _moving_toward_block;
}

function scr_block_candidate_beats_actor_target(_block, _candidate, _inst, _best_dist, _x_margin = 8, _y_margin = 10) {
    if (_candidate == noone || _candidate == _block || !instance_exists(_candidate)) return false;
    if (variable_instance_exists(_candidate, "got_hit") && _candidate.got_hit) return false;
    if (!scr_block_touching_underside(_candidate, _inst, _x_margin, _y_margin)) return false;
    if (abs(_candidate.bbox_bottom - _block.bbox_bottom) > _y_margin) return false;

    var _actor_center_x = (_inst.bbox_left + _inst.bbox_right) * 0.5;
    var _candidate_center_x = (_candidate.bbox_left + _candidate.bbox_right) * 0.5;
    var _candidate_dist = abs(_actor_center_x - _candidate_center_x);

    return _candidate_dist < _best_dist - 0.5;
}

function scr_block_is_preferred_actor_target(_block, _inst, _x_margin = 8, _y_margin = 10) {
    if (_block == noone || _inst == noone) return false;
    if (!instance_exists(_block) || !instance_exists(_inst)) return false;

    var _actor_center_x = (_inst.bbox_left + _inst.bbox_right) * 0.5;
    var _block_center_x = (_block.bbox_left + _block.bbox_right) * 0.5;
    var _best_dist = abs(_actor_center_x - _block_center_x);

    var _block_objects = [Brick_block, Brick_block_vrai, oLevelBlock, oQblock, oQblock_mushroom, oQblock_vine];

    for (var _obj_i = 0; _obj_i < array_length(_block_objects); _obj_i++) {
        var _candidate_count = instance_number(_block_objects[_obj_i]);

        for (var _candidate_i = 0; _candidate_i < _candidate_count; _candidate_i++) {
            if (scr_block_candidate_beats_actor_target(_block, instance_find(_block_objects[_obj_i], _candidate_i), _inst, _best_dist, _x_margin, _y_margin)) {
                return false;
            }
        }
    }

    return true;
}

function scr_block_find_actor_hitter(_block, _object, _x_margin = 8, _y_margin = 10) {
    var _count = instance_number(_object);

    for (var _i = 0; _i < _count; _i++) {
        var _inst = instance_find(_object, _i);

        if (_inst == noone || !instance_exists(_inst)) continue;
        var _ground_pound = scr_block_hitter_ground_pound(_inst);
        var _touches_underside = scr_block_touching_underside(_block, _inst, _x_margin, _y_margin);
        var _touches_top = _ground_pound && scr_block_touching_top(_block, _inst, _x_margin, _y_margin);

        if (!_touches_underside && !_touches_top) continue;
        if (_touches_underside && !scr_block_is_preferred_actor_target(_block, _inst, _x_margin, _y_margin)) continue;

        if (scr_block_hitter_from_below(_inst, _block) || _ground_pound) {
            return _inst;
        }
    }

    return noone;
}

function scr_block_find_shell_hitter(_block, _x_margin = 8, _y_margin = 10) {
    var _count = instance_number(obj_koopa);

    for (var _i = 0; _i < _count; _i++) {
        var _inst = instance_find(obj_koopa, _i);

        if (_inst == noone || !instance_exists(_inst)) continue;

        if (
            scr_block_shell_hits_from_below(_inst, _block, _x_margin, _y_margin)
            || scr_block_shell_hits_side(_inst, _block, 4)
        ) {
            return _inst;
        }
    }

    return noone;
}

function scr_block_find_hitter(_block, _x_margin = 8, _y_margin = 10) {
    var _hitter = scr_block_find_actor_hitter(_block, oPlayer, _x_margin, _y_margin);
    if (_hitter != noone) return _hitter;

    _hitter = scr_block_find_actor_hitter(_block, oDonkey_kong, _x_margin, _y_margin);
    if (_hitter != noone) return _hitter;

    return scr_block_find_shell_hitter(_block, _x_margin, _y_margin);
}

function scr_block_stop_hitter_y(_inst) {
    if (_inst == noone || !instance_exists(_inst)) return;
    if (!variable_instance_exists(_inst, "yspd")) return;

    if (scr_block_hitter_is_shell(_inst)) {
        _inst.yspd = max(1.2, abs(_inst.yspd) * 0.35);
    } else {
        _inst.yspd = 0;
        _inst.block_hit_anim_timer = 14;
    }
}

function scr_block_trigger(_block, _hitter = noone, _ground_pound = false, _stop_y = false) {
    if (_block == noone || !instance_exists(_block)) return false;
    if (_block.object_index == oLevelBlock) {
        return scr_level_block_trigger(_block, _hitter, _ground_pound, _stop_y);
    }

    if (variable_instance_exists(_block, "got_hit") && _block.got_hit) return false;
    if (variable_instance_exists(_block, "is_hit") && _block.is_hit && !variable_instance_exists(_block, "got_hit")) return false;

    if (variable_instance_exists(_block, "is_hit")) _block.is_hit = true;
    if (variable_instance_exists(_block, "hit_from_ground_pound")) _block.hit_from_ground_pound = _ground_pound;

    if (variable_instance_exists(_block, "anim_timer")) {
        _block.anim_timer = max(_block.anim_timer, 10);
    }

    if (_stop_y) {
        scr_block_stop_hitter_y(_hitter);
    }

    return true;
}

function scr_map3d_get_z(_inst) {
    if (variable_instance_exists(_inst, "height_ground_z")) {
        return _inst.height_ground_z;
    }

    if (variable_instance_exists(_inst, "z")) {
        return _inst.z;
    }

    return variable_global_exists("height_player_z") ? global.height_player_z : 0;
}

function scr_map3d_switch_culled(_x, _y, _radius = 900) {
    if (os_type != os_switch) return false;
    if (!instance_exists(obj_camera)) return false;

    var _cam = instance_find(obj_camera, 0);
    if (!variable_instance_exists(_cam, "from_x") || !variable_instance_exists(_cam, "from_y")) return false;

    var _menu_camera = (variable_global_exists("start_menu_active") && global.start_menu_active)
        || (variable_global_exists("start_menu_fade_out_active") && global.start_menu_fade_out_active)
        || (variable_global_exists("start_menu_camera_transition_active") && global.start_menu_camera_transition_active);
    var _switch_radius = _menu_camera ? max(_radius, 1450) : min(_radius, 760);

    return abs(_x - _cam.from_x) > _switch_radius || abs(_y - _cam.from_y) > _switch_radius;
}

function scr_world_shadow_can_draw(_sprite = -1) {
    if (os_type == os_switch) return false;
    if (!variable_global_exists("world_map_shadows_enabled") || !global.world_map_shadows_enabled) return false;
    if (room != asset_get_index("worldmap1")) return false;
    if (variable_instance_exists(id, "map_shadow_ignore") && map_shadow_ignore) return false;

    var _water_obj = asset_get_index("oWater_map");
    if (_water_obj >= 0 && object_index == _water_obj) return false;

    var _wall_a = asset_get_index("oWall_3d1");
    var _wall_b = asset_get_index("oWall_3d2");
    var _wall_c = asset_get_index("oWall_3d2_1");
    var _wall_d = asset_get_index("oWall_3d2_2");
    var _wall_e = asset_get_index("oWall3d2");

    if (object_index == _wall_a || object_index == _wall_b || object_index == _wall_c || object_index == _wall_d || object_index == _wall_e) return false;

    var _ground_obj = asset_get_index("obj_3d_ground");
    var _side_obj = asset_get_index("obj_3d_side");
    var _diag_left_obj = asset_get_index("obj_3d_diagobal_left");
    var _diag_right_obj = asset_get_index("obj_3d_diagobal_right");

    if (object_index == _ground_obj || object_index == _side_obj || object_index == _diag_left_obj || object_index == _diag_right_obj) return false;

    var _plat_obj = asset_get_index("oPlat_3d");
    if (_plat_obj >= 0 && object_index == _plat_obj) return false;

    var _water_sprite = asset_get_index("spr_water_blue");
    if (_water_sprite >= 0 && _sprite == _water_sprite) return false;

    return true;
}

function scr_world_shadow_ground_z(_fallback = 0) {
    if (variable_instance_exists(id, "shadow_ground_z")) return shadow_ground_z;

    var _ground_z = _fallback;
    if (variable_instance_exists(id, "z")) _ground_z = z;
    if (variable_instance_exists(id, "editor_3d_z_offset")) _ground_z += editor_3d_z_offset;

    return _ground_z;
}

function scr_world_shadow_shader_begin(_alpha = 1) {
    var _shader = asset_get_index("sh_world_shadow");
    if (_shader < 0) return false;

    if (!variable_global_exists("world_shadow_alpha")) global.world_shadow_alpha = 0.34;
    if (!variable_global_exists("world_shadow_color_r")) global.world_shadow_color_r = 0.025;
    if (!variable_global_exists("world_shadow_color_g")) global.world_shadow_color_g = 0.03;
    if (!variable_global_exists("world_shadow_color_b")) global.world_shadow_color_b = 0.055;

    shader_set(_shader);

    var _uniform_color = shader_get_uniform(_shader, "u_shadow_color");
    shader_set_uniform_f(
        _uniform_color,
        global.world_shadow_color_r,
        global.world_shadow_color_g,
        global.world_shadow_color_b,
        clamp(global.world_shadow_alpha * _alpha, 0, 1)
    );

    return true;
}

function scr_world_shadow_offset_x() {
    return variable_global_exists("world_shadow_offset_x") ? global.world_shadow_offset_x : 0;
}

function scr_world_shadow_offset_y() {
    return variable_global_exists("world_shadow_offset_y") ? global.world_shadow_offset_y : 0;
}

function scr_world_shadow_z_bias() {
    return variable_global_exists("world_shadow_z_bias") ? global.world_shadow_z_bias : 3;
}

function scr_world_shadow_flat_y_scale() {
    return variable_global_exists("world_shadow_flat_y_scale") ? global.world_shadow_flat_y_scale : 1.0;
}

function scr_world_shadow_flat_x_scale() {
    return variable_global_exists("world_shadow_flat_x_scale") ? global.world_shadow_flat_x_scale : 1.0;
}

function scr_world_shadow_angle_offset() {
    return variable_global_exists("world_shadow_angle_offset") ? global.world_shadow_angle_offset : 0;
}

function scr_world_shadow_draw_flat_sprite(_sprite, _image, _world_x, _world_y, _ground_z, _angle = 0, _xscale = 1, _yscale = 1, _alpha = 1, _size = 1) {
    if (_sprite < 0 || _alpha <= 0) return;
    if (!scr_world_shadow_can_draw(_sprite)) return;
    if (!scr_world_shadow_shader_begin(_alpha)) return;

    var _off_x = variable_instance_exists(id, "shadow_y_off_x") ? shadow_y_off_x : 0;
    var _off_y = variable_instance_exists(id, "shadow_y_off_y") ? shadow_y_off_y : 0;
    var _off_z = variable_instance_exists(id, "shadow_z_off") ? shadow_z_off : 0;

    var _sx = abs(_xscale) * scr_world_shadow_flat_x_scale() * _size;
    var _sy = max(0.02, abs(_yscale) * scr_world_shadow_flat_y_scale() * _size);

    gpu_set_zwriteenable(false);
    matrix_set(
        matrix_world,
        matrix_build(
            _world_x + scr_world_shadow_offset_x() + _off_x,
            _world_y + scr_world_shadow_offset_y() + _off_y,
            _ground_z + scr_world_shadow_z_bias() + _off_z,
            0,
            0,
            _angle + scr_world_shadow_angle_offset(),
            1,
            1,
            1
        )
    );
    draw_sprite_ext(_sprite, _image, 0, 0, _sx, _sy, 0, c_white, 1);
    matrix_set(matrix_world, matrix_build_identity());
    shader_reset();
    gpu_set_zwriteenable(true);
}

function scr_world_shadow_submit_vertex_buffer(_vb, _texture, _alpha = 1, _sprite = -1, _ground_z = 0) {
}

function scr_map3d_draw_sprite(_rot_x, _rot_y, _rot_z, _comp_x = 0, _comp_y = 0, _comp_z = 0) {
    scr_map3d_draw_sprite_asset(sprite_index, image_index, _rot_x, _rot_y, _rot_z, _comp_x, _comp_y, _comp_z, image_xscale, image_yscale, image_blend, image_alpha);
}

function scr_map3d_draw_sprite_asset(_sprite, _image, _rot_x, _rot_y, _rot_z, _comp_x = 0, _comp_y = 0, _comp_z = 0, _xscale = 1, _yscale = 1, _blend = c_white, _alpha = 1) {
    var draw_x = x;
    var draw_y = y;
    var draw_z = scr_map3d_get_z(id);

    draw_x += _comp_x;
    draw_y += _comp_y;
    draw_z += _comp_z;

    if (variable_instance_exists(id, "editor_3d_x_offset")) draw_x += editor_3d_x_offset;
    if (variable_instance_exists(id, "editor_3d_y_offset")) draw_y += editor_3d_y_offset;
    if (variable_instance_exists(id, "editor_3d_z_offset")) draw_z += editor_3d_z_offset;

    if (scr_map3d_switch_culled(draw_x, draw_y)) return;

    var _mat = matrix_build(
        draw_x,
        draw_y,
        draw_z,
        _rot_x,
        _rot_y,
        _rot_z + image_angle,
        1,
        1,
        1
    );

    scr_world_shadow_draw_flat_sprite(_sprite, _image, draw_x, draw_y, scr_world_shadow_ground_z(draw_z), _rot_z + image_angle, _xscale, _yscale, _alpha);

    matrix_set(matrix_world, _mat);

    draw_sprite_ext(
        _sprite,
        _image,
        0,
        0,
        _xscale,
        _yscale,
        0,
        _blend,
        _alpha
    );

    matrix_set(matrix_world, matrix_build_identity());
}

function scr_map3d_draw_sprite_asset_at(_sprite, _image, _x, _y, _z, _rot_x, _rot_y, _rot_z, _xscale = 1, _yscale = 1, _blend = c_white, _alpha = 1) {
    var _mat = matrix_build(
        _x,
        _y,
        _z,
        _rot_x,
        _rot_y,
        _rot_z,
        1,
        1,
        1
    );

    scr_world_shadow_draw_flat_sprite(_sprite, _image, _x, _y, scr_world_shadow_ground_z(_z), _rot_z, _xscale, _yscale, _alpha);

    matrix_set(matrix_world, _mat);

    draw_sprite_ext(
        _sprite,
        _image,
        0,
        0,
        _xscale,
        _yscale,
        0,
        _blend,
        _alpha
    );

    matrix_set(matrix_world, matrix_build_identity());
}

function scr_map3d_draw_pipe_face(_sprite, _angle, _radius, _base_z, _alpha = 1) {
    var face_x = x + lengthdir_x(_radius, _angle);
    var face_y = y + lengthdir_y(_radius, _angle);

    scr_map3d_draw_sprite_asset_at(
        _sprite,
        0,
        face_x,
        face_y,
        _base_z,
        -90,
        0,
        _angle + 90,
        image_xscale,
        image_yscale,
        image_blend,
        _alpha
    );
}

function scr_map3d_draw_pipe_part(_sprite, _offset_x, _offset_y, _part_z, _angle, _alpha = 1) {
    scr_map3d_draw_sprite_asset_at(
        _sprite,
        0,
        x + _offset_x,
        y + _offset_y,
        _part_z,
        -90,
        0,
        _angle,
        image_xscale,
        image_yscale,
        image_blend,
        _alpha
    );
}

function scr_map3d_pipe_direction(_direction) {
    var _dir = string_lower(string(_direction));

    if (_dir == "haut" || _dir == "debout" || _dir == "up") return "up";
    if (_dir == "droite" || _dir == "right") return "right";
    if (_dir == "gauche" || _dir == "left") return "left";
    if (_dir == "profondeur" || _dir == "profondeur inferieur" || _dir == "profondeur_inferieur" || _dir == "depth" || _dir == "back" || _dir == "derriere" || _dir == "bas" || _dir == "down") return "back";
    if (_dir == "front" || _dir == "devant" || _dir == "avant" || _dir == "profondeur superieur" || _dir == "profondeur_superieur") return "front";

    return "up";
}

function scr_map3d_pipe_skin(_skin) {
    return min(3, max(0, round(_skin)));
}

function scr_map3d_pipe_sprite(_part, _skin) {
    var _skin_index = scr_map3d_pipe_skin(_skin);

    if (_part == "hole") {
        if (_skin_index == 1) return r_pipe_hole_1;
        if (_skin_index == 2) return y_pipe_hole_2;
        if (_skin_index == 3) return b_pipe_hole_3;
        return g_pipe_hole;
    }

    if (_part == "top") {
        if (_skin_index == 1) return r_pipe_top_1;
        if (_skin_index == 2) return y_pipe_top_2;
        if (_skin_index == 3) return b_pipe_top_3;
        return g_pipe_top;
    }

    if (_part == "under") {
        if (_skin_index == 1) return r_pipe_under_1;
        if (_skin_index == 2) return y_pipe_under_2;
        if (_skin_index == 3) return b_pipe_under_3;
        return g_pipe_under;
    }

    if (_part == "side_gch") {
        if (_skin_index == 1) return r_pipe_side_gch_1;
        if (_skin_index == 2) return y_pipe_side_gch_2;
        if (_skin_index == 3) return b_pipe_side_gch_3;
        return g_pipe_side_gch;
    }

    if (_part == "side_drt") {
        if (_skin_index == 1) return r_pipe_side_drt_1;
        if (_skin_index == 2) return y_pipe_side_drt_2;
        if (_skin_index == 3) return b_pipe_side_drt_3;
        return g_pipe_side_drt;
    }

    if (_part == "diago1") {
        if (_skin_index == 1) return r_pipe_diago1_1;
        if (_skin_index == 2) return y_pipe_diago1_2;
        if (_skin_index == 3) return b_pipe_diago1;
        return g_pipe_diago1;
    }

    if (_part == "diago2") {
        if (_skin_index == 1) return r_pipe_diago2_1;
        if (_skin_index == 2) return y_pipe_diago2_2;
        if (_skin_index == 3) return b_pipe_diago2;
        return g_pipe_diago2;
    }

    if (_part == "diago3") {
        if (_skin_index == 1) return r_pipe_diago3_1;
        if (_skin_index == 2) return y_pipe_diago3_2;
        if (_skin_index == 3) return b_pipe_diago3;
        return g_pipe_diago3;
    }

    if (_part == "diago4") {
        if (_skin_index == 1) return r_pipe_diago4_1;
        if (_skin_index == 2) return y_pipe_diago4_2;
        if (_skin_index == 3) return b_pipe_diago4;
        return g_pipe_diago4;
    }

    return g_pipe_hole;
}

function scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _local_x, _local_y, _local_z) {
    var _dir = scr_map3d_pipe_direction(_direction);
    var _world_x = _local_x;
    var _world_y = _local_y;
    var _world_z = _local_z;

    if (_dir == "right") {
        _world_x = _local_z;
        _world_y = _local_y;
        _world_z = -_local_x;
    } else if (_dir == "left") {
        _world_x = -_local_z;
        _world_y = _local_y;
        _world_z = _local_x;
    } else if (_dir == "back") {
        _world_x = _local_x;
        _world_y = _local_z;
        _world_z = _local_y;
    } else if (_dir == "front") {
        _world_x = _local_x;
        _world_y = -_local_z;
        _world_z = _local_y;
    }

    return [_base_x + _world_x, _base_y + _world_y, _base_z + _world_z];
}

function scr_map3d_vertex_pipe_point(_vb, _point, _colour, _alpha, _u, _v) {
    vertex_position_3d(_vb, _point[0], _point[1], _point[2]);
    vertex_colour(_vb, _colour, _alpha);
    vertex_texcoord(_vb, _u, _v);
}

function scr_map3d_vertex_pipe_quad(_vb, _p0, _p1, _p2, _p3, _colour, _alpha, _u0, _v0, _u1, _v1) {
    scr_map3d_vertex_pipe_point(_vb, _p0, _colour, _alpha, _u0, _v0);
    scr_map3d_vertex_pipe_point(_vb, _p1, _colour, _alpha, _u1, _v0);
    scr_map3d_vertex_pipe_point(_vb, _p2, _colour, _alpha, _u1, _v1);
    scr_map3d_vertex_pipe_point(_vb, _p0, _colour, _alpha, _u0, _v0);
    scr_map3d_vertex_pipe_point(_vb, _p2, _colour, _alpha, _u1, _v1);
    scr_map3d_vertex_pipe_point(_vb, _p3, _colour, _alpha, _u0, _v1);
}

function scr_map3d_pipe_submit_side(_sprite, _direction, _base_x, _base_y, _base_z, _radius, _length, _angle, _xscale = 1, _yscale = 1, _colour = c_white, _alpha = 1, _frame = 0) {
    scr_map3d_pipe_submit_tilted_side(_sprite, _direction, _base_x, _base_y, _base_z, _radius, _length, _angle, _xscale, _yscale, _colour, _alpha, 0, _frame);
}

function scr_map3d_pipe_submit_tilted_side(_sprite, _direction, _base_x, _base_y, _base_z, _radius, _length, _angle, _xscale = 1, _yscale = 1, _colour = c_white, _alpha = 1, _z_tilt = 0, _frame = 0) {
    if (scr_map3d_switch_culled(_base_x, _base_y)) return;

    if (!variable_global_exists("map3d_textured_vertex_format")) {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        global.map3d_textured_vertex_format = vertex_format_end();
    }

    var _uv = sprite_get_uvs(_sprite, _frame);
    var _half_width = sprite_get_width(_sprite) * abs(_xscale) * 0.5;
    var _side_length = max(0, _length * abs(_yscale));
    var _center_x = lengthdir_x(_radius, _angle);
    var _center_y = lengthdir_y(_radius, _angle);
    var _tangent_x = lengthdir_x(1, _angle + 90);
    var _tangent_y = lengthdir_y(1, _angle + 90);

    var _tilt_factor = clamp(_z_tilt / 90, -1, 1);
    var _top_radius = _radius * (1 + _tilt_factor);
    var _bot_radius = _radius * (1 - _tilt_factor);
    var _ct_x = lengthdir_x(_top_radius, _angle);
    var _ct_y = lengthdir_y(_top_radius, _angle);
    var _cb_x = lengthdir_x(_bot_radius, _angle);
    var _cb_y = lengthdir_y(_bot_radius, _angle);

    var _p0 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _ct_x - _tangent_x * _half_width, _ct_y - _tangent_y * _half_width, 0);
    var _p1 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _ct_x + _tangent_x * _half_width, _ct_y + _tangent_y * _half_width, 0);
    var _p2 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _cb_x + _tangent_x * _half_width, _cb_y + _tangent_y * _half_width, _side_length);
    var _p3 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _cb_x - _tangent_x * _half_width, _cb_y - _tangent_y * _half_width, _side_length);

    var _vb = vertex_create_buffer();
    vertex_begin(_vb, global.map3d_textured_vertex_format);
    scr_map3d_vertex_pipe_quad(_vb, _p0, _p1, _p2, _p3, _colour, _alpha, _uv[0], _uv[1], _uv[2], _uv[3]);
    vertex_end(_vb);

    scr_world_shadow_submit_vertex_buffer(_vb, sprite_get_texture(_sprite, _frame), _alpha, _sprite, _base_z);

    matrix_set(matrix_world, matrix_build_identity());
    vertex_submit(_vb, pr_trianglelist, sprite_get_texture(_sprite, _frame));
    vertex_delete_buffer(_vb);
}

function scr_map3d_pipe_submit_colored_triangle(_direction, _base_x, _base_y, _base_z, _radius, _length, _angle, _half_width, _colour, _alpha, _z_tilt = 0, _flip = false) {
    if (scr_map3d_switch_culled(_base_x, _base_y)) return;

    if (!variable_global_exists("map3d_colored_vf")) {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_colour();
        global.map3d_colored_vf = vertex_format_end();
    }

    var _side_length = max(0, _length);
    var _center_x = lengthdir_x(_radius, _angle);
    var _center_y = lengthdir_y(_radius, _angle);
    var _tangent_x = lengthdir_x(1, _angle + 90);
    var _tangent_y = lengthdir_y(1, _angle + 90);

    var _tilt_offset = sin(degtorad(_z_tilt)) * _side_length;
    var _tilt_dx = lengthdir_x(_tilt_offset, _angle);
    var _tilt_dy = lengthdir_y(_tilt_offset, _angle);
    var _cx_top = _center_x + _tilt_dx;
    var _cy_top = _center_y + _tilt_dy;
    var _cx_bot = _center_x - _tilt_dx;
    var _cy_bot = _center_y - _tilt_dy;

    var _p0, _p1, _p2;
    if (!_flip) {
        _p0 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _cx_top, _cy_top, 0);
        _p1 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _cx_bot + _tangent_x * _half_width, _cy_bot + _tangent_y * _half_width, _side_length);
        _p2 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _cx_bot - _tangent_x * _half_width, _cy_bot - _tangent_y * _half_width, _side_length);
    } else {
        _p0 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _cx_top + _tangent_x * _half_width, _cy_top + _tangent_y * _half_width, 0);
        _p1 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _cx_bot, _cy_bot, _side_length);
        _p2 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, _cx_top - _tangent_x * _half_width, _cy_top - _tangent_y * _half_width, 0);
    }

    var _vb = vertex_create_buffer();
    vertex_begin(_vb, global.map3d_colored_vf);
    vertex_position_3d(_vb, _p0[0], _p0[1], _p0[2]);
    vertex_colour(_vb, _colour, _alpha);
    vertex_position_3d(_vb, _p1[0], _p1[1], _p1[2]);
    vertex_colour(_vb, _colour, _alpha);
    vertex_position_3d(_vb, _p2[0], _p2[1], _p2[2]);
    vertex_colour(_vb, _colour, _alpha);
    vertex_end(_vb);

    matrix_set(matrix_world, matrix_build_identity());
    vertex_submit(_vb, pr_trianglelist, sprite_get_texture(roof_wall_top, 0));
    vertex_delete_buffer(_vb);
}

function scr_map3d_pipe_submit_cap(_sprite, _direction, _base_x, _base_y, _base_z, _length, _xscale = 1, _yscale = 1, _colour = c_white, _alpha = 1, _frame = 0) {
    if (scr_map3d_switch_culled(_base_x, _base_y)) return;

    if (!variable_global_exists("map3d_textured_vertex_format")) {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        global.map3d_textured_vertex_format = vertex_format_end();
    }

    var _uv = sprite_get_uvs(_sprite, _frame);
    var _half_width = sprite_get_width(_sprite) * abs(_xscale) * 0.5;
    var _half_height = sprite_get_height(_sprite) * abs(_yscale) * 0.5;
    var _cap_z = 0;

    var _p0 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, -_half_width, -_half_height, _cap_z);
    var _p1 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z,  _half_width, -_half_height, _cap_z);
    var _p2 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z,  _half_width,  _half_height, _cap_z);
    var _p3 = scr_map3d_pipe_local_point(_direction, _base_x, _base_y, _base_z, -_half_width,  _half_height, _cap_z);

    var _vb = vertex_create_buffer();
    vertex_begin(_vb, global.map3d_textured_vertex_format);
    scr_map3d_vertex_pipe_quad(_vb, _p0, _p1, _p2, _p3, _colour, _alpha, _uv[0], _uv[1], _uv[2], _uv[3]);
    vertex_end(_vb);

    scr_world_shadow_submit_vertex_buffer(_vb, sprite_get_texture(_sprite, _frame), _alpha, _sprite, _base_z);

    matrix_set(matrix_world, matrix_build_identity());
    vertex_submit(_vb, pr_trianglelist, sprite_get_texture(_sprite, _frame));
    vertex_delete_buffer(_vb);
}

function scr_map3d_submit_cube(_sprite, _base_x, _base_y, _base_z, _width, _depth, _height, _colour = c_white, _alpha = 1) {
    if (scr_map3d_switch_culled(_base_x, _base_y)) return;

    if (!variable_global_exists("map3d_textured_vertex_format")) {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        global.map3d_textured_vertex_format = vertex_format_end();
    }

    var _uv = sprite_get_uvs(_sprite, 0);
    var _hw = max(0, _width * 0.5);
    var _hd = max(0, _depth * 0.5);
    var _hh = max(0, _height);

    var _tl0 = [_base_x - _hw, _base_y - _hd, _base_z];
    var _tl1 = [_base_x + _hw, _base_y - _hd, _base_z];
    var _tl2 = [_base_x + _hw, _base_y + _hd, _base_z];
    var _tl3 = [_base_x - _hw, _base_y + _hd, _base_z];

    var _bl0 = [_base_x - _hw, _base_y - _hd, _base_z + _hh];
    var _bl1 = [_base_x + _hw, _base_y - _hd, _base_z + _hh];
    var _bl2 = [_base_x + _hw, _base_y + _hd, _base_z + _hh];
    var _bl3 = [_base_x - _hw, _base_y + _hd, _base_z + _hh];

    var _vb = vertex_create_buffer();
    vertex_begin(_vb, global.map3d_textured_vertex_format);

    scr_map3d_vertex_pipe_quad(_vb, _tl0, _tl1, _tl2, _tl3, _colour, _alpha, _uv[0], _uv[1], _uv[2], _uv[3]);
    scr_map3d_vertex_pipe_quad(_vb, _bl1, _bl0, _bl3, _bl2, _colour, _alpha, _uv[0], _uv[1], _uv[2], _uv[3]);
    scr_map3d_vertex_pipe_quad(_vb, _tl1, _tl0, _bl0, _bl1, _colour, _alpha, _uv[0], _uv[1], _uv[2], _uv[3]);
    scr_map3d_vertex_pipe_quad(_vb, _tl3, _tl2, _bl2, _bl3, _colour, _alpha, _uv[0], _uv[1], _uv[2], _uv[3]);
    scr_map3d_vertex_pipe_quad(_vb, _tl0, _tl3, _bl3, _bl0, _colour, _alpha, _uv[0], _uv[1], _uv[2], _uv[3]);
    scr_map3d_vertex_pipe_quad(_vb, _tl2, _tl1, _bl1, _bl2, _colour, _alpha, _uv[0], _uv[1], _uv[2], _uv[3]);

    vertex_end(_vb);

    scr_world_shadow_submit_vertex_buffer(_vb, sprite_get_texture(_sprite, 0), _alpha, _sprite, _base_z);

    matrix_set(matrix_world, matrix_build_identity());
    vertex_submit(_vb, pr_trianglelist, sprite_get_texture(_sprite, 0));
    vertex_delete_buffer(_vb);
}

function scr_map3d_submit_cube_faces(_side_sprite, _cap_sprite, _base_x, _base_y, _base_z, _width, _depth, _height, _colour = c_white, _alpha = 1, _side_frame = 0, _cap_frame = 0) {
    if (scr_map3d_switch_culled(_base_x, _base_y)) return;
    if (!sprite_exists(_side_sprite) || !sprite_exists(_cap_sprite)) return;

    if (!variable_global_exists("map3d_textured_vertex_format")) {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        global.map3d_textured_vertex_format = vertex_format_end();
    }

    var _side_count = max(1, sprite_get_number(_side_sprite));
    var _cap_count = max(1, sprite_get_number(_cap_sprite));
    _side_frame = ((_side_frame mod _side_count) + _side_count) mod _side_count;
    _cap_frame = ((_cap_frame mod _cap_count) + _cap_count) mod _cap_count;

    var _side_uv = sprite_get_uvs(_side_sprite, _side_frame);
    var _cap_uv = sprite_get_uvs(_cap_sprite, _cap_frame);
    var _hw = max(0, _width * 0.5);
    var _hd = max(0, _depth * 0.5);
    var _hh = max(0, _height);

    var _tl0 = [_base_x - _hw, _base_y - _hd, _base_z];
    var _tl1 = [_base_x + _hw, _base_y - _hd, _base_z];
    var _tl2 = [_base_x + _hw, _base_y + _hd, _base_z];
    var _tl3 = [_base_x - _hw, _base_y + _hd, _base_z];

    var _bl0 = [_base_x - _hw, _base_y - _hd, _base_z + _hh];
    var _bl1 = [_base_x + _hw, _base_y - _hd, _base_z + _hh];
    var _bl2 = [_base_x + _hw, _base_y + _hd, _base_z + _hh];
    var _bl3 = [_base_x - _hw, _base_y + _hd, _base_z + _hh];

    var _cap_vb = vertex_create_buffer();
    vertex_begin(_cap_vb, global.map3d_textured_vertex_format);
    scr_map3d_vertex_pipe_quad(_cap_vb, _tl0, _tl1, _tl2, _tl3, _colour, _alpha, _cap_uv[0], _cap_uv[1], _cap_uv[2], _cap_uv[3]);
    scr_map3d_vertex_pipe_quad(_cap_vb, _bl1, _bl0, _bl3, _bl2, _colour, _alpha, _cap_uv[0], _cap_uv[1], _cap_uv[2], _cap_uv[3]);
    vertex_end(_cap_vb);

    matrix_set(matrix_world, matrix_build_identity());
    vertex_submit(_cap_vb, pr_trianglelist, sprite_get_texture(_cap_sprite, _cap_frame));
    vertex_delete_buffer(_cap_vb);

    var _side_vb = vertex_create_buffer();
    vertex_begin(_side_vb, global.map3d_textured_vertex_format);
    scr_map3d_vertex_pipe_quad(_side_vb, _tl1, _tl0, _bl0, _bl1, _colour, _alpha, _side_uv[0], _side_uv[1], _side_uv[2], _side_uv[3]);
    scr_map3d_vertex_pipe_quad(_side_vb, _tl3, _tl2, _bl2, _bl3, _colour, _alpha, _side_uv[0], _side_uv[1], _side_uv[2], _side_uv[3]);
    scr_map3d_vertex_pipe_quad(_side_vb, _tl0, _tl3, _bl3, _bl0, _colour, _alpha, _side_uv[0], _side_uv[1], _side_uv[2], _side_uv[3]);
    scr_map3d_vertex_pipe_quad(_side_vb, _tl2, _tl1, _bl1, _bl2, _colour, _alpha, _side_uv[0], _side_uv[1], _side_uv[2], _side_uv[3]);
    vertex_end(_side_vb);

    matrix_set(matrix_world, matrix_build_identity());
    vertex_submit(_side_vb, pr_trianglelist, sprite_get_texture(_side_sprite, _side_frame));
    vertex_delete_buffer(_side_vb);
}

function scr_world_floor_ground_z(_floor, _z_offset = 200) {
    if (_floor != noone && variable_instance_exists(_floor, "height_ground_z")) {
        return _floor.height_ground_z + _z_offset;
    }

    return 499;
}

function scr_world_floor_active_for_z(_floor, _player_z) {
    if (_floor == noone) return false;
    if (!variable_instance_exists(_floor, "floor_collision_mode")) return true;
    if (_floor.floor_collision_mode != 1) return true;

    var _z_bas = variable_instance_exists(_floor, "z_bas") ? _floor.z_bas : 1000000;
    var _z_haut = variable_instance_exists(_floor, "z_haut") ? _floor.z_haut : -1000000;
    var _min_z = min(_z_bas, _z_haut);
    var _max_z = max(_z_bas, _z_haut);

    return _player_z >= _min_z && _player_z <= _max_z;
}

function scr_world_floor_blocks_player_at(_player, _check_x, _check_y) {
    if (_player == noone) return false;
    if (!variable_instance_exists(_player, "z")) return false;
    if (!variable_instance_exists(_player, "ground_z")) return false;
    if (variable_instance_exists(_player, "floor_height_step_ready") && !_player.floor_height_step_ready) return false;

    var _margin = variable_instance_exists(_player, "floor_height_step_margin") ? _player.floor_height_step_margin : 2;
    var _z_offset = variable_instance_exists(_player, "floor_to_player_z") ? _player.floor_to_player_z : 200;
    var _dx = _check_x - _player.x;
    var _dy = _check_y - _player.y;
    var _blocked = false;
    var _floor_list = ds_list_create();
    var _floor_count = collision_rectangle_list(
        _player.bbox_left + _dx,
        _player.bbox_top + _dy,
        _player.bbox_right + _dx,
        _player.bbox_bottom + _dy,
        floor_height,
        false,
        true,
        _floor_list,
        false
    );

    for (var _i = 0; _i < _floor_count; _i++) {
        var _floor = _floor_list[| _i];

        if (_floor == noone) continue;
        if (_floor.object_index == oPlat_3d) continue;
        if (!variable_instance_exists(_floor, "height_ground_z")) continue;
        if (!scr_world_floor_active_for_z(_floor, _player.z)) continue;

        var _target_ground_z = scr_world_floor_ground_z(_floor, _z_offset);

        if (_target_ground_z < _player.ground_z - _margin && _player.z > _target_ground_z + _margin) {
            _blocked = true;
            break;
        }
    }

    ds_list_destroy(_floor_list);
    return _blocked;
}

function scr_perspective_block_visual_offset(_wx, _wy, _wz, _target_z) {
    if (!instance_exists(obj_camera)) return { x: 0, y: 0 };

    var _cam_x = obj_camera.from_x;
    var _cam_y = obj_camera.from_y + obj_camera.cam_distance_xy;
    var _cam_z = obj_camera.from_z + obj_camera.cam_distance_z;

    var _dz = _wz - _cam_z;
    if (abs(_dz) < 0.01) return { x: 0, y: 0 };

    var _t = (_target_z - _cam_z) / _dz;
    var _ground_x = _cam_x + _t * (_wx - _cam_x);
    var _ground_y = _cam_y + _t * (_wy - _cam_y);

    return {
        x: _ground_x - _wx,
        y: _ground_y - _wy
    };
}

function scr_world_qblock_blocks_player_at(_player, _check_x, _check_y) {
    if (_player == noone) return false;
    if (!variable_instance_exists(_player, "z")) return false;

    var _player_z_height = 20;
    var _player_z = _player.z;
    var _pz_min = _player_z - _player_z_height;
    var _pz_max = _player_z;

    var _dx = _check_x - _player.x;
    var _dy = _check_y - _player.y;
    var _player_left = _player.bbox_left + _dx;
    var _player_right = _player.bbox_right + _dx;
    var _player_top = _player.bbox_top + _dy;
    var _player_bottom = _player.bbox_bottom + _dy;
    var _count = instance_number(oQblock_map_3d);

    for (var _i = 0; _i < _count; _i++) {
        var _block = instance_find(oQblock_map_3d, _i);
        if (_block == noone) continue;

        var _size = variable_instance_exists(_block, "cube_size") ? _block.cube_size : 24;
        var _half_w = _size * 0.5;
        var _half_d = _size * 0.5;
        var _bx = variable_instance_exists(_block, "cube_draw_x") ? _block.cube_draw_x : _block.x;
        var _by = variable_instance_exists(_block, "cube_draw_y") ? _block.cube_draw_y : _block.y;
        var _bz = variable_instance_exists(_block, "cube_draw_z") ? _block.cube_draw_z : _block.z;

        var _block_left = _bx - _half_w;
        var _block_right = _bx + _half_w;
        var _block_top = _by - _half_d;
        var _block_bottom = _by + _half_d;

        if (_player_right <= _block_left || _player_left >= _block_right) continue;
        if (_player_bottom <= _block_top || _player_top >= _block_bottom) continue;

        var _cz_min = _bz;
        var _cz_max = _bz + _size;
        if (_pz_max <= _cz_min || _pz_min >= _cz_max) continue;

        return true;
    }

    return false;
}

function scr_world_qblock_try_hit_from_actor(_actor) {
    if (_actor == noone) return false;
    if (!variable_instance_exists(_actor, "z") || !variable_instance_exists(_actor, "zspd")) return false;
    if (variable_instance_exists(_actor, "on_ground_z") && _actor.on_ground_z) return false;

    var _prev_z = _actor.z - _actor.zspd;
    if (_prev_z <= _actor.z) return false;

    var _actor_z_height = 20;
    var _count = instance_number(oQblock_map_3d);

    for (var _i = 0; _i < _count; _i++) {
        var _block = instance_find(oQblock_map_3d, _i);
        if (_block == noone) continue;

        var _size = variable_instance_exists(_block, "cube_size") ? _block.cube_size : 24;
        var _half_w = _size * 0.5;
        var _half_d = _size * 0.5;
        var _bx = variable_instance_exists(_block, "cube_draw_x") ? _block.cube_draw_x : _block.x;
        var _by = variable_instance_exists(_block, "cube_draw_y") ? _block.cube_draw_y : _block.y;
        var _bz = variable_instance_exists(_block, "cube_draw_z") ? _block.cube_draw_z : _block.z;

        var _block_left = _bx - _half_w;
        var _block_right = _bx + _half_w;
        var _block_top = _by - _half_d;
        var _block_bottom = _by + _half_d;

        if (_actor.bbox_right <= _block_left || _actor.bbox_left >= _block_right) continue;
        if (_actor.bbox_bottom <= _block_top || _actor.bbox_top >= _block_bottom) continue;

        var _block_bottom_z = _bz + _size - 10;
        var _prev_head = _prev_z - _actor_z_height;
        var _curr_head = _actor.z - _actor_z_height;
        var _margin = 18;
        if (_prev_head + _margin < _block_bottom_z || _curr_head - _margin > _block_bottom_z) continue;

        var _first_hit = !_block.qblock_used;

        _block.qblock_used = true;
        _block.qblock_bump_timer = variable_instance_exists(_block, "qblock_bump_duration") ? _block.qblock_bump_duration : 10;
        _block.sprite_index = Q_block_dead_map;
        _block.image_index = 0;
        _block.image_speed = 0;
        _actor.zspd = max(_actor.zspd, 1.4);
        _actor.world_hit_anim_timer = 18;

        if (_first_hit) {
            var _coin = instance_create_depth(_bx, _by, 0, oCoin_3d);
            if (_coin != noone) {
                _coin.z = _bz;
            }

            global.coins += 1;
            audio_play_sound(coin_sound, 2, false);
        }

        return true;
    }

    return false;
}

function scr_world_floor_nearest(_px, _py) {
    var _nearest = noone;
    var _nearest_dist = 1000000000;
    var _floor_count = instance_number(floor_height);

    for (var _i = 0; _i < _floor_count; _i++) {
        var _floor = instance_find(floor_height, _i);

        if (_floor == noone) continue;
        if (_floor.object_index == oPlat_3d) continue;
        if (!variable_instance_exists(_floor, "height_ground_z")) continue;

        var _cx = min(max(_px, _floor.bbox_left), _floor.bbox_right);
        var _cy = min(max(_py, _floor.bbox_top), _floor.bbox_bottom);
        var _dist = point_distance(_px, _py, _cx, _cy);

        if (_dist < _nearest_dist) {
            _nearest_dist = _dist;
            _nearest = _floor;
        }
    }

    return _nearest;
}

function scr_world_floor_snap_player_to(_player, _floor, _z_offset = 200) {
    if (_player == noone || _floor == noone) return false;
    if (!variable_instance_exists(_floor, "height_ground_z")) return false;

    var _half_w = max(0, (_player.bbox_right - _player.bbox_left) * 0.5);
    var _half_h = max(0, (_player.bbox_bottom - _player.bbox_top) * 0.5);
    var _left = _floor.bbox_left + _half_w;
    var _right = _floor.bbox_right - _half_w;
    var _top = _floor.bbox_top + _half_h;
    var _bottom = _floor.bbox_bottom - _half_h;

    if (_left <= _right) {
        _player.x = min(max(_player.x, _left), _right);
    } else {
        _player.x = (_floor.bbox_left + _floor.bbox_right) * 0.5;
    }

    if (_top <= _bottom) {
        _player.y = min(max(_player.y, _top), _bottom);
    } else {
        _player.y = (_floor.bbox_top + _floor.bbox_bottom) * 0.5;
    }

    var _ground_z = scr_world_floor_ground_z(_floor, _z_offset);
    _player.ground_z = _ground_z;
    _player.z = _ground_z;
    _player.zspd = 0;
    _player.on_ground_z = true;
    _player.floor_height_step_ready = true;
    _player.standing_z_platform = noone;
    _player.jump_cooldown = 6;
    _player.xspd = 0;
    _player.yspd = 0;
    global.height_player_z = _ground_z;

    return true;
}

function scr_balance_plat_actor_on_top(_actor, _platform, _snap = 6) {
    if (_actor == noone || _platform == noone) return false;
    if (!instance_exists(_actor) || !instance_exists(_platform)) return false;
    if (scr_balance_plat_has_floor_between(_actor, _platform)) return false;

    if (variable_instance_exists(_actor, "yspd") && _actor.yspd < -0.5) {
        return false;
    }

    var _is_grounded = variable_instance_exists(_actor, "on_ground") && _actor.on_ground;
    var _is_riding = variable_instance_exists(_actor, "balance_plat_rider") && _actor.balance_plat_rider == _platform;
    if (!_is_grounded && !_is_riding) return false;

    var _overlaps_x = _actor.bbox_right > _platform.bbox_left && _actor.bbox_left < _platform.bbox_right;
    var _top_snap = min(_snap, 4);
    var _bottom_snap = min(_snap, 6);
    var _feet_near_top = _actor.bbox_bottom >= _platform.bbox_top - _top_snap && _actor.bbox_bottom <= _platform.bbox_top + _bottom_snap;

    return _overlaps_x && _feet_near_top;
}

function scr_balance_plat_has_floor_between(_actor, _platform) {
    if (_actor == noone || _platform == noone) return false;
    if (!instance_exists(_actor) || !instance_exists(_platform)) return false;
    if (_platform.object_index != oBalance_plat_collision) return false;

    var _actor_feet = _actor.bbox_bottom;
    var _platform_top = _platform.bbox_top;

    if (_platform_top < _actor_feet - 1) return false;

    return !is_undefined(scr_balance_plat_find_floor_top(_actor, _actor_feet - 1, max(_platform_top, _actor_feet) + 1, _platform));
}

function scr_balance_plat_find_floor_top(_actor, _prev_bottom, _next_bottom, _ignore_platform) {
    if (_actor == noone || !instance_exists(_actor)) return undefined;
    if (_next_bottom <= _prev_bottom) return undefined;

    var _left = _actor.bbox_left;
    var _right = _actor.bbox_right;
    var _check_top = _prev_bottom - 1;
    var _check_bottom = _next_bottom + 1;
    var _best_top = undefined;
    var _solid_objects = [oWall, Brick_block, oGeyser, Brick_block_piece, oQblock, oSemiSolid, oSlope, oSlope_l, oSlope_r];

    for (var _obj_i = 0; _obj_i < array_length(_solid_objects); _obj_i++) {
        var _list = ds_list_create();
        var _count = collision_rectangle_list(
            _left,
            _check_top,
            _right,
            _check_bottom,
            _solid_objects[_obj_i],
            false,
            true,
            _list,
            false
        );

        for (var _i = 0; _i < _count; _i++) {
            var _floor = _list[| _i];

            if (_floor == noone) continue;
            if (_floor == _ignore_platform) continue;
            if (_floor.object_index == oBalance_plat_collision) continue;
            if (_floor.bbox_right <= _left || _floor.bbox_left >= _right) continue;

            var _floor_top = _floor.bbox_top;
            if (_floor_top < _prev_bottom - 1 || _floor_top > _next_bottom + 1) continue;

            if (is_undefined(_best_top) || _floor_top < _best_top) {
                _best_top = _floor_top;
            }
        }

        ds_list_destroy(_list);
    }

    return _best_top;
}

function scr_balance_plat_carry_actor(_actor, _platform, _prev_left, _prev_top, _prev_right, _prev_bottom, _delta_y, _snap = 6) {
    if (_actor == noone || _platform == noone) return false;
    if (!instance_exists(_actor) || !instance_exists(_platform)) return false;
    if (_delta_y == 0) return false;
    if (scr_balance_plat_has_floor_between(_actor, _platform)) {
        if (variable_instance_exists(_actor, "balance_plat_rider") && _actor.balance_plat_rider == _platform) {
            _actor.balance_plat_rider = noone;
        }

        return false;
    }

    if (variable_instance_exists(_actor, "yspd") && _actor.yspd < -0.5) {
        return false;
    }

    var _is_grounded = variable_instance_exists(_actor, "on_ground") && _actor.on_ground;
    var _is_riding = variable_instance_exists(_actor, "balance_plat_rider") && _actor.balance_plat_rider == _platform;
    if (!_is_grounded && !_is_riding) return false;

    var _carry_snap = max(4, abs(_delta_y) + 2);
    var _overlaps_prev_x = _actor.bbox_right > _prev_left && _actor.bbox_left < _prev_right;
    var _was_on_top = _overlaps_prev_x && _actor.bbox_bottom >= _prev_top - _carry_snap && _actor.bbox_bottom <= _prev_top + min(_snap, 4);

    if (!_was_on_top) return false;

    var _prev_actor_bottom = _actor.bbox_bottom;
    _actor.y += _delta_y;

    var _feet_offset = _actor.bbox_bottom - _actor.y;
    _actor.y = _platform.bbox_top - _feet_offset;

    if (_delta_y > 0) {
        var _floor_top = scr_balance_plat_find_floor_top(_actor, _prev_actor_bottom, _actor.bbox_bottom, _platform);

        if (!is_undefined(_floor_top)) {
            _actor.y = _floor_top - _feet_offset;

            if (variable_instance_exists(_actor, "on_ground")) _actor.on_ground = true;
            if (variable_instance_exists(_actor, "canJump")) _actor.canJump = max(_actor.canJump, 2);
            if (variable_instance_exists(_actor, "yspd") && _actor.yspd > 0) _actor.yspd = 0;
            if (variable_instance_exists(_actor, "wanted_yspd") && _actor.wanted_yspd > 0) _actor.wanted_yspd = 0;
            if (variable_instance_exists(_actor, "geyser_support_timer")) _actor.geyser_support_timer = max(_actor.geyser_support_timer, 2);
            if (variable_instance_exists(_actor, "balance_plat_rider")) _actor.balance_plat_rider = noone;

            if (_actor.object_index == oPlayer) {
                global.on_ground = true;
            }

            return true;
        }
    }

    if (_delta_y < 0) {
        var _push_limit = max(8, abs(_delta_y) + 8);

        while (
            _actor.bbox_right > _platform.bbox_left &&
            _actor.bbox_left < _platform.bbox_right &&
            _actor.bbox_bottom > _platform.bbox_top &&
            _actor.bbox_top < _platform.bbox_bottom &&
            _push_limit > 0
        ) {
            _actor.y -= 1;
            _push_limit--;
        }
    }

    if (variable_instance_exists(_actor, "on_ground")) _actor.on_ground = true;
    if (variable_instance_exists(_actor, "canJump")) _actor.canJump = max(_actor.canJump, 2);
    if (variable_instance_exists(_actor, "yspd") && _actor.yspd > 0) _actor.yspd = 0;
    if (variable_instance_exists(_actor, "wanted_yspd") && _actor.wanted_yspd > 0) _actor.wanted_yspd = 0;
    if (variable_instance_exists(_actor, "geyser_support_timer")) _actor.geyser_support_timer = max(_actor.geyser_support_timer, 2);
    _actor.balance_plat_rider = _platform;

    if (_actor.object_index == oPlayer) {
        global.on_ground = true;
    }

    return true;
}

function scr_balance_plat_floor_pin_offset(_actor, _platform, _neutral_y, _offset_sign, _max_drop, _snap = 6) {
    if (_actor == noone || _platform == noone) return undefined;
    if (!instance_exists(_actor) || !instance_exists(_platform)) return undefined;
    if (!variable_instance_exists(_actor, "on_ground") || !_actor.on_ground) return undefined;
    if (variable_instance_exists(_actor, "yspd") && _actor.yspd < -0.5) return undefined;
    if (!scr_balance_plat_has_floor_between(_actor, _platform)) return undefined;

    var _overlaps_x = _actor.bbox_right > _platform.bbox_left && _actor.bbox_left < _platform.bbox_right;
    if (!_overlaps_x) return undefined;

    var _pin_snap = max(_snap, 8);
    if (_platform.bbox_top > _actor.bbox_bottom + _pin_snap) return undefined;

    var _top_offset = _platform.bbox_top - _platform.y;
    var _desired_y = _actor.bbox_bottom - _top_offset;
    var _desired_offset = (_offset_sign == 1) ? _desired_y - _neutral_y : _neutral_y - _desired_y;

    return clamp(_desired_offset, -_max_drop, _max_drop);
}

function scr_balance_plat_actor_on_real_floor(_actor, _ignore_platform) {
    if (_actor == noone || !instance_exists(_actor)) return false;

    var _solid_objects = [oWall, Brick_block, oGeyser, Brick_block_piece, oQblock, oSemiSolid, oSlope, oSlope_l, oSlope_r];

    for (var _obj_i = 0; _obj_i < array_length(_solid_objects); _obj_i++) {
        var _list = ds_list_create();
        var _count = collision_rectangle_list(
            _actor.bbox_left,
            _actor.bbox_bottom,
            _actor.bbox_right,
            _actor.bbox_bottom + 2,
            _solid_objects[_obj_i],
            false,
            true,
            _list,
            false
        );

        for (var _i = 0; _i < _count; _i++) {
            var _floor = _list[| _i];

            if (_floor == noone) continue;
            if (_floor == _ignore_platform) continue;
            if (_floor.object_index == oBalance_plat_collision) continue;

            ds_list_destroy(_list);
            return true;
        }

        ds_list_destroy(_list);
    }

    return false;
}

function scr_balance_plat_actor_ground_locks_platform(_actor, _platform, _snap = 6) {
    if (_actor == noone || _platform == noone) return false;
    if (!instance_exists(_actor) || !instance_exists(_platform)) return false;
    if (!variable_instance_exists(_actor, "on_ground") || !_actor.on_ground) return false;
    if (variable_instance_exists(_actor, "yspd") && _actor.yspd < -0.5) return false;
    if (!scr_balance_plat_actor_on_real_floor(_actor, _platform)) return false;

    var _overlaps_x = _actor.bbox_right > _platform.bbox_left && _actor.bbox_left < _platform.bbox_right;
    var _touches_y = _actor.bbox_bottom >= _platform.bbox_top - _snap && _actor.bbox_top <= _platform.bbox_bottom + _snap;

    return _overlaps_x && _touches_y;
}

function scr_player_health_init_globals(_hp = 3, _hpmax = 3) {
    if (!variable_global_exists("player_hpmax")) global.player_hpmax = _hpmax;
    if (!variable_global_exists("player_hp")) global.player_hp = clamp(_hp, 0, global.player_hpmax);
    if (!variable_global_exists("player_dead")) global.player_dead = false;
    if (!variable_global_exists("player_hurt_freeze_timer")) global.player_hurt_freeze_timer = 0;
    if (!variable_global_exists("player_hurt_freeze_frames")) global.player_hurt_freeze_frames = max(1, round(room_speed * 0.7));
    if (!variable_global_exists("player_death_pending")) global.player_death_pending = false;
    if (!variable_global_exists("player_death_timer")) global.player_death_timer = 0;
    if (!variable_global_exists("player_death_life_lost")) global.player_death_life_lost = false;
    if (!variable_global_exists("player_death_transition_delay")) global.player_death_transition_delay = 0;
    if (!variable_global_exists("player_death_restart_delay")) global.player_death_restart_delay = max(1, round(room_speed * 5));
    if (!variable_global_exists("player_death_transition_active")) global.player_death_transition_active = false;
    if (!variable_global_exists("player_death_transition_image")) global.player_death_transition_image = 0;
    if (!variable_global_exists("player_death_transition_speed")) global.player_death_transition_speed = 0.45;
    if (!variable_global_exists("life_bar_shake_timer")) global.life_bar_shake_timer = 0;
    if (!variable_global_exists("life_bar_shake_power")) global.life_bar_shake_power = 0;
    if (!variable_global_exists("player_damage_backdrop_alpha")) global.player_damage_backdrop_alpha = 0.35;
}

function scr_player_health_actor_valid(_actor) {
    return _actor != noone && instance_exists(_actor);
}

function scr_player_health_actor_sprite(_actor, _damage_sprite) {
    if (_actor.object_index == oDonkey_kong) {
        return _damage_sprite ? donkeykong_damage : donkeykong_death;
    }

    return _damage_sprite ? mario_damage : mario_death;
}

function scr_player_health_apply_hp(_actor, _hp) {
    if (!scr_player_health_actor_valid(_actor)) return;
    if (!variable_instance_exists(_actor, "hp")) return;

    _actor.hp = _hp;
    _actor.hp_old = _hp;

    if (variable_instance_exists(_actor, "hpmax")) {
        _actor.hpmax = max(_actor.hpmax, global.player_hpmax);
    }
}

function scr_player_health_sync_team(_hp) {
    scr_player_health_init_globals(_hp, 3);

    _hp = clamp(_hp, 0, global.player_hpmax);
    global.player_hp = _hp;

    scr_player_health_apply_hp(instance_find(oPlayer, 0), _hp);
    scr_player_health_apply_hp(instance_find(oDonkey_kong, 0), _hp);
}

function scr_player_health_set_invincible(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return;

    if (variable_instance_exists(_actor, "invincible")) _actor.invincible = true;
    if (variable_instance_exists(_actor, "inv_timer")) {
        var _duration = variable_instance_exists(_actor, "inv_duration") ? _actor.inv_duration : 180;
        _actor.inv_timer = max(_actor.inv_timer, _duration);
    }
}

function scr_player_health_set_damage_visual(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return;

    _actor.visible = true;
    _actor.sprite_index = scr_player_health_actor_sprite(_actor, true);
    _actor.image_index = 0;
    _actor.image_speed = 0;

    if (variable_instance_exists(_actor, "xspd")) _actor.xspd = 0;
    if (variable_instance_exists(_actor, "yspd")) _actor.yspd = 0;
    if (variable_instance_exists(_actor, "wanted_xspd")) _actor.wanted_xspd = 0;
    if (variable_instance_exists(_actor, "wanted_yspd")) _actor.wanted_yspd = 0;
    if (variable_instance_exists(_actor, "is_taking_damage")) _actor.is_taking_damage = true;
    if (variable_instance_exists(_actor, "damage_timer")) _actor.damage_timer = global.player_hurt_freeze_timer;
}

function scr_player_health_force_damage_visuals() {
    scr_player_health_set_damage_visual(instance_find(oPlayer, 0));
    scr_player_health_set_damage_visual(instance_find(oDonkey_kong, 0));
}

function scr_player_health_end_hurt_freeze() {
    global.is_freeze = false;
    global.vib_dg = false
    global.player_hurt_freeze_timer = 0;
    var _start_death = variable_global_exists("player_death_pending") && global.player_death_pending;
    global.player_death_pending = false;
    
    

    var _mario = instance_find(oPlayer, 0);
    var _dk = instance_find(oDonkey_kong, 0);

    if (scr_player_health_actor_valid(_mario)) {
        if (variable_instance_exists(_mario, "is_taking_damage")) _mario.is_taking_damage = false;
        if (variable_instance_exists(_mario, "damage_timer")) _mario.damage_timer = 0;
    }
    

    
    if (scr_player_health_actor_valid(_dk)) {
        if (variable_instance_exists(_dk, "is_taking_damage")) _dk.is_taking_damage = false;
        if (variable_instance_exists(_dk, "damage_timer")) _dk.damage_timer = 0;
    }

    if (_start_death) {
        scr_player_health_start_death();
    }
}

function scr_player_health_start_hurt(_death_pending = false) {
    scr_player_health_init_globals(global.player_hp, global.player_hpmax);

    global.player_death_pending = _death_pending;
    global.player_hurt_freeze_timer = max(1, round(room_speed * 0.7));
    global.player_hurt_freeze_frames = global.player_hurt_freeze_timer;
    global.is_freeze = true;
    global.life_bar_shake_timer = max(global.life_bar_shake_timer, 12);
    global.life_bar_shake_power = 5;
    global.player_damage_backdrop_alpha = 0.35;

    audio_play_sound(hurt_snd, 1, false);
    if !global.vib_dg {
        vib_degat()
        global.vib_dg = true
    }

    var _mario = instance_find(oPlayer, 0);
    var _dk = instance_find(oDonkey_kong, 0);

    scr_player_health_set_invincible(_mario);
    scr_player_health_set_invincible(_dk);
    scr_player_health_set_damage_visual(_mario);
    scr_player_health_set_damage_visual(_dk);
}

function scr_player_health_prepare_death_actor(_actor, _spin) {
    if (!scr_player_health_actor_valid(_actor)) return;

    _actor.visible = true;
    _actor.sprite_index = scr_player_health_actor_sprite(_actor, false);
    _actor.image_index = 0;
    _actor.image_speed = 0.25;
    _actor.image_alpha = 1;
    _actor.image_angle = 0;
    _actor.death_yspd = -7;
    _actor.death_grav = 0.35;
    _actor.death_spin = _spin;

    if (variable_instance_exists(_actor, "xspd")) _actor.xspd = 0;
    if (variable_instance_exists(_actor, "yspd")) _actor.yspd = _actor.death_yspd;
    if (variable_instance_exists(_actor, "wanted_xspd")) _actor.wanted_xspd = 0;
    if (variable_instance_exists(_actor, "wanted_yspd")) _actor.wanted_yspd = 0;
    if (variable_instance_exists(_actor, "invincible")) _actor.invincible = true;
}

function scr_player_health_start_death() {
    if (variable_global_exists("player_dead") && global.player_dead) return;

    scr_player_health_init_globals(0, 3);
    scr_coop_bubble_stop_travel_sound(instance_find(oPlayer, 0));
    scr_coop_bubble_stop_travel_sound(instance_find(oDonkey_kong, 0));
    global.player_dead = true;
    global.player_hp = 0;
    global.is_freeze = false;
    global.player_hurt_freeze_timer = 0;
    global.player_death_pending = false;
    global.player_death_timer = 0;
    global.player_death_restart_delay = max(1, round(room_speed * 5));
    global.player_death_transition_delay = max(1, global.player_death_restart_delay - room_speed);
    global.player_death_transition_active = false;
    global.player_death_transition_image = 0;
    global.player_death_transition_speed = sprite_get_number(transition_in_level_round) / max(1, room_speed);
    global.life_bar_shake_timer = max(global.life_bar_shake_timer, 16);
    global.life_bar_shake_power = 7;
    global.player_damage_backdrop_alpha = 0.45;

    if (!global.player_death_life_lost) {
        if (!variable_global_exists("life")) global.life = 5;
        global.life = max(0, global.life - 1);

        if (get_level_index() >= 0) {
            if (!variable_global_exists("level_run_deaths")) {
                global.level_run_deaths = 0;
            }

            global.level_run_deaths += 1;
        }

        var _life_player = instance_find(oPlayer, 0);
        if (_life_player != noone && variable_instance_exists(_life_player, "life")) {
            _life_player.life = global.life;
        }

        var _save_slot = variable_global_exists("current_save_slot") ? global.current_save_slot : 1;
        save_game_switch(_save_slot);

        global.player_death_life_lost = true;
    }

    audio_stop_all();
    scr_player_health_sync_team(0);
    scr_player_health_prepare_death_actor(instance_find(oPlayer, 0), 14);
    scr_player_health_prepare_death_actor(instance_find(oDonkey_kong, 0), -14);
    audio_play_sound(dead_snd, 1, false);
}

function scr_coop_actor_slot(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return 1;
    if (variable_instance_exists(_actor, "coop_player_slot")) {
        return clamp(_actor.coop_player_slot, 1, 2);
    }

    return (_actor.object_index == oDonkey_kong) ? 2 : 1;
}

function scr_coop_actor_name(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return "mario";
    return (_actor.object_index == oDonkey_kong) ? "dk" : "mario";
}

function scr_coop_life_get(_slot) {
    scr_multiplayer_ensure();
    return (_slot == 2) ? global.coop_life_p2 : global.coop_life_p1;
}

function scr_coop_life_set(_slot, _value) {
    scr_multiplayer_ensure();
    _value = max(0, _value);
    if (_slot == 2) global.coop_life_p2 = _value;
    else global.coop_life_p1 = _value;
}

function scr_coop_actor_init(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return;
    if (!variable_instance_exists(_actor, "coop_state")) _actor.coop_state = "alive";
    if (!variable_instance_exists(_actor, "coop_state_timer")) _actor.coop_state_timer = 0;
    if (!variable_instance_exists(_actor, "coop_bubble_xspd")) _actor.coop_bubble_xspd = 0;
    if (!variable_instance_exists(_actor, "coop_bubble_yspd")) _actor.coop_bubble_yspd = 0;
    if (!variable_instance_exists(_actor, "coop_bubble_seed")) _actor.coop_bubble_seed = random(1000);
    if (!variable_instance_exists(_actor, "coop_bubble_travel_sound")) _actor.coop_bubble_travel_sound = noone;
    if (!variable_instance_exists(_actor, "coop_life_lost")) _actor.coop_life_lost = false;
}

function scr_coop_actor_is_out(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return true;
    if (!variable_instance_exists(_actor, "coop_state")) return false;
    return _actor.coop_state == "death" || _actor.coop_state == "bubble";
}

function scr_coop_actor_camera_active(_actor) {
    if (!scr_multiplayer_active()) return true;
    return scr_player_health_actor_valid(_actor) && !scr_coop_actor_is_out(_actor);
}

function scr_coop_actor_body_enabled(_actor) {
    if (!scr_multiplayer_active()) return false;
    if (!scr_player_health_actor_valid(_actor)) return false;
    if (scr_coop_actor_is_out(_actor)) return false;

    if (variable_instance_exists(_actor, "dk_launch_aiming") && _actor.dk_launch_aiming) return false;
    if (variable_instance_exists(_actor, "pipe_state") && _actor.pipe_state != "none") return false;

    return true;
}

function scr_coop_play_player_contact_sound() {
    var _snd = asset_get_index("coop_player_stomp_snd");
    if (_snd != -1) {
        audio_play_sound(_snd, 6, false);
    }
}

function scr_coop_body_collision_step(_actor) {
    if (!scr_coop_actor_body_enabled(_actor)) return false;

    var _other = scr_coop_other_actor(_actor);
    if (!scr_coop_actor_body_enabled(_other)) return false;

    var _overlap_x = min(_actor.bbox_right, _other.bbox_right) - max(_actor.bbox_left, _other.bbox_left);
    var _overlap_y = min(_actor.bbox_bottom, _other.bbox_bottom) - max(_actor.bbox_top, _other.bbox_top);
    if (_overlap_x <= 0 || _overlap_y <= 0) return false;

    var _vy = variable_instance_exists(_actor, "yspd") ? _actor.yspd : 0;
    var _prev_bottom = _actor.bbox_bottom - _vy;
    var _landed_on_other = _vy >= 0.35
        && _prev_bottom <= _other.bbox_top + max(8, _vy + 4)
        && _actor.bbox_bottom >= _other.bbox_top - 2
        && _overlap_x >= 8;

    if (_landed_on_other) {
        var _ground_pound_hit = _actor.object_index == oPlayer
            && variable_instance_exists(_actor, "air_attack_type")
            && _actor.air_attack_type == "ground_pound";
        var _actor_jump_held = false;
        if (variable_instance_exists(_actor, "coop_player_slot")) {
            var _actor_input = scr_multiplayer_input_state(scr_coop_actor_slot(_actor), scr_coop_actor_name(_actor));
            _actor_jump_held = _actor_input.jump_held;
        } else if (variable_global_exists("key_jump_held")) {
            _actor_jump_held = global.key_jump_held;
        }
        var _bounce_spd = _ground_pound_hit ? -6.1 : (_actor_jump_held ? -5.8 : -4.2);
        var _push_side = sign(_other.x - _actor.x);
        if (_push_side == 0) _push_side = variable_instance_exists(_actor, "going_left") && _actor.going_left ? -1 : 1;

        _actor.y += (_other.bbox_top - _actor.bbox_bottom) - 1;
        if (variable_instance_exists(_actor, "yspd")) _actor.yspd = _bounce_spd;
        if (variable_instance_exists(_actor, "wanted_yspd")) _actor.wanted_yspd = _bounce_spd;
        if (variable_instance_exists(_actor, "jump_timer")) _actor.jump_timer = _actor_jump_held ? max(1, round(room_speed * 0.16)) : 0;
        if (variable_instance_exists(_actor, "on_ground")) _actor.on_ground = false;
        if (variable_instance_exists(_actor, "canJump")) _actor.canJump = 0;

        if (_ground_pound_hit) {
            if (variable_instance_exists(_actor, "air_attack_type")) _actor.air_attack_type = "";
            if (variable_instance_exists(_actor, "is_air_attacking")) _actor.is_air_attacking = false;
            if (variable_instance_exists(_actor, "is_diving")) _actor.is_diving = false;
            if (variable_instance_exists(_actor, "ground_pound_draw_angle")) _actor.ground_pound_draw_angle = 0;
            if (variable_global_exists("in_groundpound")) global.in_groundpound = false;

            if (variable_instance_exists(_other, "xspd")) _other.xspd += _push_side * 2.2;
            if (variable_instance_exists(_other, "wanted_xspd")) _other.wanted_xspd = _other.xspd;
        } else {
            if (variable_instance_exists(_other, "xspd")) _other.xspd += _push_side * 0.9;
            if (variable_instance_exists(_other, "wanted_xspd")) _other.wanted_xspd = _other.xspd;
        }

        _other.coop_squash_duration = _ground_pound_hit ? 18 : 14;
        _other.coop_squash_timer = _other.coop_squash_duration;
        scr_coop_play_player_contact_sound();
        return true;
    }

    if (_actor > _other) return false;

    var _dir = (_actor.x < _other.x) ? -1 : 1;
    var _push = clamp((_overlap_x + 2) * 0.72, 1.0, 5.8);
    var _actor_move = variable_instance_exists(_actor, "moveDir") ? _actor.moveDir : sign(variable_instance_exists(_actor, "xspd") ? _actor.xspd : 0);
    var _actor_xspd = variable_instance_exists(_actor, "xspd") ? _actor.xspd : 0;
    var _actor_pushing_into_other = (_actor_move == -_dir) || (sign(_actor_xspd) == -_dir);
    var _actor_share = _actor_pushing_into_other ? 0.22 : 0.5;
    var _other_share = 1 - _actor_share;

    var _old_actor_x = _actor.x;
    var _old_other_x = _other.x;
    _actor.x += _dir * _push * _actor_share;
    _other.x -= _dir * _push * _other_share;

    if (scr_coop_actor_hits_level_solid(_actor, _dir)) _actor.x = _old_actor_x;
    if (scr_coop_actor_hits_level_solid(_other, -_dir)) _other.x = _old_other_x;

    if (variable_instance_exists(_actor, "xspd") && sign(_actor.xspd) == -_dir) {
        _actor.xspd *= _actor_pushing_into_other ? 0.45 : 0;
        if (variable_instance_exists(_actor, "wanted_xspd")) _actor.wanted_xspd = _actor.xspd;
    }

    if (_actor_pushing_into_other && _old_other_x != _other.x && variable_instance_exists(_other, "xspd")) {
        var _transfer_xspd = -_dir * 1.15;
        if (sign(_other.xspd) != sign(_transfer_xspd) || abs(_other.xspd) < abs(_transfer_xspd)) {
            _other.xspd = _transfer_xspd;
        }

        if (variable_instance_exists(_other, "wanted_xspd")) _other.wanted_xspd = _other.xspd;
    } else if (variable_instance_exists(_other, "xspd") && sign(_other.xspd) == _dir) {
        _other.xspd *= 0.4;
        if (variable_instance_exists(_other, "wanted_xspd")) _other.wanted_xspd = _other.xspd;
    }

    return true;
}

function scr_coop_other_actor(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return noone;
    if (_actor.object_index == oDonkey_kong) return instance_find(oPlayer, 0);
    return instance_find(oDonkey_kong, 0);
}

function scr_coop_both_out() {
    var _mario = instance_find(oPlayer, 0);
    var _dk = instance_find(oDonkey_kong, 0);
    return scr_coop_actor_is_out(_mario) && scr_coop_actor_is_out(_dk);
}

function scr_coop_bubble_stop_travel_sound(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return;

    if (variable_instance_exists(_actor, "coop_bubble_travel_sound")
        && scr_audio_sound_valid(_actor.coop_bubble_travel_sound)
        && audio_is_playing(_actor.coop_bubble_travel_sound)) {
        audio_stop_sound(_actor.coop_bubble_travel_sound);
    }

    _actor.coop_bubble_travel_sound = noone;
}

function scr_coop_bubble_ensure_travel_sound(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return;

    if (!variable_instance_exists(_actor, "coop_bubble_travel_sound")) {
        _actor.coop_bubble_travel_sound = noone;
    }

    if (!scr_audio_sound_valid(_actor.coop_bubble_travel_sound)
        || !audio_is_playing(_actor.coop_bubble_travel_sound)) {
        _actor.coop_bubble_travel_sound = scr_audio_play_asset_if_valid("bubble_travel", 3, true, 1.15);
    }
}

function scr_coop_team_death_if_needed() {
    if (scr_coop_both_out()) {
        var _mario = instance_find(oPlayer, 0);
        var _dk = instance_find(oDonkey_kong, 0);
        if (scr_player_health_actor_valid(_mario)) {
            scr_coop_actor_init(_mario);
            if (!_mario.coop_life_lost) {
                scr_coop_life_set(1, scr_coop_life_get(1) - 1);
                _mario.coop_life_lost = true;
            }
            _mario.hp = 0;
            _mario.hp_old = 0;
        }
        if (scr_player_health_actor_valid(_dk)) {
            scr_coop_actor_init(_dk);
            if (!_dk.coop_life_lost) {
                scr_coop_life_set(2, scr_coop_life_get(2) - 1);
                _dk.coop_life_lost = true;
            }
            _dk.hp = 0;
            _dk.hp_old = 0;
        }
        global.player_death_life_lost = true;
        scr_player_health_start_death();
        return true;
    }

    return false;
}

function scr_coop_start_actor_bubble(_actor, _manual = false) {
    if (!scr_player_health_actor_valid(_actor)) return;
    scr_coop_actor_init(_actor);

    var _was_bubble = variable_instance_exists(_actor, "coop_state") && _actor.coop_state == "bubble";
    _actor.coop_state = "bubble";
    _actor.coop_state_timer = 0;
    _actor.coop_bubble_xspd = 0;
    _actor.coop_bubble_yspd = -0.4;
    _actor.coop_bubble_entering = false;
    _actor.visible = true;
    _actor.image_alpha = 0.72;
    _actor.image_angle = 0;
    _actor.invincible = true;
    _actor.hp = max(1, _actor.hp);
    _actor.hp_old = _actor.hp;

    if (variable_instance_exists(_actor, "xspd")) _actor.xspd = 0;
    if (variable_instance_exists(_actor, "yspd")) _actor.yspd = 0;
    if (variable_instance_exists(_actor, "wanted_xspd")) _actor.wanted_xspd = 0;
    if (variable_instance_exists(_actor, "wanted_yspd")) _actor.wanted_yspd = 0;

    if (!_was_bubble) {
        scr_audio_play_asset_if_valid("bubble_in", 4, false, 1.2);
    }
    scr_coop_bubble_ensure_travel_sound(_actor);

    if (array_length(view_camera) > 0 && camera_exists(view_camera[0])) {
        var _cam = view_camera[0];
        var _view_x = camera_get_view_x(_cam);
        var _view_y = camera_get_view_y(_cam);
        var _view_w = camera_get_view_width(_cam);
        var _view_h = camera_get_view_height(_cam);
        var _partner = scr_coop_other_actor(_actor);
        var _partner_x = scr_player_health_actor_valid(_partner) ? _partner.x : (_view_x + _view_w * 0.5);
        var _partner_y = scr_player_health_actor_valid(_partner) ? _partner.y : (_view_y + _view_h * 0.5);
        var _spawn_left = _partner_x > _view_x + _view_w * 0.5;

        var _bubble_margin = 52;
        _actor.x = _spawn_left ? (_view_x + _bubble_margin) : (_view_x + _view_w - _bubble_margin);
        _actor.y = clamp(_partner_y - 32, _view_y + _bubble_margin, _view_y + _view_h - _bubble_margin);
        _actor.coop_bubble_xspd = _spawn_left ? 0.8 : -0.8;
        _actor.coop_bubble_yspd = -0.25;
    }

    scr_coop_team_death_if_needed();
}

function scr_coop_start_actor_death(_actor, _manual_bubble = false) {
    if (!scr_player_health_actor_valid(_actor)) return true;
    scr_coop_actor_init(_actor);

    if (_manual_bubble) {
        scr_coop_start_actor_bubble(_actor, true);
        return true;
    }

    if (_actor.coop_state == "death" || _actor.coop_state == "bubble") return true;

    var _slot = scr_coop_actor_slot(_actor);
    _actor.coop_life_lost = false;
    if (!_actor.coop_life_lost) {
        scr_coop_life_set(_slot, scr_coop_life_get(_slot) - 1);
        _actor.coop_life_lost = true;

        if (get_level_index() >= 0) {
            if (!variable_global_exists("level_run_deaths")) global.level_run_deaths = 0;
            global.level_run_deaths += 1;
        }
    }

    _actor.hp = 0;
    _actor.hp_old = 0;
    scr_coop_start_actor_bubble(_actor, false);
    return true;
}

function scr_coop_revive_actor(_actor, _partner) {
    if (!scr_player_health_actor_valid(_actor) || !scr_player_health_actor_valid(_partner)) return;

    scr_coop_bubble_stop_travel_sound(_actor);
    scr_audio_play_asset_if_valid("bubble_pop", 5, false, 1.25);

    _actor.coop_state = "alive";
    _actor.coop_state_timer = 0;
    _actor.coop_life_lost = false;
    _actor.hp = max(1, variable_instance_exists(_actor, "hpmax") ? _actor.hpmax : 3);
    _actor.hp_old = _actor.hp;
    _actor.invincible = true;
    _actor.inv_timer = max(variable_instance_exists(_actor, "inv_timer") ? _actor.inv_timer : 0, room_speed * 2);
    _actor.image_alpha = 1;
    _actor.image_angle = 0;
    _actor.x = _partner.x;
    _actor.y = _partner.y - 24;
    if (variable_instance_exists(_actor, "xspd")) _actor.xspd = 0;
    if (variable_instance_exists(_actor, "yspd")) _actor.yspd = 0;
    if (variable_instance_exists(_actor, "wanted_xspd")) _actor.wanted_xspd = 0;
    if (variable_instance_exists(_actor, "wanted_yspd")) _actor.wanted_yspd = 0;
}

function scr_coop_step_bubble(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return true;
    scr_coop_bubble_ensure_travel_sound(_actor);

    var _partner = scr_coop_other_actor(_actor);
    if (!scr_player_health_actor_valid(_partner) || scr_coop_actor_is_out(_partner)) {
        scr_coop_team_death_if_needed();
        return true;
    }

    var _slot = scr_coop_actor_slot(_actor);
    var _state = scr_multiplayer_input_state(_slot, scr_coop_actor_name(_actor));
    var _seed = variable_instance_exists(_actor, "coop_bubble_seed") ? _actor.coop_bubble_seed : 0;
    var _float_x = sin((current_time * 0.0017) + _seed) * 0.08;
    var _float_y = sin((current_time * 0.0023) + _seed * 0.7) * 0.10;
    var _view_ready = array_length(view_camera) > 0 && camera_exists(view_camera[0]);
    var _view_x = 0;
    var _view_y = 0;
    var _view_w = room_width;
    var _view_h = room_height;
    if (_view_ready) {
        var _cam = view_camera[0];
        _view_x = camera_get_view_x(_cam);
        _view_y = camera_get_view_y(_cam);
        _view_w = camera_get_view_width(_cam);
        _view_h = camera_get_view_height(_cam);
    }

    var _bubble_margin = 42;
    var _min_x = _view_x + _bubble_margin;
    var _max_x = _view_x + _view_w - _bubble_margin;
    var _min_y = _view_y + _bubble_margin;
    var _max_y = _view_y + _view_h - _bubble_margin;
    var _entering = variable_instance_exists(_actor, "coop_bubble_entering") && _actor.coop_bubble_entering;
    var _target_x = clamp(_partner.x, _min_x, _max_x);
    var _target_y = clamp(_partner.y - 40, _min_y, _max_y);

    if (_entering) {
        _actor.coop_bubble_xspd += clamp(_target_x - _actor.x, -60, 60) * 0.006;
        _actor.coop_bubble_yspd += clamp(_target_y - _actor.y, -60, 60) * 0.006;
    }

    if (_state.bubble_boost_pressed) {
        var _dir = point_direction(_actor.x, _actor.y, _partner.x, _partner.y - 28);
        _actor.coop_bubble_xspd += lengthdir_x(2.7, _dir);
        _actor.coop_bubble_yspd += lengthdir_y(2.7, _dir);
    }

    _actor.coop_bubble_xspd = clamp(_actor.coop_bubble_xspd * 0.94 + _float_x, -4, 4);
    _actor.coop_bubble_yspd = clamp(_actor.coop_bubble_yspd * 0.94 + _float_y, -3.5, 3.5);
    _actor.x += _actor.coop_bubble_xspd;
    _actor.y += _actor.coop_bubble_yspd;

    if (_entering) {
        if (_actor.x >= _min_x && _actor.x <= _max_x && _actor.y >= _min_y && _actor.y <= _max_y) {
            _actor.coop_bubble_entering = false;
        }
    } else {
        _actor.x = clamp(_actor.x, _min_x, _max_x);
        _actor.y = clamp(_actor.y, _min_y, _max_y);
    }

    if (point_distance(_actor.x, _actor.y, _partner.x, _partner.y) < 42 || place_meeting(_actor.x, _actor.y, _partner.object_index)) {
        scr_coop_revive_actor(_actor, _partner);
        return false;
    }

    var _idle = (_actor.object_index == oDonkey_kong) ? dk_idle : mario_idle;
    _actor.sprite_index = _idle;
    _actor.image_speed = 0.15;
    _actor.image_angle = 0;
    _actor.image_alpha = 0.72;
    return true;
}

function scr_coop_health_update() {
    if (!variable_instance_exists(id, "hp") || !variable_instance_exists(id, "hpmax")) return false;
    scr_coop_actor_init(id);

    var _state_direct = scr_multiplayer_input_state(scr_coop_actor_slot(id), scr_coop_actor_name(id));
    if (coop_state == "alive" && _state_direct.bubble_pressed) {
        scr_coop_start_actor_death(id, true);
        return true;
    }

    if (coop_state == "death") {
        scr_player_health_step_death_actor(id);
        coop_state_timer++;

        if (coop_state_timer >= room_speed * 3) {
            scr_coop_start_actor_bubble(id, false);
        }

        return true;
    }

    if (coop_state == "bubble") {
        return scr_coop_step_bubble(id);
    }

    if (!variable_instance_exists(id, "hp_old")) hp_old = hp;
    var _damage_taken = hp < hp_old;

    if (_damage_taken) {
        hp = clamp(hp, 0, hpmax);
        hp_old = hp;

        if (hp <= 0) {
            return scr_coop_start_actor_death(id, false);
        }

        scr_player_health_set_invincible(id);
        scr_player_health_set_damage_visual(id);
        global.life_bar_shake_timer = max(variable_global_exists("life_bar_shake_timer") ? global.life_bar_shake_timer : 0, 12);
        global.life_bar_shake_power = 5;
        audio_play_sound(hurt_snd, 1, false);
        return true;
    }

    if (hp > hp_old) hp_old = hp;
    return false;
}

function scr_coop_draw_bubble(_actor) {
    if (!scr_multiplayer_active()) return;
    if (scr_online_gameplay_active()) return;
    if (!scr_player_health_actor_valid(_actor)) return;
    if (!variable_instance_exists(_actor, "coop_state") || _actor.coop_state != "bubble") return;

    var _bubble_sprite = asset_get_index("bubble");
    if (_bubble_sprite != -1) {
        var _cx = (_actor.bbox_left + _actor.bbox_right) * 0.5;
        var _cy = (_actor.bbox_top + _actor.bbox_bottom) * 0.5;
        var _size = max(_actor.bbox_right - _actor.bbox_left, _actor.bbox_bottom - _actor.bbox_top) + 24;
        var _scale = _size / max(1, sprite_get_width(_bubble_sprite));
        var _pulse = 1 + sin(current_time * 0.006 + _actor.coop_bubble_seed) * 0.035;

        draw_sprite_ext(_bubble_sprite, 0, _cx, _cy, _scale * _pulse, _scale * _pulse, 0, c_white, 0.9);
    } else {
        var _r = 34 + sin(current_time * 0.006 + _actor.coop_bubble_seed) * 2;
        draw_set_alpha(0.30);
        draw_set_color(make_color_rgb(120, 210, 255));
        draw_ellipse(_actor.x - _r, _actor.y - _r, _actor.x + _r, _actor.y + _r, false);
        draw_set_alpha(0.78);
        draw_set_color(c_white);
        draw_ellipse(_actor.x - _r, _actor.y - _r, _actor.x + _r, _actor.y + _r, true);
        draw_set_alpha(1);
        draw_set_color(c_white);
    }
}

function scr_coop_actor_hits_level_solid(_actor, _side_dir = 0) {
    if (!scr_player_health_actor_valid(_actor)) return false;

    var _left = _actor.bbox_left;
    var _right = _actor.bbox_right;
    var _top = _actor.bbox_top;
    var _bottom = _actor.bbox_bottom;

    if (_side_dir != 0) {
        _top += 6;
        _bottom -= 10;

        if (_bottom <= _top) {
            _top = _actor.bbox_top;
            _bottom = _actor.bbox_bottom;
        }

        if (_side_dir > 0) {
            _left = _actor.bbox_right - 2;
            _right = _actor.bbox_right + 3;
        } else {
            _left = _actor.bbox_left - 3;
            _right = _actor.bbox_left + 2;
        }
    }

    return collision_rectangle(_left, _top, _right, _bottom, oWall, false, true) != noone
        || collision_rectangle(_left, _top, _right, _bottom, Brick_block, false, true) != noone
        || collision_rectangle(_left, _top, _right, _bottom, Brick_block_piece, false, true) != noone
        || collision_rectangle(_left, _top, _right, _bottom, Brick_block_piece_1, false, true) != noone
        || collision_rectangle(_left, _top, _right, _bottom, oQblock, false, true) != noone
        || collision_rectangle(_left, _top, _right, _bottom, oLevelBlock, false, true) != noone
        || collision_rectangle(_left, _top, _right, _bottom, oOnOffBlock, false, true) != noone
        || collision_rectangle(_left, _top, _right, _bottom, oLevelPipe, false, true) != noone;
}

function scr_coop_camera_drag_actor(_actor, _view_x, _view_y, _view_w, _view_h) {
    if (!scr_multiplayer_active()) return;
    if (!scr_coop_actor_camera_active(_actor)) return;

    var _margin_x = 22;
    var _min_x = _view_x + _margin_x;
    var _max_x = _view_x + _view_w - _margin_x;
    var _old_x = _actor.x;
    var _push_dir = 0;

    if (_actor.x < _min_x) {
        _actor.x = _min_x;
        _push_dir = 1;
    }

    if (_actor.x > _max_x) {
        _actor.x = _max_x;
        _push_dir = -1;
    }

    if (_push_dir != 0 && scr_coop_actor_hits_level_solid(_actor, _push_dir)) {
        _actor.x = _old_x;
        scr_coop_start_actor_death(_actor, false);
    }
}

function scr_player_health_step_death_actor(_actor) {
    if (!scr_player_health_actor_valid(_actor)) return false;

    if (!variable_instance_exists(_actor, "death_yspd")) {
        scr_player_health_prepare_death_actor(_actor, _actor.object_index == oDonkey_kong ? -14 : 14);
    }

    _actor.visible = true;
    _actor.image_alpha = 1;
    _actor.sprite_index = scr_player_health_actor_sprite(_actor, false);
    _actor.image_speed = 0.25;

    _actor.y += _actor.death_yspd;
    _actor.death_yspd += _actor.death_grav;
    _actor.image_angle += _actor.death_spin;

    if (variable_instance_exists(_actor, "xspd")) _actor.xspd = 0;
    if (variable_instance_exists(_actor, "yspd")) _actor.yspd = _actor.death_yspd;
    if (variable_instance_exists(_actor, "wanted_xspd")) _actor.wanted_xspd = 0;
    if (variable_instance_exists(_actor, "wanted_yspd")) _actor.wanted_yspd = 0;

    return true;
}

function scr_player_health_update() {
    if (!variable_instance_exists(id, "hp") || !variable_instance_exists(id, "hpmax")) return false;

    if (scr_multiplayer_active() && !(variable_global_exists("player_dead") && global.player_dead)) {
        return scr_coop_health_update();
    }

    scr_player_health_init_globals(hp, hpmax);

    if (global.player_dead) {
        scr_player_health_step_death_actor(id);

        if (object_index == oPlayer || !instance_exists(oPlayer)) {
            if (!variable_global_exists("player_death_restart_delay")) global.player_death_restart_delay = max(1, round(room_speed * 5));
            if (!variable_global_exists("player_death_transition_delay")) global.player_death_transition_delay = max(1, global.player_death_restart_delay - room_speed);
            if (!variable_global_exists("player_death_transition_active")) global.player_death_transition_active = false;
            if (!variable_global_exists("player_death_transition_image")) global.player_death_transition_image = 0;
            if (!variable_global_exists("player_death_transition_speed")) global.player_death_transition_speed = sprite_get_number(transition_in_level_round) / max(1, room_speed);

            global.player_death_timer++;

            if (!global.player_death_transition_active) {
                global.player_death_transition_delay--;

                if (global.player_death_transition_delay <= 0) {
                    global.player_death_transition_active = true;
                    global.player_death_transition_image = 0;
                }
            } else {
                global.player_death_transition_image += global.player_death_transition_speed;
            }

            if (
                global.player_death_timer >= global.player_death_restart_delay
                || (
                    global.player_death_transition_active
                    && global.player_death_transition_image >= sprite_get_number(transition_in_level_round) - 1
                )
            ) {
                if (variable_global_exists("on_off_room")) {
                    global.on_off_room = -1;
                }
                room_restart();
            }
        }

        return true;
    }

    if (!variable_instance_exists(id, "hp_old")) hp_old = hp;

    if (hp < global.player_hp && hp >= hp_old) {
        hp = global.player_hp;
        hp_old = global.player_hp;
        return false;
    }

    var _damage_taken = hp < hp_old;

    if (_damage_taken) {
        var _new_hp = min(hp, global.player_hp);
        scr_player_health_sync_team(_new_hp);

        if (_new_hp <= 0) {
            scr_player_health_start_hurt(true);
            return true;
        }

        scr_player_health_start_hurt();
        return true;
    }

    if (hp > global.player_hp) {
        scr_player_health_sync_team(hp);
    } else if (hp != global.player_hp) {
        hp = global.player_hp;
        hp_old = global.player_hp;
    }

    if (global.player_hurt_freeze_timer > 0) {
        scr_player_health_force_damage_visuals();

        if (object_index == oPlayer || !instance_exists(oPlayer)) {
            global.player_hurt_freeze_timer--;

            if (global.player_hurt_freeze_timer <= 0) {
                scr_player_health_end_hurt_freeze();
            }
        }

        return true;
    }

    return false;
}

function scr_map3d_draw_ground() {
    var comp_x = 0;
    var comp_y = -97;
    var comp_z = -100;
    var _had_shadow_ignore = variable_instance_exists(id, "map_shadow_ignore");
    var _old_shadow_ignore = _had_shadow_ignore ? map_shadow_ignore : false;
    map_shadow_ignore = true;
    scr_map3d_draw_sprite(0, 0, 0, comp_x, comp_y, comp_z);
    if (_had_shadow_ignore) {
        map_shadow_ignore = _old_shadow_ignore;
    } else {
        map_shadow_ignore = false;
    }
}

function scr_map3d_draw_wall() {
    var comp_x = 0;
    var comp_y = 154;
    var comp_z = 199;
    scr_map3d_draw_sprite(-90, 0, 0, comp_x, comp_y, comp_z);
}

function scr_map3d_draw_side() {
    var comp_x = 320;
    var comp_y = -166;
    var comp_z = 199;
    var _had_shadow_ignore = variable_instance_exists(id, "map_shadow_ignore");
    var _old_shadow_ignore = _had_shadow_ignore ? map_shadow_ignore : false;
    map_shadow_ignore = true;
    scr_map3d_draw_sprite(-90, 0, 90, comp_x, comp_y, comp_z);
    if (_had_shadow_ignore) {
        map_shadow_ignore = _old_shadow_ignore;
    } else {
        map_shadow_ignore = false;
    }
}

function scr_map3d_draw_diagonal_left() {
    var comp_x = 204;
    var comp_y = 46;
    var comp_z = 200;
    var _had_shadow_ignore = variable_instance_exists(id, "map_shadow_ignore");
    var _old_shadow_ignore = _had_shadow_ignore ? map_shadow_ignore : false;
    map_shadow_ignore = true;
    scr_map3d_draw_sprite(-90, 0, 45, comp_x, comp_y, comp_z);
    if (_had_shadow_ignore) {
        map_shadow_ignore = _old_shadow_ignore;
    } else {
        map_shadow_ignore = false;
    }
}

function scr_map3d_draw_diagonal_right() {
    var comp_x = 0;
    var comp_y = 154;
    var comp_z = 199;
    var _had_shadow_ignore = variable_instance_exists(id, "map_shadow_ignore");
    var _old_shadow_ignore = _had_shadow_ignore ? map_shadow_ignore : false;
    map_shadow_ignore = true;
    scr_map3d_draw_sprite(-90, 0, -45, comp_x, comp_y, comp_z);
    if (_had_shadow_ignore) {
        map_shadow_ignore = _old_shadow_ignore;
    } else {
        map_shadow_ignore = false;
    }
}

function scr_climb_card_minigame_find(_actor) {
    if (_actor == noone || !instance_exists(_actor)) return noone;

    var _obj = asset_get_index("oClimbCardMinigame");
    if (_obj < 0) return noone;

    var _count = instance_number(_obj);
    for (var _i = 0; _i < _count; _i++) {
        var _game = instance_find(_obj, _i);
        if (_game == noone) continue;
        if (variable_instance_exists(_game, "climb_enabled") && !_game.climb_enabled) continue;

        var _w = variable_instance_exists(_game, "board_width") ? _game.board_width : 420;
        var _h = variable_instance_exists(_game, "board_height") ? _game.board_height : 296;
        var _ground_h = variable_instance_exists(_game, "ground_height") ? _game.ground_height : 32;
        var _left = _game.x;
        var _right = _game.x + _w;
        var _top = _game.y;
        var _floor_y = _game.y + _h - _ground_h;

        if (_actor.bbox_right > _left
            && _actor.bbox_left < _right
            && _actor.bbox_bottom > _top
            && _actor.bbox_top < _floor_y) {
            return _game;
        }
    }

    return noone;
}

function scr_climb_card_minigame_floor_contact(_actor, _probe) {
    if (_actor == noone || !instance_exists(_actor)) return undefined;

    var _obj = asset_get_index("oClimbCardMinigame");
    if (_obj < 0) return undefined;

    _probe = max(1, _probe);

    var _count = instance_number(_obj);
    for (var _i = 0; _i < _count; _i++) {
        var _game = instance_find(_obj, _i);
        if (_game == noone) continue;

        var _w = variable_instance_exists(_game, "board_width") ? _game.board_width : 420;
        var _h = variable_instance_exists(_game, "board_height") ? _game.board_height : 296;
        var _ground_h = variable_instance_exists(_game, "ground_height") ? _game.ground_height : 32;
        var _left = _game.x + 4;
        var _right = _game.x + _w - 4;
        var _floor_y = _game.y + _h - _ground_h;

        if (_actor.bbox_right > _left
            && _actor.bbox_left < _right
            && _actor.bbox_top < _floor_y
            && _actor.bbox_bottom <= _floor_y + _probe
            && _actor.bbox_bottom + _probe >= _floor_y) {
            return { inst: _game, floor_y: _floor_y };
        }
    }

    return undefined;
}

function scr_climb_card_minigame_snap_to_floor(_actor, _contact) {
    if (_actor == noone || !instance_exists(_actor) || is_undefined(_contact)) return false;

    var _feet_offset = _actor.bbox_bottom - _actor.y;
    _actor.y = _contact.floor_y - _feet_offset;

    if (variable_instance_exists(_actor, "yspd")) _actor.yspd = 0;
    if (variable_instance_exists(_actor, "wanted_yspd")) _actor.wanted_yspd = 0;
    if (variable_instance_exists(_actor, "on_ground")) _actor.on_ground = true;
    if (variable_instance_exists(_actor, "canJump")) _actor.canJump = max(_actor.canJump, 2);
    if (variable_instance_exists(_actor, "is_climbing")) _actor.is_climbing = false;
    if (variable_instance_exists(_actor, "climb_x")) _actor.climb_x = 0;
    if (variable_instance_exists(_actor, "climb_y")) _actor.climb_y = 0;
    if (variable_instance_exists(_actor, "climb_moving")) _actor.climb_moving = false;
    if (variable_instance_exists(_actor, "gravity_normal")) _actor.grav = _actor.gravity_normal;

    if (_actor.object_index == oPlayer) {
        global.on_ground = true;
    }

    return true;
}

function scr_star_coin_level_index() {
    if (variable_global_exists("current_level") && is_real(global.current_level) && global.current_level >= 0) {
        return round(global.current_level);
    }

    if (!variable_global_exists("level_names") || !is_array(global.level_names)) {
        global.level_names = ["level_1_1__1", "Level_1_2__1", "Room1_3"];
    }

    var _room_name = string_lower(room_get_name(room));

    for (var _i = 0; _i < array_length(global.level_names); _i++) {
        if (string_lower(string(global.level_names[_i])) == _room_name) {
            global.current_level = _i;
            return _i;
        }
    }

    return -1;
}

function scr_star_coin_ensure_storage(_level_index) {
    if (_level_index < 0) return false;

    if (!variable_global_exists("level_stars") || !is_array(global.level_stars)) {
        global.level_stars = [];
    }

    if (array_length(global.level_stars) <= _level_index || !is_array(global.level_stars[_level_index])) {
        global.level_stars[_level_index] = [0, 0, 0];
    }

    return true;
}

function scr_star_coin_is_collected(_star_id) {
    var _level_index = scr_star_coin_level_index();
    if (!scr_star_coin_ensure_storage(_level_index)) return false;

    _star_id = clamp(round(_star_id), 0, 2);
    return global.level_stars[_level_index][_star_id] == 1;
}

function scr_star_coin_collect(_star_id) {
    var _level_index = scr_star_coin_level_index();
    if (!scr_star_coin_ensure_storage(_level_index)) return false;

    _star_id = clamp(round(_star_id), 0, 2);
    global.level_stars[_level_index][_star_id] = 1;
    return true;
}

function scr_actor_solid_overlap_at(_test_x, _test_y) {
    if (place_meeting(_test_x, _test_y, oWall)) return true;
    if (place_meeting(_test_x, _test_y, Brick_block)) return true;
    if (place_meeting(_test_x, _test_y, Brick_block_piece)) return true;
    if (place_meeting(_test_x, _test_y, oQblock)) return true;
    if (place_meeting(_test_x, _test_y, oGeyser)) return true;

    var _obj = asset_get_index("oLevelBlock");
    if (_obj >= 0 && place_meeting(_test_x, _test_y, _obj)) return true;

    _obj = asset_get_index("oTempCoinBrick");
    if (_obj >= 0 && place_meeting(_test_x, _test_y, _obj)) return true;

    _obj = asset_get_index("oLevelPipe");
    if (_obj >= 0 && place_meeting(_test_x, _test_y, _obj)) return true;

    _obj = asset_get_index("oOnOffBlock");
    if (_obj >= 0 && place_meeting(_test_x, _test_y, _obj)) return true;

    return false;
}

function scr_actor_unstuck_candidate_score(_dx, _dy) {
    var _score = _dx * _dx + _dy * _dy;
    if (_dy < 0) _score -= 0.2;
    return _score;
}

function scr_actor_unstuck_from_solid(_max_radius = 72, _step = 1) {
    if (!scr_actor_solid_overlap_at(x, y)) return false;

    var _slope_contact = scr_slope_get_player_contact(10);
    if (!is_undefined(_slope_contact)) {
        var _feet_offset = bbox_bottom - y;
        var _slope_lift = scr_slope_get_actor_lift(_slope_contact);
        var _target_y = _slope_contact.surface_y - _feet_offset - _slope_lift;

        if (abs(y - _target_y) <= max(8, abs(yspd) + 4)) {
            return false;
        }
    }

    _max_radius = max(1, round(_max_radius));
    _step = max(1, round(_step));

    var _start_x = x;
    var _start_y = y;
    var _best_x = x;
    var _best_y = y;
    var _best_score = 1000000000;
    var _found = false;

    for (var _r = _step; _r <= _max_radius; _r += _step) {
        _found = false;
        _best_score = 1000000000;

        for (var _dx = -_r; _dx <= _r; _dx += _step) {
            var _tx = _start_x + _dx;
            var _ty = _start_y - _r;

            if (!scr_actor_solid_overlap_at(_tx, _ty)) {
                var _score = scr_actor_unstuck_candidate_score(_dx, -_r);
                if (!_found || _score < _best_score) {
                    _found = true;
                    _best_score = _score;
                    _best_x = _tx;
                    _best_y = _ty;
                }
            }

            _ty = _start_y + _r;
            if (!scr_actor_solid_overlap_at(_tx, _ty)) {
                var _score_bottom = scr_actor_unstuck_candidate_score(_dx, _r);
                if (!_found || _score_bottom < _best_score) {
                    _found = true;
                    _best_score = _score_bottom;
                    _best_x = _tx;
                    _best_y = _ty;
                }
            }
        }

        for (var _dy = -_r + _step; _dy <= _r - _step; _dy += _step) {
            var _ty_side = _start_y + _dy;
            var _tx_left = _start_x - _r;

            if (!scr_actor_solid_overlap_at(_tx_left, _ty_side)) {
                var _score_left = scr_actor_unstuck_candidate_score(-_r, _dy);
                if (!_found || _score_left < _best_score) {
                    _found = true;
                    _best_score = _score_left;
                    _best_x = _tx_left;
                    _best_y = _ty_side;
                }
            }

            var _tx_right = _start_x + _r;
            if (!scr_actor_solid_overlap_at(_tx_right, _ty_side)) {
                var _score_right = scr_actor_unstuck_candidate_score(_r, _dy);
                if (!_found || _score_right < _best_score) {
                    _found = true;
                    _best_score = _score_right;
                    _best_x = _tx_right;
                    _best_y = _ty_side;
                }
            }
        }

        if (_found) {
            x = _best_x;
            y = _best_y;

            if (variable_instance_exists(id, "xspd")) xspd = 0;
            if (variable_instance_exists(id, "yspd")) yspd = 0;
            if (variable_instance_exists(id, "wanted_xspd")) wanted_xspd = 0;
            if (variable_instance_exists(id, "wanted_yspd")) wanted_yspd = 0;

            var _ground_after = scr_actor_solid_overlap_at(x, y + 1)
                || scr_player_is_on_semisolid(1)
                || !is_undefined(scr_slope_get_player_contact(4));

            if (variable_instance_exists(id, "on_ground")) on_ground = _ground_after;
            if (_ground_after && variable_instance_exists(id, "canJump")) canJump = max(canJump, 2);
            if (object_index == oPlayer) global.on_ground = _ground_after;

            return true;
        }
    }

    return false;
}

function scr_world_player_blocked_at(_test_x, _test_y) {
    var _layer_obj = oWall;

    if (variable_global_exists("collisions_layer")) {
        if (global.collisions_layer == 1) {
            _layer_obj = oWall_event_world1;
        } else if (global.collisions_layer == 2) {
            _layer_obj = oWall_2;
        }
    }

    return place_meeting(_test_x, _test_y, _layer_obj)
        || scr_world_floor_blocks_player_at(id, _test_x, _test_y)
        || scr_world_qblock_blocks_player_at(id, _test_x, _test_y);
}

function scr_world_player_unstuck_from_wall(_max_radius = 96, _step = 2) {
    if (!scr_world_player_blocked_at(x, y)) return false;

    _max_radius = max(1, round(_max_radius));
    _step = max(1, round(_step));

    var _start_x = x;
    var _start_y = y;
    var _best_x = x;
    var _best_y = y;
    var _best_score = 1000000000;
    var _found = false;

    for (var _r = _step; _r <= _max_radius; _r += _step) {
        _found = false;
        _best_score = 1000000000;

        for (var _dx = -_r; _dx <= _r; _dx += _step) {
            var _tx = _start_x + _dx;
            var _ty = _start_y - _r;

            if (!scr_world_player_blocked_at(_tx, _ty)) {
                var _score = _dx * _dx + _r * _r;
                if (!_found || _score < _best_score) {
                    _found = true;
                    _best_score = _score;
                    _best_x = _tx;
                    _best_y = _ty;
                }
            }

            _ty = _start_y + _r;
            if (!scr_world_player_blocked_at(_tx, _ty)) {
                var _score_bottom = _dx * _dx + _r * _r;
                if (!_found || _score_bottom < _best_score) {
                    _found = true;
                    _best_score = _score_bottom;
                    _best_x = _tx;
                    _best_y = _ty;
                }
            }
        }

        for (var _dy = -_r + _step; _dy <= _r - _step; _dy += _step) {
            var _ty_side = _start_y + _dy;
            var _tx_left = _start_x - _r;

            if (!scr_world_player_blocked_at(_tx_left, _ty_side)) {
                var _score_left = _r * _r + _dy * _dy;
                if (!_found || _score_left < _best_score) {
                    _found = true;
                    _best_score = _score_left;
                    _best_x = _tx_left;
                    _best_y = _ty_side;
                }
            }

            var _tx_right = _start_x + _r;
            if (!scr_world_player_blocked_at(_tx_right, _ty_side)) {
                var _score_right = _r * _r + _dy * _dy;
                if (!_found || _score_right < _best_score) {
                    _found = true;
                    _best_score = _score_right;
                    _best_x = _tx_right;
                    _best_y = _ty_side;
                }
            }
        }

        if (_found) {
            x = _best_x;
            y = _best_y;
            if (variable_instance_exists(id, "xspd")) xspd = 0;
            if (variable_instance_exists(id, "yspd")) yspd = 0;
            return true;
        }
    }

    return false;
}

function scr_gui_touch_pressed() {
    for (var _touch_i = 0; _touch_i < 8; _touch_i++) {
        if (device_mouse_check_button_pressed(_touch_i, mb_left)) {
            return {
                x: device_mouse_x_to_gui(_touch_i),
                y: device_mouse_y_to_gui(_touch_i),
                index: _touch_i
            };
        }
    }

    return undefined;
}

function scr_gui_point_in_rect(_point, _x, _y, _w, _h) {
    if (is_undefined(_point)) return false;

    var _left = min(_x, _x + _w);
    var _right = max(_x, _x + _w);
    var _top = min(_y, _y + _h);
    var _bottom = max(_y, _y + _h);

    return _point.x >= _left
        && _point.x <= _right
        && _point.y >= _top
        && _point.y <= _bottom;
}

function scr_android_controls_menu_active() {
    if (variable_global_exists("start_menu_active") && global.start_menu_active) return true;
    if (variable_global_exists("world_map_paused") && global.world_map_paused) return true;
    if (variable_global_exists("is_paused") && global.is_paused) return true;
    if (instance_exists(oWorldMapPauseMenu)) {
        var _wm_pause = instance_find(oWorldMapPauseMenu, 0);
        if (_wm_pause != noone && variable_instance_exists(_wm_pause, "menu_open") && _wm_pause.menu_open) return true;
    }
    if (instance_exists(oPlay)) return true;

    return false;
}

function scr_world_level_select_pressed() {
    return scr_bind_select_pressed()
        || (variable_global_exists("key_world_jump_pressed") && global.key_world_jump_pressed);
}

function scr_world_level_bubble_player_near(_bubble, _radius) {
    if (_bubble == noone || !instance_exists(_bubble) || !instance_exists(oPlayer_world)) return false;

    var _player = instance_find(oPlayer_world, 0);
    if (_player == noone) return false;

    var _usable_radius = min(max(8, _radius), 20);
    var _closest_x = clamp(_player.x, _bubble.bbox_left, _bubble.bbox_right);
    var _closest_y = clamp(_player.y, _bubble.bbox_top, _bubble.bbox_bottom);

    if (point_distance(_player.x, _player.y, _closest_x, _closest_y) > _usable_radius) {
        return false;
    }

    if (variable_instance_exists(_player, "z") && variable_instance_exists(_bubble, "height_ground_z")) {
        var _z_offset = variable_instance_exists(_player, "floor_to_player_z") ? _player.floor_to_player_z : 200;
        var _target_z = _bubble.height_ground_z + _z_offset;
        if (abs(_player.z - _target_z) > 36) {
            return false;
        }
    }

    return true;
}

function scr_android_controls_draw_gui() {
    if (!variable_global_exists("on_android")) global.on_android = (os_type == os_android);
    if (!global.on_android) return;

    var _gui_w = display_get_gui_width();
    var _gui_h = display_get_gui_height();
    if (_gui_w <= 0) _gui_w = 1280;
    if (_gui_h <= 0) _gui_h = 720;

    var _ctrl = noone;
    if (instance_exists(oControls)) {
        _ctrl = instance_find(oControls, 0);
    }

    var _joy_x = (_ctrl != noone && variable_instance_exists(_ctrl, "android_joy_x") && _ctrl.android_joy_x > 0) ? _ctrl.android_joy_x : 140;
    var _joy_y = (_ctrl != noone && variable_instance_exists(_ctrl, "android_joy_y") && _ctrl.android_joy_y > 0) ? _ctrl.android_joy_y : _gui_h - 140;
    var _joy_r = (_ctrl != noone && variable_instance_exists(_ctrl, "android_joy_radius")) ? _ctrl.android_joy_radius : 82;
    var _joy_dx = (_ctrl != noone && variable_instance_exists(_ctrl, "android_joy_dx")) ? _ctrl.android_joy_dx : 0;
    var _joy_dy = (_ctrl != noone && variable_instance_exists(_ctrl, "android_joy_dy")) ? _ctrl.android_joy_dy : 0;

    var _jump_x = (_ctrl != noone && variable_instance_exists(_ctrl, "android_jump_x") && _ctrl.android_jump_x > 0) ? _ctrl.android_jump_x : _gui_w - 186;
    var _jump_y = (_ctrl != noone && variable_instance_exists(_ctrl, "android_jump_y") && _ctrl.android_jump_y > 0) ? _ctrl.android_jump_y : _gui_h - 92;
    var _ground_x = (_ctrl != noone && variable_instance_exists(_ctrl, "android_ground_x") && _ctrl.android_ground_x > 0) ? _ctrl.android_ground_x : _gui_w - 96;
    var _ground_y = (_ctrl != noone && variable_instance_exists(_ctrl, "android_ground_y") && _ctrl.android_ground_y > 0) ? _ctrl.android_ground_y : _gui_h - 116;
    var _attack_x = (_ctrl != noone && variable_instance_exists(_ctrl, "android_attack_x") && _ctrl.android_attack_x > 0) ? _ctrl.android_attack_x : _gui_w - 102;
    var _attack_y = (_ctrl != noone && variable_instance_exists(_ctrl, "android_attack_y") && _ctrl.android_attack_y > 0) ? _ctrl.android_attack_y : _gui_h - 224;
    var _sprint_x = (_ctrl != noone && variable_instance_exists(_ctrl, "android_sprint_x") && _ctrl.android_sprint_x > 0) ? _ctrl.android_sprint_x : _gui_w - 252;
    var _sprint_y = (_ctrl != noone && variable_instance_exists(_ctrl, "android_sprint_y") && _ctrl.android_sprint_y > 0) ? _ctrl.android_sprint_y : _gui_h - 184;
    var _switch_x = (_ctrl != noone && variable_instance_exists(_ctrl, "android_switch_x") && _ctrl.android_switch_x > 0) ? _ctrl.android_switch_x : _gui_w - 176;
    var _switch_y = (_ctrl != noone && variable_instance_exists(_ctrl, "android_switch_y") && _ctrl.android_switch_y > 0) ? _ctrl.android_switch_y : _gui_h - 330;
    var _pause_x = (_ctrl != noone && variable_instance_exists(_ctrl, "android_pause_x") && _ctrl.android_pause_x > 0) ? _ctrl.android_pause_x : 70;
    var _pause_y = (_ctrl != noone && variable_instance_exists(_ctrl, "android_pause_y") && _ctrl.android_pause_y > 0) ? _ctrl.android_pause_y : 70;
    var _button_r = (_ctrl != noone && variable_instance_exists(_ctrl, "android_button_radius")) ? _ctrl.android_button_radius : 58;

    var _jump_prev = (_ctrl != noone && variable_instance_exists(_ctrl, "android_jump_prev")) ? _ctrl.android_jump_prev : false;
    var _ground_prev = (_ctrl != noone && variable_instance_exists(_ctrl, "android_ground_prev")) ? _ctrl.android_ground_prev : false;
    var _attack_prev = (_ctrl != noone && variable_instance_exists(_ctrl, "android_attack_prev")) ? _ctrl.android_attack_prev : false;
    var _sprint_prev = (_ctrl != noone && variable_instance_exists(_ctrl, "android_sprint_prev")) ? _ctrl.android_sprint_prev : false;
    var _switch_prev = (_ctrl != noone && variable_instance_exists(_ctrl, "android_switch_prev")) ? _ctrl.android_switch_prev : false;
    var _pause_prev = (_ctrl != noone && variable_instance_exists(_ctrl, "android_pause_prev")) ? _ctrl.android_pause_prev : false;

    var _old_alpha = draw_get_alpha();
    var _old_halign = draw_get_halign();
    var _old_valign = draw_get_valign();
    var _old_color = draw_get_color();

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    gpu_set_blendmode(bm_normal);
    gpu_set_ztestenable(false);
    gpu_set_zwriteenable(false);
    gpu_set_alphatestenable(false);

    var _stick_x = _joy_x + _joy_dx * _joy_r;
    var _stick_y = _joy_y + _joy_dy * _joy_r;
    var _spr_joy_base = asset_get_index("spr_android_joystick_base");
    var _spr_joy_stick = asset_get_index("spr_android_joystick_stick");
    var _spr_sprint = asset_get_index("spr_android_btn_sprint");
    var _spr_ground = asset_get_index("spr_android_btn_ground_pound");
    var _spr_attack = asset_get_index("spr_android_btn_attack");
    var _spr_jump = asset_get_index("spr_android_btn_jump");
    var _spr_pause = asset_get_index("spr_android_btn_pause");
    var _spr_switch = asset_get_index("spr_android_btn_switch");

    if (_spr_joy_base != -1 && _spr_joy_stick != -1) {
        var _joy_scale = _joy_r / 66;
        draw_sprite_ext(_spr_joy_base, 0, _joy_x, _joy_y, _joy_scale, _joy_scale, 0, c_white, 0.86);
        draw_sprite_ext(_spr_joy_stick, 0, _stick_x, _stick_y, _joy_scale, _joy_scale, 0, c_white, 0.96);
    } else {
        draw_set_alpha(0.70);
        draw_set_color(make_color_rgb(38, 51, 79));
        draw_circle(_joy_x, _joy_y, _joy_r + 8, false);
        draw_set_alpha(0.95);
        draw_set_color(c_white);
        draw_circle(_stick_x, _stick_y, _joy_r * 0.50, false);
    }

    var _button_scale = _button_r / 48;
    var _jump_s = (_jump_prev ? 1.08 : 1) * _button_scale;
    var _ground_s = (_ground_prev ? 1.08 : 1) * _button_scale;
    var _attack_s = (_attack_prev ? 1.08 : 1) * _button_scale;
    var _sprint_s = (_sprint_prev ? 1.08 : 1) * _button_scale;
    var _switch_s = (_switch_prev ? 1.08 : 1) * _button_scale;
    var _pause_s = (_pause_prev ? 1.08 : 1) * _button_scale;

    if (_spr_pause != -1) draw_sprite_ext(_spr_pause, 0, _pause_x, _pause_y, _pause_s, _pause_s, 0, c_white, _pause_prev ? 1 : 0.88);
    else {
        draw_set_alpha(_pause_prev ? 1 : 0.82);
        draw_set_color(make_color_rgb(46, 67, 105));
        draw_circle(_pause_x, _pause_y, _button_r * (_pause_prev ? 1.08 : 1), false);
        draw_set_color(c_white);
        draw_text(_pause_x, _pause_y, "+");
    }

    if (_spr_sprint != -1) draw_sprite_ext(_spr_sprint, 0, _sprint_x, _sprint_y, _sprint_s, _sprint_s, 0, c_white, _sprint_prev ? 1 : 0.86);
    else {
        draw_set_alpha(_sprint_prev ? 1 : 0.82);
        draw_set_color(make_color_rgb(101, 212, 110));
        draw_circle(_sprint_x, _sprint_y, _button_r * (_sprint_prev ? 1.08 : 1), false);
        draw_set_color(c_white);
        draw_text(_sprint_x, _sprint_y, "RUN");
    }

    if (_spr_switch != -1) draw_sprite_ext(_spr_switch, 0, _switch_x, _switch_y, _switch_s, _switch_s, 0, c_white, _switch_prev ? 1 : 0.86);
    else {
        draw_set_alpha(_switch_prev ? 1 : 0.82);
        draw_set_color(make_color_rgb(130, 94, 230));
        draw_circle(_switch_x, _switch_y, _button_r * (_switch_prev ? 1.08 : 1), false);
        draw_set_color(c_white);
        draw_text(_switch_x, _switch_y, "SW");
    }

    if (_spr_ground != -1) draw_sprite_ext(_spr_ground, 0, _ground_x, _ground_y, _ground_s, _ground_s, 0, c_white, _ground_prev ? 1 : 0.86);
    else {
        draw_set_alpha(_ground_prev ? 1 : 0.82);
        draw_set_color(make_color_rgb(255, 154, 47));
        draw_circle(_ground_x, _ground_y, _button_r * (_ground_prev ? 1.08 : 1), false);
        draw_set_color(c_white);
        draw_text(_ground_x, _ground_y, "GP");
    }

    if (_spr_attack != -1) draw_sprite_ext(_spr_attack, 0, _attack_x, _attack_y, _attack_s, _attack_s, 0, c_white, _attack_prev ? 1 : 0.86);
    else {
        draw_set_alpha(_attack_prev ? 1 : 0.82);
        draw_set_color(make_color_rgb(255, 82, 82));
        draw_circle(_attack_x, _attack_y, _button_r * (_attack_prev ? 1.08 : 1), false);
        draw_set_color(c_white);
        draw_text(_attack_x, _attack_y, "ATK");
    }

    if (_spr_jump != -1) draw_sprite_ext(_spr_jump, 0, _jump_x, _jump_y, _jump_s, _jump_s, 0, c_white, _jump_prev ? 1 : 0.86);
    else {
        draw_set_alpha(_jump_prev ? 1 : 0.82);
        draw_set_color(make_color_rgb(63, 167, 255));
        draw_circle(_jump_x, _jump_y, _button_r * (_jump_prev ? 1.08 : 1), false);
        draw_set_color(c_white);
        draw_text(_jump_x, _jump_y, "JUMP");
    }

    draw_set_alpha(_old_alpha);
    draw_set_color(_old_color);
    draw_set_halign(_old_halign);
    draw_set_valign(_old_valign);
    gpu_set_alphatestenable(true);
    gpu_set_zwriteenable(true);
    gpu_set_ztestenable(true);
}

function scr_level_stream_enabled_room() {
    if (!variable_global_exists("level_stream_enabled")) global.level_stream_enabled = true;
    if (!global.level_stream_enabled) return false;

    if (!instance_exists(oControls)) return false;

    if (instance_exists(oPlayer_world)) return true;

    if (!instance_exists(oPlayer)) return false;
    if (!instance_exists(oCamera)) return false;

    var _room_name = room_get_name(room);
    if (string_pos("start", _room_name) > 0) return false;
    if (string_pos("save", _room_name) > 0) return false;
    if (string_pos("end_world", _room_name) > 0) return false;

    return true;
}

function scr_level_stream_activate_object_name(_name) {
    var _obj = asset_get_index(_name);
    if (_obj != -1) instance_activate_object(_obj);
}

function scr_level_stream_activate_core() {
    var _core = [
        "oControls",
        "oCamera",
        "oPlayer",
        "oDonkey_kong",
        "obj_GUI",
        "oPostProcess",
        "oWater",
        "oWaterSurface",
        "oWaterDepth",
        "oParallaxController",
        "oParallaxController_static",
        "oParallaxSea",
        "oParallaxWaterMaskLayer",
        "oSecretPassage",
        "oSecretMaskController",
        "oCursor_select_pause",
        "obj_pause_menu",
        "oFadeIn",
        "oFadeIn_pause",
        "oFadeOut",
        "oCircleTransition",
        "level_entering_animation",
        "fim"
    ];

    for (var _i = 0; _i < array_length(_core); _i++) {
        scr_level_stream_activate_object_name(_core[_i]);
    }
}

function scr_level_stream_object_is_child_of(_obj, _parent_obj) {
    if (_obj == -1 || _parent_obj == -1) return false;

    var _check = _obj;
    repeat (32) {
        if (_check == _parent_obj) return true;

        var _next = object_get_parent(_check);
        if (_next == -1 || _next == noone || _next == _check) break;
        _check = _next;
    }

    return false;
}

function scr_level_stream_object_is_enemy(_obj) {
    return scr_level_stream_object_is_child_of(_obj, asset_get_index("oEnemyParent"));
}

function scr_level_stream_static_name(_name) {
    switch (_name) {
        case "oControls":
        case "oCamera":
        case "oCamera_world":
        case "obj_camera":
        case "oPlayer":
        case "oDonkey_kong":
        case "oPlayer_world":
        case "oDonkey_kong_world":
        case "obj_GUI":
        case "Object15":
        case "oGame":
        case "oGameController":
        case "oPostProcess":
        case "oWorldMapPauseMenu":
        case "oCursor_select_pause":
        case "obj_pause_menu":
        case "oPlay":
        case "oFadeIn":
        case "oFadeIn_pause":
        case "oFadeOut":
        case "oCircleTransition":
        case "level_entering_animation":
        case "fim":
        case "oEndWorld1Results":
        case "oParallaxController":
        case "oParallaxController_static":
        case "oParallaxSea":
        case "oParallaxWaterMaskLayer":
        case "oSecretMaskController":
        case "oSecretPassage":
        case "oWater":
        case "oWaterSurface":
        case "oWaterDepth":
        case "oWall":
        case "oSemiSolid":
        case "oSlope":
        case "oSlope_l":
        case "oSlope_r":
        case "oGeyser":
        case "oVine":
        case "oLevelPipe":
        case "oLevelDoor":
        case "oTempSwitch":
        case "oRedRing":
        case "oRedCoin":
        case "oBlueCoin":
        case "piece":
        case "oStar_coin1":
        case "checkpoint":
        case "oNoDK":
        case "Brick_block":
        case "Brick_block_piece":
        case "Brick_block_vrai":
        case "oQblock":
        case "oQblock_mushroom":
        case "oQblock_vine":
        case "oOnOffBlock":
        case "oMapFog":
        case "oWater_map":
        case "floor_height":
        case "floor_limit":
            return true;
    }

    return false;
}

function scr_level_stream_copyable_var(_name) {
    if (string_copy(_name, 1, 2) == "__") return false;

    switch (_name) {
        case "id":
        case "object_index":
        case "x":
        case "y":
        case "xstart":
        case "ystart":
        case "xprevious":
        case "yprevious":
        case "bbox_left":
        case "bbox_right":
        case "bbox_top":
        case "bbox_bottom":
        case "sprite_width":
        case "sprite_height":
        case "sprite_xoffset":
        case "sprite_yoffset":
        case "layer":
        case "depth":
        case "persistent":
            return false;
    }

    if (string_pos("phy_", _name) == 1) return false;
    if (string_pos("path_", _name) == 1) return false;
    if (string_pos("timeline_", _name) == 1) return false;

    return true;
}

function scr_level_stream_capture_vars(_inst) {
    var _vars = {};
    var _names = variable_instance_get_names(_inst);

    for (var _i = 0; _i < array_length(_names); _i++) {
        var _name = _names[_i];
        if (!scr_level_stream_copyable_var(_name)) continue;

        variable_struct_set(_vars, _name, variable_instance_get(_inst, _name));
    }

    return _vars;
}

function scr_level_stream_instance_allowed(_inst) {
    if (_inst == noone || !instance_exists(_inst)) return false;
    if (variable_instance_exists(_inst, "from_temp_coin") && _inst.from_temp_coin) return false;

    var _name = object_get_name(_inst.object_index);
    if (scr_level_stream_static_name(_name)) return false;

    return true;
}

function scr_level_stream_rect_intersects(_l1, _t1, _r1, _b1, _l2, _t2, _r2, _b2) {
    return _r1 >= _l2 && _l1 <= _r2 && _b1 >= _t2 && _t1 <= _b2;
}

function scr_level_stream_instance_inside(_inst, _left, _top, _right, _bottom) {
    if (_inst == noone || !instance_exists(_inst)) return false;
    return scr_level_stream_rect_intersects(_inst.bbox_left, _inst.bbox_top, _inst.bbox_right, _inst.bbox_bottom, _left, _top, _right, _bottom);
}

function scr_level_stream_spawn_inside(_spawn, _left, _top, _right, _bottom) {
    return _spawn.x >= _left && _spawn.x <= _right && _spawn.y >= _top && _spawn.y <= _bottom;
}

function scr_level_stream_prepare_room() {
    if (variable_global_exists("level_stream_room") && global.level_stream_room == room && variable_global_exists("level_stream_spawns")) {
        return;
    }

    global.level_stream_room = room;
    global.level_stream_room_token = current_time;
    global.level_stream_spawns = [];

    var _instances = [];
    with (all) {
        array_push(_instances, id);
    }
    for (var _i = 0; _i < array_length(_instances); _i++) {
        var _inst = _instances[_i];
        if (!scr_level_stream_instance_allowed(_inst)) continue;

        var _index = array_length(global.level_stream_spawns);
        _inst.__level_stream_index = _index;
        _inst.__level_stream_token = global.level_stream_room_token;

        array_push(global.level_stream_spawns, {
            object_index: _inst.object_index,
            is_enemy: scr_level_stream_object_is_enemy(_inst.object_index),
            layer_id: _inst.layer,
            depth: _inst.depth,
            x: _inst.x,
            y: _inst.y,
            image_xscale: _inst.image_xscale,
            image_yscale: _inst.image_yscale,
            image_angle: _inst.image_angle,
            image_alpha: _inst.image_alpha,
            image_blend: _inst.image_blend,
            sprite_index: _inst.sprite_index,
            image_index: _inst.image_index,
            image_speed: _inst.image_speed,
            vars: scr_level_stream_capture_vars(_inst),
            inst: _inst,
            unloaded: false
        });
    }
}

function scr_level_stream_create_from_spawn(_spawn, _index) {
    var _inst = noone;

    if (layer_exists(_spawn.layer_id)) {
        _inst = instance_create_layer(_spawn.x, _spawn.y, _spawn.layer_id, _spawn.object_index, _spawn.vars);
    } else {
        _inst = instance_create_depth(_spawn.x, _spawn.y, _spawn.depth, _spawn.object_index, _spawn.vars);
    }

    if (_inst != noone) {
        _inst.image_xscale = _spawn.image_xscale;
        _inst.image_yscale = _spawn.image_yscale;
        _inst.image_angle = _spawn.image_angle;
        _inst.image_alpha = _spawn.image_alpha;
        _inst.image_blend = _spawn.image_blend;
        _inst.sprite_index = _spawn.sprite_index;
        _inst.image_index = _spawn.image_index;
        _inst.image_speed = _spawn.image_speed;
        _inst.__level_stream_index = _index;
        _inst.__level_stream_token = global.level_stream_room_token;
    }

    return _inst;
}

function scr_level_stream_cleanup_unsnapped(_left, _top, _right, _bottom) {
    var _instances = [];
    with (all) {
        array_push(_instances, id);
    }
    for (var _i = array_length(_instances) - 1; _i >= 0; _i--) {
        var _inst = _instances[_i];
        if (!scr_level_stream_instance_allowed(_inst)) continue;

        var _has_token = variable_instance_exists(_inst, "__level_stream_token")
            && _inst.__level_stream_token == global.level_stream_room_token;

        if (!_has_token && !scr_level_stream_instance_inside(_inst, _left, _top, _right, _bottom)) {
            with (_inst) instance_destroy();
        }
    }
}

function scr_level_stream_step() {
    if (!scr_level_stream_enabled_room()) {
        global.level_stream_was_active = false;
        return;
    }

    if (!view_enabled || array_length(view_camera) <= 0 || !camera_exists(view_camera[0])) return;

    var _is_world_map = instance_exists(oPlayer_world);

    if (!variable_global_exists("level_stream_margin_x")) global.level_stream_margin_x = _is_world_map ? (os_type == os_switch ? 780 : 1500) : 480;
    if (!variable_global_exists("level_stream_margin_y")) global.level_stream_margin_y = _is_world_map ? (os_type == os_switch ? 780 : 1500) : 320;

    scr_level_stream_prepare_room();

    var _cam = view_camera[0];
    var _vx = camera_get_view_x(_cam);
    var _vy = camera_get_view_y(_cam);
    var _vw = camera_get_view_width(_cam);
    var _vh = camera_get_view_height(_cam);

    var _mx = max(0, global.level_stream_margin_x);
    var _my = max(0, global.level_stream_margin_y);

    var _left = floor(max(0, _vx - _mx));
    var _top = floor(max(0, _vy - _my));
    var _right = ceil(min(room_width, _vx + _vw + _mx));
    var _bottom = ceil(min(room_height, _vy + _vh + _my));

    var _tick_mod = _is_world_map ? 3 : (os_type == os_switch ? 2 : 1);
    if (_tick_mod > 1) {
        if (!variable_global_exists("level_stream_tick")) global.level_stream_tick = 0;
        global.level_stream_tick = (global.level_stream_tick + 1) % _tick_mod;
        if (global.level_stream_tick != 0) {
            global.level_stream_was_active = true;
            global.level_stream_left = _left;
            global.level_stream_top = _top;
            global.level_stream_right = _right;
            global.level_stream_bottom = _bottom;
            return;
        }
    }

    // Enemy handling: destroy when off-screen, respawn from snapshot on return
    if (!_is_world_map && variable_global_exists("level_stream_spawns")) {
        var _spawns = global.level_stream_spawns;
        var _respawn_left = _vx + 32;
        var _respawn_top = _vy + 32;
        var _respawn_right = _vx + _vw - 32;
        var _respawn_bottom = _vy + _vh - 32;

        for (var _si = 0; _si < array_length(_spawns); _si++) {
            var _spawn = _spawns[_si];
            if (!_spawn.is_enemy) continue;

            var _alive = _spawn.inst != noone && instance_exists(_spawn.inst);
            var _spawn_in_view = _spawn.x >= _vx && _spawn.x <= _vx + _vw && _spawn.y >= _vy && _spawn.y <= _vy + _vh;
            var _spawn_in_respawn = _spawn.x >= _respawn_left && _spawn.x <= _respawn_right && _spawn.y >= _respawn_top && _spawn.y <= _respawn_bottom;

            if (_alive) {
                if (!_spawn_in_view) {
                    with (_spawn.inst) instance_destroy();
                    _spawn.inst = noone;
                } else {
                    instance_activate_object(_spawn.inst);
                }
            } else if (!_spawn_in_view && _spawn.inst != noone) {
                _spawn.inst = noone;
            }

            if (_spawn.inst == noone && _spawn_in_respawn) {
                _spawn.inst = scr_level_stream_create_from_spawn(_spawn, _si);
            }
        }
    }

    // Non-enemy objects: deactivate/activate based on large margin
    var _instances = [];
    with (all) {
        array_push(_instances, id);
    }
    for (var _i = array_length(_instances) - 1; _i >= 0; _i--) {
        var _inst = _instances[_i];
        if (_inst == noone || !instance_exists(_inst)) continue;

        var _name = object_get_name(_inst.object_index);
        if (scr_level_stream_static_name(_name)) continue;
        if (scr_level_stream_object_is_enemy(_inst.object_index)) continue;

        if (scr_level_stream_instance_inside(_inst, _left, _top, _right, _bottom)) {
            instance_activate_object(_inst);
        } else {
            instance_deactivate_object(_inst, false);
        }
    }

    global.level_stream_was_active = true;
    global.level_stream_left = _left;
    global.level_stream_top = _top;
    global.level_stream_right = _right;
    global.level_stream_bottom = _bottom;
}

function scr_speed_trail_ensure_mario() {
    if (!variable_instance_exists(id, "speed_trail_enabled")) speed_trail_enabled = true;
    if (!variable_instance_exists(id, "speed_trail_frames")) speed_trail_frames = [];
    if (!variable_instance_exists(id, "speed_trail_timer")) speed_trail_timer = 0;
    if (!variable_instance_exists(id, "speed_trail_min_speed")) speed_trail_min_speed = 2.7;
    if (!variable_instance_exists(id, "speed_trail_spawn_interval")) speed_trail_spawn_interval = 5;
    if (!variable_instance_exists(id, "speed_trail_life")) speed_trail_life = 20;
    if (!variable_instance_exists(id, "speed_trail_max_frames")) speed_trail_max_frames = 6;
    if (!variable_instance_exists(id, "speed_trail_alpha")) speed_trail_alpha = 0.42;
    if (!variable_instance_exists(id, "speed_trail_colour")) speed_trail_colour = make_color_rgb(255, 150, 150);
}

function scr_speed_trail_step_mario() {
    scr_speed_trail_ensure_mario();

    for (var _i = array_length(speed_trail_frames) - 1; _i >= 0; _i--) {
        var _frame = speed_trail_frames[_i];
        _frame.life -= 1;

        if (_frame.life <= 0) {
            array_delete(speed_trail_frames, _i, 1);
        } else {
            speed_trail_frames[_i] = _frame;
        }
    }

    if (!speed_trail_enabled) {
        speed_trail_timer = 0;
        return;
    }

    if (speed_trail_timer > 0) speed_trail_timer--;

    var _dead = variable_global_exists("player_dead") && global.player_dead;
    var _water_full = variable_instance_exists(id, "water_full") && water_full;
    var _pipe_busy = variable_instance_exists(id, "pipe_state") && pipe_state != "" && pipe_state != "none";
    var _is_dive_trail = air_attack_type == "dive";
    var _is_ground_pound_trail = air_attack_type == "ground_pound";
    var _attack_trail_allowed = _is_dive_trail || _is_ground_pound_trail;
    var _blocked_air_attack = air_attack_type != "" && !_attack_trail_allowed;
    var _dive_ground_slide = variable_instance_exists(id, "dive_ground_slide") && dive_ground_slide;
    var _bad_state = _dead
        || _water_full
        || is_climbing
        || in_barrel
        || is_hammer_attacking
        || _blocked_air_attack
        || _dive_ground_slide
        || _pipe_busy;

    var _move_limit = variable_instance_exists(id, "moveSpd") ? moveSpd : speed_trail_min_speed;
    var _target_speed = max(speed_trail_min_speed, _move_limit - 0.06);
    var _horizontal_speed = abs(xspd);
    if (variable_instance_exists(id, "wanted_xspd")) _horizontal_speed = max(_horizontal_speed, abs(wanted_xspd));
    if (_is_dive_trail && variable_instance_exists(id, "dive_hspd")) _horizontal_speed = max(_horizontal_speed, abs(dive_hspd));
    var _vertical_speed = max(abs(yspd), variable_instance_exists(id, "wanted_yspd") ? abs(wanted_yspd) : 0);

    var _at_max_speed = !_bad_state
        && (
            _horizontal_speed >= _target_speed
            || (_is_ground_pound_trail && !on_ground && _vertical_speed >= 0.6)
        );

    if (!_at_max_speed || speed_trail_timer > 0) {
        return;
    }

    var _draw_angle = image_angle;
    if (air_attack_type == "ground_pound") _draw_angle = ground_pound_draw_angle;
    else if (air_attack_type == "dive") _draw_angle = variable_instance_exists(id, "dive_draw_angle") ? dive_draw_angle : 0;
    else if (dive_ground_slide || rolling_after_barrel || (variable_instance_exists(id, "slide_boost_jump") && slide_boost_jump)) _draw_angle = roll_draw_angle;

    array_push(speed_trail_frames, {
        x: x,
        y: y,
        spr: sprite_index,
        img: image_index,
        xs: image_xscale,
        ys: image_yscale,
        angle: _draw_angle,
        life: speed_trail_life,
        max_life: speed_trail_life
    });

    while (array_length(speed_trail_frames) > speed_trail_max_frames) {
        array_delete(speed_trail_frames, 0, 1);
    }

    speed_trail_timer = max(1, round(speed_trail_spawn_interval));
}

function scr_speed_trail_draw_mario(_base_alpha) {
    scr_speed_trail_ensure_mario();
    if (is_undefined(_base_alpha)) _base_alpha = 1;

    var _count = array_length(speed_trail_frames);
    if (_count <= 0) return;

    var _alpha_base = speed_trail_alpha * _base_alpha;

    for (var _i = 0; _i < _count; _i++) {
        var _frame = speed_trail_frames[_i];
        var _life_ratio = clamp(_frame.life / max(1, _frame.max_life), 0, 1);
        var _alpha = _alpha_base * _life_ratio;

        if (_alpha <= 0) continue;

        draw_sprite_ext(
            _frame.spr,
            _frame.img,
            _frame.x,
            _frame.y,
            _frame.xs,
            _frame.ys,
            _frame.angle,
            c_red,
            _alpha
        );
    }
}

function scr_level_bubble_draw_preview(_preview_sprite, _height_offset = 60, _fade_speed = 0.06) {
    if (!instance_exists(oPlayer_world)) return;
    if (!instance_exists(obj_camera)) return;

    if (!variable_instance_exists(id, "preview_alpha")) preview_alpha = 0;

    var _near = scr_world_level_bubble_player_near(id, 96);

    if (_near) {
        preview_alpha = min(1, preview_alpha + _fade_speed);
    } else {
        preview_alpha = max(0, preview_alpha - _fade_speed);
    }

    if (preview_alpha <= 0) return;

    var _cam = obj_camera;

    var _distance_xy = _cam.cam_distance_xy;
    var _distance_z = _cam.cam_distance_z;
    var _angle_x = _cam.cam_angle_x;

    var _map_t = variable_global_exists("map_view_active") ? global.map_view_active : false;
    if (_map_t) {
        _distance_xy = _cam.map_view_distance_xy;
        _distance_z = _cam.map_view_distance_z;
        _angle_x = _cam.map_view_angle_x;
    }

    var _from_x = _cam.from_x;
    var _from_y = _cam.from_y;
    var _from_z = _cam.from_z;

    var _cam_x = _from_x;
    var _cam_y = _from_y + _distance_xy;
    var _cam_z = _from_z + _distance_z;

    var _look_x = _from_x;
    var _look_y = _from_y;
    var _look_z = _cam_z + tan(degtorad(_angle_x)) * _distance_xy;

    var _bz = scr_map3d_get_z(id);
    var _wx = x;
    var _wy = y;
    var _wz = _bz + _height_offset;

    var _view_mat = matrix_build_lookat(
        _cam_x, _cam_y, _cam_z,
        _look_x, _look_y, _look_z,
        0, 0, 1
    );

    var _proj_mat = _cam.proj_mat;

    var _vp = matrix_multiply(_view_mat, _proj_mat);

    var _v = matrix_transform_vertex(_vp, _wx, _wy, _wz, 1);

    var _ndc_x = _v[0] / _v[3];
    var _ndc_y = _v[1] / _v[3];

    var _scr_x = (_ndc_x * 0.5 + 0.5) * global.res_w;
    var _scr_y = (-_ndc_y * 0.5 + 0.5) * global.res_h;

    var _spr_w = sprite_get_width(_preview_sprite);
    var _spr_h = sprite_get_height(_preview_sprite);
    var _draw_w = 160;
    var _draw_h = _draw_w * (_spr_h / _spr_w);

    draw_sprite_ext(_preview_sprite, 0, _scr_x, _scr_y - 20, _draw_w / _spr_w, _draw_h / _spr_h, 0, c_white, preview_alpha);
}
