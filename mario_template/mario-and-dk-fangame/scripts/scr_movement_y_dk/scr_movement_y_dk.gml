function scr_movement_y_dk() {


    // ───────── LOCK BARREL ─────────
    if (in_barrel)
    {
        xspd = 0;
        yspd = 0;
        grav = 0;
        canJump = 0;
        return;
    }

    if (variable_instance_exists(id, "is_climbing") && is_climbing)
    {
        var _climb_speed_y = variable_instance_exists(id, "climb_speed_y") ? climb_speed_y : 1.5;
        yspd = climb_y * _climb_speed_y;
        return;
    }

    // ───────── VARIABLES DE SAUT ─────────
    var jump_short_speed = -3.5;
    var jump_long_speed  = -5.5;
    var max_jump_frames  = room_speed * 0.25;
    var jump_force       = 0.05;

    var jump_pressed  = global.key_jump_pressed;
    var jump_held     = global.key_jump_held;
    var jump_released = global.key_jump_released;
    var roll_coyote_jump = variable_instance_exists(id, "is_rolling")
        && is_rolling
        && variable_instance_exists(id, "roll_coyote_timer")
        && roll_coyote_timer > 0
        && (!variable_instance_exists(id, "roll_jump_used") || !roll_jump_used);

    // ───────── REBOND ENNEMI (même logique que saut normal) ─────────
    if (variable_instance_exists(id, "stomp_bounce_pending") && stomp_bounce_pending)
    {
        yspd = jump_held ? jump_short_speed : jump_long_speed;
        jump_timer = jump_held ? max_jump_frames : 0;
        coyote_timer = 0;
        canJump = 0;
        on_ground = false;
        stomp_bounce_pending = false;
    }

    // ───────── SAUT SUR LA SURFACE DE L’EAU ─────────
    if ((jump_pressed || jump_held) && water_surface)
    {
        yspd = water_surface_jump_spd;
        jump_timer = 0;
        coyote_timer = 0;
        canJump = 0;
        audio_play_sound(jump, 1, false);
        on_ground = false;
        return;
    }

    // ───────── NAGE ─────────
    if (water_full)
    {
        if (air_attack_type == "water_dive" || air_attack_type == "ground_pound")
        {
            yspd = wanted_yspd;
            return;
        }

        if (jump_pressed)
        {
            yspd = min(yspd, 0) + water_swim_stroke_spd;

            if (yspd < water_swim_max_up_spd) {
                yspd = water_swim_max_up_spd;
            }

            audio_play_sound(jump, 1, false);
        }
        else if (jump_held)
        {
            yspd -= water_swim_hold_force;

            if (yspd < water_swim_hold_max_up_spd) {
                yspd = water_swim_hold_max_up_spd;
            }
        }

        // légère descente naturelle
        yspd += grav;
        if (yspd > 1.5) yspd = 1.5;

        return;
    }

    if (scr_leaf_power_handle_flight_y()) {
        return;
    }

    // ───────── SAUT NORMAL ─────────
    if (jump_pressed && (on_ground || canJump > 0 || roll_coyote_jump))
    {
        yspd = jump_held ? jump_short_speed : jump_long_speed;

        jump_timer = max_jump_frames;
        coyote_timer = 0;
        canJump = 0;
        if (roll_coyote_jump) {
            roll_jump_used = true;
            is_rolling = false;
            roll_timer = 0;
        }
        audio_play_sound(jump, 1, false);
        on_ground = false;
    }

    // ───────── SAUT VARIABLE (Mario feel) ─────────
    if (jump_timer > 0 && jump_held)
    {
        yspd += -jump_force;
        jump_timer--;
    }

    if (jump_released)
        jump_timer = 0;

    // ───────── GRAVITÉ ─────────
    if (variable_instance_exists(id, "dk_hang_no_grav_timer") && dk_hang_no_grav_timer > 0) {
        dk_hang_no_grav_timer--;
    } else if (!on_ground && jump_timer <= 0) {
        yspd += grav;
    }

    // ───────── AIR ATTACK ─────────
    if (air_attack_type != "" && !on_ground)
        yspd = wanted_yspd;

}
