show_timer++;

function end_world_bind_is_gamepad(_bind) {
    return _bind >= 1000 && _bind < 2000;
}

function end_world_bind_button(_bind) {
    return _bind - 1000;
}

function end_world_bind_check_pressed(_bind) {
    if (_bind <= 0 || _bind == vk_anykey) return false;

    if (_bind >= 2000 && _bind < 2004) return false;

    if (end_world_bind_is_gamepad(_bind)) {
        return scr_gamepad_button_check_pressed(end_world_bind_button(_bind));
    }

    return keyboard_check_pressed(_bind);
}

function end_world_bind_check_held(_bind) {
    if (_bind <= 0 || _bind == vk_anykey) return false;

    if (end_world_bind_is_gamepad(_bind)) {
        return scr_gamepad_button_check(end_world_bind_button(_bind));
    }

    return keyboard_check(_bind);
}

if (!result_saved) {
    if (
        result_level_index >= 0
        && variable_global_exists("level_completed")
        && is_array(global.level_completed)
        && result_level_index < array_length(global.level_completed)
    ) {
        global.level_completed[result_level_index] = 2;
    }

    global.checkpoint_active = false;
    global.level_run_finished = true;

    var _save_slot = variable_global_exists("current_save_slot") ? global.current_save_slot : 1;
    global.current_save_slot = _save_slot;

    if (os_type == os_switch) {
        save_game_switch(_save_slot);
    } else {
        save_game(_save_slot);
    }

    result_saved = true;
}

if (phase == 0) {
    var _select_bind = variable_global_exists("bind_select") ? global.bind_select : ord("Z");
    var _select_held = end_world_bind_check_held(_select_bind);
    var _select_pressed = end_world_bind_check_pressed(_select_bind);

    if (!end_world_bind_is_gamepad(_select_bind)) {
        var _gp_select = variable_global_exists("bind_gp_select") ? global.bind_gp_select : -1;
        if (_gp_select >= 1000 && _gp_select < 2000) {
            _select_held = _select_held || end_world_bind_check_held(_gp_select);
            _select_pressed = _select_pressed || end_world_bind_check_pressed(_gp_select);
        } else {
            _select_held = _select_held || scr_gamepad_button_check(gp_face1);
            _select_pressed = _select_pressed || scr_gamepad_button_check_pressed(gp_face1);
        }
    }

    if (select_wait_release) {
        if (!_select_held) {
            select_wait_release = false;
        }

        _select_pressed = false;
    }

    if (show_timer >= skip_delay && _select_pressed) {
        phase = 1;
        phase_timer = 0;
        audio_sound_gain(result_music, 0, round(fadeout_time * 1000 / room_speed));
    }
} else {
    phase_timer++;
    result_music_gain = max(0, 1 - phase_timer / fadeout_time);

    if (phase_timer >= fadeout_time) {
        audio_stop_sound(result_music);
        room_goto(worldmap1);
    }
}
