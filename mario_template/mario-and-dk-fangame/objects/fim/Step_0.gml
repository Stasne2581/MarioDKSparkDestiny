var p = instance_find(oPlayer, 0);
var dk = instance_exists(oDonkey_kong) ? instance_find(oDonkey_kong, 0) : noone;

function fim_bind_is_gamepad(_bind) {
    return _bind >= 1000 && _bind < 2000;
}

function fim_bind_button(_bind) {
    return _bind - 1000;
}

function fim_bind_check_pressed(_bind) {
    if (_bind <= 0 || _bind == vk_anykey) return false;

    if (_bind >= 2000 && _bind < 2004) return false;

    if (fim_bind_is_gamepad(_bind)) {
        return scr_gamepad_button_check_pressed(fim_bind_button(_bind));
    }

    return keyboard_check_pressed(_bind);
}

function fim_bind_check_held(_bind) {
    if (_bind <= 0 || _bind == vk_anykey) return false;

    if (fim_bind_is_gamepad(_bind)) {
        return scr_gamepad_button_check(fim_bind_button(_bind));
    }

    return keyboard_check(_bind);
}

if (local_results_active) {
    local_results_show_timer++;

    if (!local_results_saved) {
        var _level_index_save = variable_global_exists("end_world_level_index") ? global.end_world_level_index : -1;

        if (
            _level_index_save >= 0
            && variable_global_exists("level_completed")
            && is_array(global.level_completed)
            && _level_index_save < array_length(global.level_completed)
        ) {
            global.level_completed[_level_index_save] = 2;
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

        local_results_saved = true;
    }

    if (local_results_phase == 0) {
        var _select_bind = variable_global_exists("bind_select") ? global.bind_select : ord("Z");
        var _select_held = fim_bind_check_held(_select_bind);
        var _select_pressed = fim_bind_check_pressed(_select_bind);

        if (!fim_bind_is_gamepad(_select_bind)) {
            var _gp_select = variable_global_exists("bind_gp_select") ? global.bind_gp_select : -1;
            if (_gp_select >= 1000 && _gp_select < 2000) {
                _select_held = _select_held || fim_bind_check_held(_gp_select);
                _select_pressed = _select_pressed || fim_bind_check_pressed(_gp_select);
            } else {
                _select_held = _select_held || scr_gamepad_button_check(gp_face1);
                _select_pressed = _select_pressed || scr_gamepad_button_check_pressed(gp_face1);
            }
        }

        if (local_results_select_wait_release) {
            if (!_select_held) {
                local_results_select_wait_release = false;
            }

            _select_pressed = false;
        }

        if (local_results_show_timer >= local_results_skip_delay && _select_pressed) {
            local_results_phase = 1;
            local_results_phase_timer = 0;

            if (local_results_music != -1) {
                audio_sound_gain(local_results_music, 0, round(local_results_fadeout_time * 1000 / room_speed));
            }
        }
    } else {
        local_results_phase_timer++;

        if (local_results_phase_timer >= local_results_fadeout_time) {
            if (local_results_music != -1) {
                audio_stop_sound(local_results_music);
            }

            room_goto(worldmap1);
        }
    }

    exit;
}

if (!activated) {
    end_timer++;

    if (end_timer >= end_speed) {
        end_timer = 0;
        endd++;

        if (endd >= end_max) {
            endd = 0;
        }
    }

    image_index = endd;

    if (place_meeting(x, y, oPlayer) || place_meeting(x, y, oDonkey_kong)) {
        activated = true;
        used = true;
        depth = -1000000;
        image_speed = 0;

        var _level_index = get_level_index();
        if (_level_index >= 0) {
            global.current_level = _level_index;
        } else if (variable_global_exists("current_level")) {
            _level_index = global.current_level;
        }

        var _star_flags = [0, 0, 0];
        var _star_count = 0;

        if (
            _level_index >= 0
            && variable_global_exists("level_stars")
            && is_array(global.level_stars)
            && array_length(global.level_stars) > _level_index
        ) {
            var _level_stars = global.level_stars[_level_index];

            if (is_array(_level_stars)) {
                for (var _star_i = 0; _star_i < 3; _star_i++) {
                    var _star_taken = (_star_i < array_length(_level_stars)) && _level_stars[_star_i] == 1;
                    _star_flags[_star_i] = _star_taken ? 1 : 0;
                    _star_count += _star_taken ? 1 : 0;
                }
            } else if (is_real(_level_stars)) {
                _star_count = clamp(floor(_level_stars), 0, 3);

                for (var _count_i = 0; _count_i < _star_count; _count_i++) {
                    _star_flags[_count_i] = 1;
                }
            }
        }

        var _coins_now = variable_global_exists("coins") ? global.coins : 0;
        var _coin_start = variable_global_exists("level_run_coin_start") ? global.level_run_coin_start : _coins_now;
        var _coin_count = max(0, _coins_now - _coin_start);
        var _death_count = variable_global_exists("level_run_deaths") ? max(0, global.level_run_deaths) : 0;

        global.end_world_ready = true;
        global.end_world_source_room = room;
        global.end_world_level_index = _level_index;
        global.end_world_star_flags = _star_flags;
        global.end_world_star_count = _star_count;
        global.end_world_coin_count = _coin_count;
        global.end_world_death_count = _death_count;
        global.end_world_fx_seed = irandom(100000);
        global.last_level = room;

        transition_timer = 0;
    }

    exit;
}

transition_timer++;

if (p != noone) {
    p.can_move = false;
    p.canmove = false;
    if (variable_instance_exists(p, "xspd")) p.xspd *= slowmo_damp;
    if (variable_instance_exists(p, "yspd")) p.yspd *= slowmo_damp;
    if (variable_instance_exists(p, "wanted_xspd")) p.wanted_xspd *= slowmo_damp;
    if (variable_instance_exists(p, "wanted_yspd")) p.wanted_yspd *= slowmo_damp;
    p.image_speed = max(0.04, p.image_speed * 0.86);
}

if (dk != noone) {
    if (variable_instance_exists(dk, "dk_can_move")) dk.dk_can_move = false;
    if (variable_instance_exists(dk, "can_move")) dk.can_move = false;
    if (variable_instance_exists(dk, "xspd")) dk.xspd *= slowmo_damp;
    if (variable_instance_exists(dk, "yspd")) dk.yspd *= slowmo_damp;
    if (variable_instance_exists(dk, "wanted_xspd")) dk.wanted_xspd *= slowmo_damp;
    if (variable_instance_exists(dk, "wanted_yspd")) dk.wanted_yspd *= slowmo_damp;
    dk.image_speed = max(0.04, dk.image_speed * 0.86);
}

if (variable_global_exists("camera_zoom_target")) {
    global.camera_zoom_target = lerp(global.camera_zoom_target, 1, 0.08);
}

if (transition_timer >= fade_time + black_hold_time) {
    if (!end_room_started) {
        end_room_started = true;
        end_room_fallback_timer = 0;
        audio_stop_all();

        var _end_room = asset_get_index("room_end_world_1");

        if (_end_room >= 0) {
            room_goto(_end_room);
        } else {
            var _result_object = asset_get_index("oEndWorld1Results");

            if (_result_object >= 0) {
                instance_create_depth(0, 0, -1000000, _result_object);
                instance_destroy();
            } else {
                display_set_gui_size(1366, 768);
                local_results_active = true;
                local_results_show_timer = 0;
                local_results_phase = 0;
                local_results_phase_timer = 0;
                local_results_select_wait_release = true;
                local_results_saved = false;

                var _result_music_asset = asset_get_index("Level_Results");
                if (_result_music_asset >= 0) {
                    local_results_music = audio_play_sound(_result_music_asset, 1, true);
                    audio_sound_gain(local_results_music, 1, 0);
                }
            }
        }
    } else {
        end_room_fallback_timer++;

        if (end_room_fallback_timer > 8) {
            var _fallback_object = asset_get_index("oEndWorld1Results");

            if (_fallback_object >= 0) {
                if (!instance_exists(_fallback_object)) {
                    instance_create_depth(0, 0, -1000000, _fallback_object);
                }

                instance_destroy();
            } else {
                display_set_gui_size(1366, 768);
                local_results_active = true;
                local_results_show_timer = 0;
                local_results_phase = 0;
                local_results_phase_timer = 0;
                local_results_select_wait_release = true;
                local_results_saved = false;

                var _fallback_music_asset = asset_get_index("Level_Results");
                if (_fallback_music_asset >= 0) {
                    local_results_music = audio_play_sound(_fallback_music_asset, 1, true);
                    audio_sound_gain(local_results_music, 1, 0);
                }
            }
        }
    }
}
