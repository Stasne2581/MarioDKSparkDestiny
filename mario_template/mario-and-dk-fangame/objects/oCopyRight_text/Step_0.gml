if keyboard_check_pressed(ord("G")) {
    global.start_menu_intro_flash = true;
    room_goto(game_start)
}

// Skip copyright with select button
if (state < 6 && scr_bind_select_pressed()) {
    audio_stop_all();
    global.start_menu_intro_flash = true;
    room_goto(game_start);
}

switch (state) {
    
    case 0: // Fade-in du premier texte
        alpha_text += fade_speed;
        if (alpha_text >= 1) {
            alpha_text = 1;
            timer = 0;
            pause_time = room_speed * 5; // 5 secondes pour le 1er texte
            state = 1; // passer à la pause
        }
        break;
        
    case 1: // Pause du premier texte
        timer += 1;
        if (timer >= pause_time) state = 2; // passer au fade-out
        break;
        
    case 2: // Fade-out du premier texte
        alpha_text -= fade_speed;
        if (alpha_text <= 0) {
            alpha_text = 0;
            state = 3; // fade-in du deuxième texte
        }
        break;
        
    case 3: // Fade-in du deuxième texte
        alpha_text += fade_speed;
        if (alpha_text >= 1) {
            alpha_text = 1;
            timer = 0;
            pause_time = room_speed * 3; // 3 secondes pour le 2e texte
            state = 4; // pause du deuxième texte
        }
        break;
        
    case 4: // Pause du deuxième texte
        timer += 1;
        if (timer >= pause_time) state = 5; // fade-out du deuxième texte
        break;
        
    case 5: // Fade-out du deuxième texte
        alpha_text -= fade_speed;
        if (alpha_text <= 0) {
            alpha_text = 0;
            state = 6;
        }
        break;

    case 6:
        black_alpha = min(1, black_alpha + black_fade_speed);
        if (black_alpha >= 1) {
            global.start_menu_intro_flash = true;
            room_goto(game_start);
        }
        break;
}
