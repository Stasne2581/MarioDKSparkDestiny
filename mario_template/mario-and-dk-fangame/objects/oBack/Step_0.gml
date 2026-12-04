backKey = scr_bind_back_pressed();

if backKey {
        audio_play_sound(other_menu_switch, 2, false);
        room_goto(game_start)
    }