if (!variable_global_exists("temp_switch_timer")) global.temp_switch_timer = 0;
if (!variable_global_exists("temp_switch_tick")) global.temp_switch_tick = -1;
if (!variable_global_exists("temp_switch_music_paused")) global.temp_switch_music_paused = false;
if (!variable_global_exists("temp_switch_paused_music_above")) global.temp_switch_paused_music_above = false;
if (!variable_global_exists("temp_switch_paused_music_under")) global.temp_switch_paused_music_under = false;
if (!variable_global_exists("temp_switch_sound_id")) global.temp_switch_sound_id = noone;

var _tick = floor(current_time / max(1, 1000 / room_speed));
if (global.temp_switch_tick != _tick) {
    global.temp_switch_tick = _tick;
    if (global.temp_switch_timer > 0 && global.temp_switch_sound_id == noone) global.temp_switch_timer--;
}

if (global.temp_switch_timer > 0 && global.temp_switch_sound_id != noone) {
    if (audio_is_playing(global.temp_switch_sound_id)) {
        global.temp_switch_timer = max(global.temp_switch_timer, 1);
    } else {
        global.temp_switch_timer = 0;
    }
}

if (global.temp_switch_timer <= 0 && global.temp_switch_music_paused) {
    if (global.temp_switch_paused_music_above && scr_audio_sound_valid(global.music_above)) audio_resume_sound(global.music_above);
    if (global.temp_switch_paused_music_under && scr_audio_sound_valid(global.music_under)) audio_resume_sound(global.music_under);

    global.temp_switch_music_paused = false;
    global.temp_switch_paused_music_above = false;
    global.temp_switch_paused_music_under = false;
    global.temp_switch_sound_id = noone;
}

if (pressed_flash > 0) pressed_flash--;
if (switch_cooldown > 0) switch_cooldown--;

var _pressed = place_meeting(x, y, oPlayer) || place_meeting(x, y, oDonkey_kong);
if (!switch_used && _pressed && switch_cooldown <= 0 && global.temp_switch_timer <= 0) {
    switch_used = true;
    visible = false;

    var _timer_frames = max(1, round(duration_seconds * room_speed));
    var _timer_sound = asset_get_index("P_timer");
    if (_timer_sound != -1) {
        _timer_frames = max(1, ceil(audio_sound_length(_timer_sound) * room_speed));
        global.temp_switch_sound_id = audio_play_sound(_timer_sound, 2, false);
    } else {
        var _snd = asset_get_index("switch_sound");
        if (_snd == -1) _snd = asset_get_index("switch_button_sound");
        if (_snd != -1) audio_play_sound(_snd, 2, false);
        global.temp_switch_sound_id = noone;
    }

    global.temp_switch_timer = _timer_frames;
    pressed_flash = max(1, round(room_speed * 0.18));
    switch_cooldown = global.temp_switch_timer + max(1, round(room_speed * 0.2));

    if (!global.temp_switch_music_paused) {
        scr_room_music_ensure_globals();

        global.temp_switch_paused_music_above = scr_audio_sound_valid(global.music_above) && audio_is_playing(global.music_above);
        global.temp_switch_paused_music_under = scr_audio_sound_valid(global.music_under) && audio_is_playing(global.music_under);

        if (global.temp_switch_paused_music_above) audio_pause_sound(global.music_above);
        if (global.temp_switch_paused_music_under) audio_pause_sound(global.music_under);

        global.temp_switch_music_paused = true;
    }
}

if (!switch_used) {
    image_blend = (global.temp_switch_timer > 0) ? c_aqua : c_white;
    image_alpha = (pressed_flash > 0) ? 0.75 : 1;
}
