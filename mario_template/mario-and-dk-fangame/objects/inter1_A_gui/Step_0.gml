switch (state) {

    // --- FADE IN ---
    case 0:
        fade_alpha += fade_speed;
        if (fade_alpha >= 1) {
            fade_alpha = 1;
            state = 1;
        }
        break;

    // --- AFFICHAGE ---
    case 1:
        timer++;
        if (timer >= display_time) {
            state = 2;
        }
        break;

    // --- FADE OUT ---
    case 2:
        fade_alpha -= fade_speed;

        // 🔉 diminue progressivement la musique
        music_volume = max(music_volume - 0.02, 0);
        scr_game_options_apply_audio(music_volume);

        if (fade_alpha <= 0) {
            fade_alpha = 0;
            scr_game_options_apply_audio(1); // reset volume
            room_goto(target_room);
        }
        break;
}
