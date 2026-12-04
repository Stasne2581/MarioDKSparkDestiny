
scr_room_music_ensure_globals();

var _same_music = variable_global_exists("room_music_above_asset") && global.room_music_above_asset == beach_song;

if (!_same_music) {
    scr_room_music_stop_current();
}

if (!_same_music || !scr_audio_sound_valid(global.music_above) || !audio_is_playing(global.music_above)) {
    global.music_above = audio_play_sound(beach_song, 1, true);
}
audio_sound_gain(global.music_above, 0.7, 0);

if (!_same_music || !scr_audio_sound_valid(global.music_under) || !audio_is_playing(global.music_under)) {
    global.music_under = audio_play_sound(kirby_beach_underwater, 1, true);
}
audio_sound_gain(global.music_under, 0, 0);

if (!_same_music || !scr_audio_sound_valid(global.water_ambient) || !audio_is_playing(global.water_ambient)) {
    global.water_ambient = audio_play_sound(water_waves_bgs, 2, true);
}
audio_sound_gain(global.water_ambient, 3, 0);

global.rain_above = -1;
global.rain_under = -1;
global.room_music_above_asset = beach_song;
global.room_music_under_asset = kirby_beach_underwater;
global.room_water_ambient_asset = water_waves_bgs;
global.room_rain_above_asset = -1;
global.room_rain_under_asset = -1;
