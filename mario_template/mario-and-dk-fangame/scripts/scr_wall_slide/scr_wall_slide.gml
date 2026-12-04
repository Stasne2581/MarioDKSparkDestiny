function scr_wall_slide(){
    var _is_dk = (object_index == asset_get_index("oDonkey_kong"));
    if (_is_dk) {
        if (variable_instance_exists(id, "is_wall_sliding")) is_wall_sliding = false;
        if (variable_instance_exists(id, "force_wall_slide_timer")) force_wall_slide_timer = 0;
        if (variable_instance_exists(id, "wall_jump_active")) wall_jump_active = false;
        if (variable_instance_exists(id, "wall_jump_timer")) wall_jump_timer = 0;
        audio_stop_sound(wall_jump_sound);
        return;
    }

    // --- Détection des murs ---
    var _is_diving = variable_instance_exists(id, "air_attack_type")
        && (air_attack_type == "dive" || air_attack_type == "water_dive")
        && !on_ground;

    var touching_left_wall  = place_meeting(x - 1, y, oWall) || place_meeting(x - 1, y, Brick_block) || place_meeting(x - 1, y, oQblock)
        || (!_is_diving && place_meeting(x - 1, y, oSpiningDoor_dive));
    var touching_right_wall = place_meeting(x + 1, y, oWall) || place_meeting(x + 1, y, Brick_block) || place_meeting(x + 1, y, oQblock)
        || (!_is_diving && place_meeting(x + 1, y, oSpiningDoor_dive));

    // --- Initialisation ---
    if (!variable_instance_exists(id, "wall_jump_cooldown")) wall_jump_cooldown = 0;
    if (!variable_instance_exists(id, "is_wall_sliding")) is_wall_sliding = false;
    if (!variable_instance_exists(id, "wall_jump_anim_timer")) wall_jump_anim_timer = 0;
    if (!variable_instance_exists(id, "force_wall_slide_timer")) force_wall_slide_timer = 0;
    if (!variable_instance_exists(id, "dive_wall_jump_chain")) dive_wall_jump_chain = false;
    if (!variable_instance_exists(id, "dive_wall_jump_used")) dive_wall_jump_used = false;
    if (!variable_instance_exists(id, "dive_wall_slide_no_jump")) dive_wall_slide_no_jump = false;

    if (on_ground) {
        dive_wall_jump_chain = false;
        dive_wall_jump_used = false;
        dive_wall_slide_no_jump = false;
    }

    var forced_wall_slide = force_wall_slide_timer > 0;
    if (force_wall_slide_timer > 0) force_wall_slide_timer--;

    // --- Activation wall slide ---
    is_wall_sliding = false;
    if (!on_ground) {
        if (forced_wall_slide && (touching_left_wall || touching_right_wall)) {
            is_wall_sliding = true;
            if (touching_left_wall) {
                going_left = true;
            } else if (touching_right_wall) {
                going_left = false;
            }
        }
        else if (touching_left_wall && moveDir == -1) {
            is_wall_sliding = true;
            going_left = true;
        } 
        else if (touching_right_wall && moveDir == 1) {
            is_wall_sliding = true;
            going_left = false;
        }
    }

    // --- Gestion wall slide ---
    if (is_wall_sliding) {
        // Ralentir la chute verticale
        if (yspd > 0) {
            yspd = min(yspd, 2);
        }

        // Réinitialiser cooldown wall jump
        wall_jump_cooldown = 0;

        // Jouer le son seulement si nécessaire
        if (!audio_is_playing(wall_jump_sound)) audio_play_sound(wall_jump_sound, 4, false);
    } 
    else {
        audio_stop_sound(wall_jump_sound);
    }

    // --- Cooldown wall jump ---
    if (wall_jump_cooldown > 0) wall_jump_cooldown -= 1;
}
