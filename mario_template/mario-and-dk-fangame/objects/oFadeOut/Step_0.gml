if (!variable_global_exists("start_menu_fade_out_active") || !global.start_menu_fade_out_active) {
    image_index = 0;
    image_speed = 0;
    visible = false;
    fade_started = false;
    fade_audio_done = false;
    exit;
}

visible = true;

if (!fade_started) {
    image_index = 0;
    image_speed = 1.5;
    fade_started = true;
}

if (!fade_audio_done) {
    if (asset_get_index("title_theme") != -1) {
        audio_stop_sound(title_theme);
    }
    fade_audio_done = true;
}

if (image_index >= image_number - 1) {
    audio_play_sound(world1theme, 0.1, true, 2);
    global.start_menu_fade_out_active = false;
    instance_destroy();
}
