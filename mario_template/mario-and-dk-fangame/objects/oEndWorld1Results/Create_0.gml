show_timer = 0;
phase = 0;
phase_timer = 0;

display_set_gui_size(1366, 768);

intro_fade_time = max(1, round(room_speed * 0.55));
skip_delay = max(1, round(room_speed * 1.2));
fadeout_time = max(1, round(room_speed * 0.65));
select_wait_release = true;

result_level_index = variable_global_exists("end_world_level_index") ? global.end_world_level_index : -1;
result_star_flags = [0, 0, 0];
result_star_count = variable_global_exists("end_world_star_count") ? global.end_world_star_count : 0;
result_coin_count = variable_global_exists("end_world_coin_count") ? global.end_world_coin_count : 0;
result_death_count = variable_global_exists("end_world_death_count") ? global.end_world_death_count : 0;
result_fx_seed = variable_global_exists("end_world_fx_seed") ? global.end_world_fx_seed : irandom(100000);

if (variable_global_exists("end_world_star_flags") && is_array(global.end_world_star_flags)) {
    for (var _i = 0; _i < 3; _i++) {
        result_star_flags[_i] = (_i < array_length(global.end_world_star_flags)) ? global.end_world_star_flags[_i] : 0;
    }
}

if (result_level_index < 0 && variable_global_exists("current_level")) {
    result_level_index = global.current_level;
}

result_saved = false;

audio_stop_all();
result_music = audio_play_sound(Level_Results, 1, true);
result_music_gain = 1;
audio_sound_gain(result_music, result_music_gain, 0);
