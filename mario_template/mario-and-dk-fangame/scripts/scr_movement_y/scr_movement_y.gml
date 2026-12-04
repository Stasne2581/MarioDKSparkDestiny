function scr_movement_y()
{
    // ───────── INIT ─────────
    if (!variable_instance_exists(id, "wall_jump_boost_timer")) wall_jump_boost_timer = 0;
    if (!variable_instance_exists(id, "slide_boost_jump")) slide_boost_jump = false;
    if (on_ground) {
        if (slide_boost_jump && variable_instance_exists(id, "speed_trail_frames") && array_length(speed_trail_frames) > 0) {
            speed_trail_frames = [];
        }
        slide_boost_jump = false;
    }
        // ───────── INIT ─────────




    // ───────── PRIORITÉ : CLIMB ─────────
    if (is_climbing)
    {
        var _climb_speed_y = variable_instance_exists(id, "climb_speed_y") ? climb_speed_y : 1.5;
        yspd = climb_y * _climb_speed_y;
        return;
    }

    // ───────── LOCK BARREL ─────────
    if (in_barrel)
    {
        xspd = 0;
        yspd = 0;
        grav = 0;
        canJump = 0;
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

    if (on_ground
        && variable_instance_exists(id, "dive_ground_slide")
        && dive_ground_slide
        && jump_pressed)
    {
        var _jump_dir = moveDir != 0 ? moveDir : sign(xspd);
        var _slide_speed = abs(xspd);

        dive_ground_slide = false;
        is_diving = false;
        is_air_attacking = false;
        air_attack_type = "";
        dive_initialized = false;
        image_angle = 0;
        down_key_pressed = false;
        slide_boost_jump = true;

        yspd = -3.65;
        jump_timer = max(1, round(max_jump_frames * 0.45));
        coyote_timer = 0;
        canJump = 0;

        if (_jump_dir != 0 && moveDir != 0) {
            xspd = _jump_dir * clamp(_slide_speed + 3.0, 3.5, 9.0);
            wanted_xspd = xspd;
            going_left = _jump_dir < 0;
            facing_left = going_left;
        }

        audio_play_sound(jump, 1, false);
        on_ground = false;
        return;
    }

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

    // ───────── BOOST GROUND POUND ─────────
    if (on_ground && ground_pound_landing && jump_pressed)
    {
        global.in_groundpound = false;
        is_air_attacking = false;
        air_attack_type = "";
        ground_pound_landing = false;
        ground_pound_landing_timer = 0;
        image_angle = 0;
        down_key_pressed = false;
        is_diving = false;
        dive_initialized = false;

        yspd = ground_pound_boost_spd;
        jump_timer = max_jump_frames;
        audio_play_sound(ground_pound_jump, 1, false, 6);
        on_ground = false;
        return;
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
    var _touching_left = place_meeting(x - 1, y, oWall) || place_meeting(x - 1, y, Brick_block) || place_meeting(x - 1, y, oQblock);
    var _touching_right = place_meeting(x + 1, y, oWall) || place_meeting(x + 1, y, Brick_block) || place_meeting(x + 1, y, oQblock);
    var _touching_wall = !on_ground && (_touching_left || _touching_right);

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

    // ───────── WALL JUMP (toucher le mur suffit, pas besoin de wall_slide) ─────────
    else if (jump_pressed && _touching_wall && wall_jump_cooldown <= 0
        && object_index != asset_get_index("oDonkey_kong")
        && (!variable_instance_exists(id, "dive_wall_slide_no_jump") || !dive_wall_slide_no_jump))
    {
        is_wall_sliding = false;
        wall_jump_active = true;
        var _wall_jump_x_power = wall_jump_hspd + 0.5;
        var _wall_from_left = _touching_left;
        wall_jump_dir = _wall_from_left ? 1 : -1;
        wall_jump_dir = wall_jump_dir * (_wall_jump_x_power / max(0.001, wall_jump_hspd));
        going_left = (wall_jump_dir < 0);
        facing_left = going_left;
        wall_jump_anim_dir = going_left;

        yspd = wall_jump_jspd - 0.5;
        xspd = wall_jump_dir * wall_jump_hspd;

        wall_jump_timer = 10;
        wall_jump_cooldown = 10;
        wall_jump_anim_timer = max(1, round(room_speed * 1));
        wall_jump_return_block_timer = room_speed * 0.1;
        wall_jump_return_dir = _wall_from_left ? -1 : 1;
        jump_state = "wall_jump_start";
        jump_timer = 0;
        canJump = 0;

        if (variable_instance_exists(id, "dive_wall_jump_chain") && dive_wall_jump_chain) {
            dive_available = true;
            dive_wall_jump_used = true;
            dive_wall_jump_chain = false;
            dive_wall_slide_no_jump = false;
        }

        audio_play_sound(enemy_hit_sfx, 3, false);
        on_ground = false;
        return;
    }

    // ───────── WALL JUMP BOOST / LOCK X ─────────
    if (wall_jump_timer > 0)
    {
        xspd = wall_jump_dir * wall_jump_hspd;

        if (dive_wall_jump_used && wall_jump_timer >= 4) {
            roll_draw_angle += going_left ? 20 : -20;
        }

        wall_jump_timer--;
        return;
    }

    // ───────── SAUT VARIABLE (Mario feel) ─────────
    if (jump_timer > 0 && jump_held && wall_jump_boost_timer <= 0)
    {
        var _jump_progress = 1 - (jump_timer / max_jump_frames);
        var _jump_force_curve = lerp(0.10, 0.01, _jump_progress);
        yspd += -_jump_force_curve;
        jump_timer--;
    }

    if (jump_released)
        jump_timer = 0;

    // ───────── GRAVITÉ ─────────
    if (!on_ground && jump_timer <= 0)
    {
        if (yspd > 0) {
            var _fall_ratio = min(1, abs(yspd) / 4);
            yspd += lerp(0.12, grav * 1.2, _fall_ratio);
        } else {
            yspd += grav;
        }
    }

    // ───────── ROTATION SLIDE BOOST JUMP ─────────
    if (slide_boost_jump && !on_ground) {
        roll_draw_angle += going_left ? 20 : -20;
    }

    // ───────── AIR ATTACK ─────────
    if (air_attack_type != "" && !on_ground)
        yspd = wanted_yspd;


}
