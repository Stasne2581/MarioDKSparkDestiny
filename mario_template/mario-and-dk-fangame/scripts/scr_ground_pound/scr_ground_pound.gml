function scr_ground_pound(){



// Vérifie si Mario est au sol
var _on_ground = place_meeting(x, y + 1, oWall) 
              || place_meeting(x, y + 1, Brick_block) 
              || place_meeting(x, y + 1, oGeyser) 
              || place_meeting(x, y + 1, oSlope) 
              || place_meeting(x, y + 1, Brick_block_piece) 
              || place_meeting(x, y + 1, oQblock);

// Si pas au sol -> possibilité de Ground Pound
if (!_on_ground) {
    if (keyboard_check_pressed(vk_down) || scr_gamepad_button_check(gp_shoulderr)) {
        if (!down_key_pressed || !shoulder_r_pressed) {
            // Premier appui -> Ground Pound
            
            // 🔹 Choix du sprite selon la direction
            if (going_left) {
                sprite_index = mario_groundpound_l;
            } else {
                sprite_index = mario_groundpound;
            }

            image_speed = 1;
            image_index = 0; // recommence l'animation

            is_ground_pounding = true;
            ground_pound_timer = ground_pound_delay;

            down_key_pressed = true;
            shoulder_r_pressed = true;

            // Annule le dive si actif
            is_diving = false;
        }
    }
} else {
    // Réinitialisation quand Mario touche le sol
    down_key_pressed = false;
    shoulder_r_pressed = false;
    is_ground_pounding = false;
    is_diving = false;
    dive_move_remaining = 0;
}

// --- Gestion du délai avant la chute ---
if (is_ground_pounding) {
    if (ground_pound_timer > 0) {
        ground_pound_timer -= 1;
        yspd = 0; // Suspend Mario dans les airs
    } else {
        yspd = 8; // Lance la descente rapide
    }

    // 🔹 Stoppe l’animation à la dernière frame (frame 9)
    if (image_index >= 8) {
        image_index = 8;
        image_speed = 0;
    }
}


}