// --- Détection pause ---
var pause_pressed =
    keyboard_check_pressed(vk_escape)
    || (variable_global_exists("key_pause_pressed") && global.key_pause_pressed)
    || scr_gamepad_button_check_pressed(gp_start);

if (pause_pressed && global.is_paused && instance_exists(oCursor_select_pause)) {
    var _pause_cursor = instance_find(oCursor_select_pause, 0);
    if (_pause_cursor != noone
        && variable_instance_exists(_pause_cursor, "menu_state")
        && _pause_cursor.menu_state != "main") {
        pause_pressed = false;
    } else if (_pause_cursor != noone) {
        _pause_cursor.pause_close_requested = true;
        pause_pressed = false;
    }
}

// --- Gestion appui pause ---
if (pause_pressed) {
    global.is_paused = !global.is_paused;

    if (global.is_paused) {
        // 🔊 Jouer le son d'entrée du menu (volume normal)
        audio_play_sound(pause_menu_enter, 100, false);
        
        // 🔉 Baisse immédiate de la musique
        scr_game_options_apply_audio(0.3);

        

    } else {
        // 🔉 Remet la musique à son volume normal
        scr_game_options_apply_audio(1);

        // 🔊 Jouer le son de sortie du menu (volume normal)
        audio_play_sound(pause_menu_exit, 1, false);
    }
}
