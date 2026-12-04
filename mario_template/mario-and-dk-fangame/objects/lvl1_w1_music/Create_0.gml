
scr_room_music_ensure_globals();

var _same_music = variable_global_exists("room_music_above_asset") && global.room_music_above_asset == deep_keep;

if (!_same_music) {
    scr_room_music_stop_current();
}

if (!_same_music || !scr_audio_sound_valid(global.music_above) || !audio_is_playing(global.music_above)) {
    global.music_above = audio_play_sound(deep_keep, 2, true);
}
audio_sound_gain(global.music_above, 2, 0);

if (!_same_music || !scr_audio_sound_valid(global.music_under) || !audio_is_playing(global.music_under)) {
    global.music_under = audio_play_sound(deep_keep_underwater, 2, true);
}
audio_sound_gain(global.music_under, 0, 0);

if (!_same_music || !scr_audio_sound_valid(global.water_ambient) || !audio_is_playing(global.water_ambient)) {
    global.water_ambient = audio_play_sound(water_waves_bgs, 3, true);
}
audio_sound_gain(global.water_ambient, 3, 0);

if (!_same_music || !scr_audio_sound_valid(global.rain_above) || !audio_is_playing(global.rain_above)) {
    global.rain_above = audio_play_sound(rain_sfx, 2, true);
}
audio_sound_gain(global.rain_above, 2, 0);

if (!_same_music || !scr_audio_sound_valid(global.rain_under) || !audio_is_playing(global.rain_under)) {
    global.rain_under = audio_play_sound(rain_sfx_underwater, 2, true);
}
audio_sound_gain(global.rain_under, 0, 0);

global.room_music_above_asset = deep_keep;
global.room_music_under_asset = deep_keep_underwater;
global.room_water_ambient_asset = water_waves_bgs;
global.room_rain_above_asset = rain_sfx;
global.room_rain_under_asset = rain_sfx_underwater;
