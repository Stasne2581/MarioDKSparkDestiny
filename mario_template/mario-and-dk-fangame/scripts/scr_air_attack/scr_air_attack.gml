function scr_dive_start_ground_slide()
{
    if (!variable_instance_exists(id, "dive_ground_slide")) dive_ground_slide = false;
    if (!variable_instance_exists(id, "dive_ground_slide_min_speed")) dive_ground_slide_min_speed = 0.18;
    if (!variable_instance_exists(id, "dive_ground_slide_timer")) dive_ground_slide_timer = 0;

    var _dir = sign(xspd);
    if (_dir == 0) _dir = going_left ? -1 : 1;

    var _slide_speed = max(abs(xspd) * 0.72, abs(variable_instance_exists(id, "dive_hspd") ? dive_hspd : 0) * 0.55);
    _slide_speed = clamp(_slide_speed, 0.9, 3.65);

    xspd = _dir * _slide_speed;
    wanted_xspd = xspd;
    yspd = 0;
    wanted_yspd = 0;

    air_attack_type = "";
    is_air_attacking = false;
    is_diving = true;
    dive_ground_slide = true;
    dive_ground_slide_timer = max(1, round(room_speed * 0.34));
    ground_pound_landing = false;
    ground_pound_landing_timer = 0;
    dive_initialized = false;
    down_key_pressed = false;
    image_angle = 0;
    dive_draw_angle = 0;
    roll_draw_angle = 0;
    sprite_index = facing_left ? mario_roll_l : mario_roll;
    image_speed = 0;
    image_index = 0;
    on_ground = true;
}

function scr_dive_begin_from_current_speed()
{
    var _dir = going_left ? -1 : 1;
    var _current_speed = abs(xspd);
    var _pressed_forward = moveDir == _dir;
    var _pressed_back = moveDir == -_dir;

    var _speed = 2.75 + min(_current_speed * 0.48, 1.85);

    if (_pressed_forward) {
        _speed += 0.6;
    } else if (_pressed_back) {
        _speed -= 0.75;
    }

    _speed = clamp(_speed, 2.05, 5.15);

    dive_hspd = _dir * _speed;
    dive_yspd = -2.85 - min(max(-yspd, 0) * 0.14, 0.45);
    dive_initialized = true;
    image_angle = 0;

    if (_dir < 0) {
        dive_draw_angle = -100;
        dive_target_angle = 40;
    } else {
        dive_draw_angle = 100;
        dive_target_angle = -40;
    }
}

function scr_air_attack()
{
    was_on_ground = on_ground;

    if (variable_instance_exists(id, "water_dive_cooldown") && water_dive_cooldown > 0)
    {
        water_dive_cooldown--;
    }

    // Sur liane: aucun ground pound / dive possible.
    if (is_climbing)
    {
        global.in_groundpound = false;
        is_air_attacking = false;
        is_diving = false;
        dive_ground_slide = false;
        down_key_pressed = false;
        air_attack_type = "";
        ground_pound_landing = false;
        ground_pound_draw_angle = 0;
        dive_initialized = false;
        image_angle = 0;
        dive_draw_angle = 0;
        wanted_xspd = 0;
        wanted_yspd = 0;
        return;
    }
    
    if (air_attack_type == "ground_pound" || air_attack_type == "ground_pound_idle" || ground_pound_landing)
    {
        mask_index = mario_idle;
    }
    else if (mask_index == mario_idle)
    {
        mask_index = -1;
    }

    if (air_attack_type != "ground_pound" && !ground_pound_landing)
    {
        ground_pound_draw_angle = 0;
    }

    var press_down = global.key_dive;

    if (water_full && air_attack_type == "dive")
    {
        air_attack_type = "";
        is_air_attacking = false;
        is_diving = false;
        dive_initialized = false;
        dive_available = true;
        global.in_groundpound = false;
        down_key_pressed = false;
        wanted_xspd = 0;
        wanted_yspd = 0;
        water_dive_timer = 0;
        water_dive_cooldown = max(1, round(water_dive_cooldown_duration));
        image_angle = 0;
        dive_draw_angle = 0;
        xspd *= 0.35;
        yspd = min(yspd, 1);
        return;
    }

    var near_ground_5 = place_meeting(x, y + 5, oWall)
        || place_meeting(x, y + 5, Brick_block)
        || place_meeting(x, y + 5, oSemiSolid)
        || place_meeting(x, y + 5, oQblock)
        || place_meeting(x, y + 5, oSlope)
        || place_meeting(x, y + 5, Brick_block_piece)
        || place_meeting(x, y + 5, oGeyser);

    var near_ground_20 = place_meeting(x, y + 20, oWall)
        || place_meeting(x, y + 20, Brick_block)
        || place_meeting(x, y + 20, oSemiSolid)
        || place_meeting(x, y + 20, oQblock)
        || place_meeting(x, y + 20, oSlope)
        || place_meeting(x, y + 20, Brick_block_piece)
        || place_meeting(x, y + 20, oGeyser);

    if (on_ground && air_attack_type == "ground_pound" && !ground_pound_landing)
    {
        ground_pound_landing = true;
        ground_pound_landing_timer = ground_pound_idle_duration;
        air_attack_type = "ground_pound_idle";
        is_air_attacking = false;
        is_diving = false;
        dive_initialized = false;
        down_key_pressed = false;
        xspd = 0;
        wanted_xspd = 0;
        wanted_yspd = 0;
        image_angle = 0;
        gp_vib = false
        ground_pound_draw_angle = 0;
        global.in_groundpound = true;
        audio_play_sound(ground_pound_idle_snd, 1, false, 10);
    }

    if (on_ground && air_attack_type == "dive" && !dive_ground_slide)
    {
        scr_dive_start_ground_slide();
    }

    if (on_ground)
    {
        dive_available = true;
        dive_wall_jump_chain = false;
        dive_wall_jump_used = false;
        dive_wall_slide_no_jump = false;
        image_angle = 0;
        dive_draw_angle = 0;
    }

    // ───────── GROUND POUND IDLE (au sol) ─────────
    if (ground_pound_landing)
    {
        global.in_groundpound = true;
        air_attack_type = "ground_pound_idle";
        
        if !gp_vib {
            vib_gp()
            gp_vib = true
        }
        is_air_attacking = false;
        is_diving = false;
        dive_initialized = false;
        xspd = 0;
        wanted_xspd = 0;
        wanted_yspd = 0;
        image_angle = 0;
        dive_draw_angle = 0;
        ground_pound_draw_angle = 0;

        if (ground_pound_landing_timer > 0)
        {
            ground_pound_landing_timer--;
        }
        else
        {
            ground_pound_landing = false;
            global.in_groundpound = false;
            air_attack_type = "";
        }

        return;
    }

    global.in_groundpound = (air_attack_type == "ground_pound");

    if (press_down && water_full && !on_ground && !is_wall_sliding)
    {
        if (air_attack_type == "")
        {
            var water_ground_pound_time = max(1, round(ground_pound_delay));
            down_key_pressed = true;
            is_air_attacking = true;
            air_attack_type = "ground_pound";
            ground_pound_timer = water_ground_pound_time;
            wanted_yspd = 0;
            image_angle = 0;
            ground_pound_draw_angle = 0;
            sprite_index = going_left ? mario_groundpound_l : mario_groundpound;
            image_index = 0;
            image_speed = 0;
            audio_play_sound(ground_pound_midair, 2, false, 10);
            is_diving = false;
        }
        else if (air_attack_type == "ground_pound" && water_dive_cooldown <= 0)
        {
            air_attack_type = "water_dive";
            is_air_attacking = true;
            is_diving = true;
            dive_initialized = false;
            global.in_groundpound = false;
            water_dive_timer = max(1, round(water_dive_duration));
            water_dive_cooldown = max(1, round(water_dive_cooldown_duration));
            dive_hspd = going_left ? -water_dive_hspd : water_dive_hspd;
            dive_yspd = water_dive_yspd;
            sprite_index = going_left ? dive_l : dive;
            image_index = 0;
            image_speed = 1;
            image_angle = 0;
            audio_play_sound(dive_sfx, 20, false, 10);
        }
    }

    // ───────── GROUND POUND INIT / DIVE INIT ─────────
    if (press_down && !water_full && !near_ground_5 && !on_ground && !is_wall_sliding)
    {
        if (air_attack_type == "")
        {
            var total_ground_pound_time = max(1, round(ground_pound_delay));
            down_key_pressed = true;
            is_air_attacking = true;
            air_attack_type = "ground_pound";
            ground_pound_timer = total_ground_pound_time;
            image_angle = 0;
            ground_pound_draw_angle = 0;
            sprite_index = going_left ? mario_groundpound_l : mario_groundpound;
            image_index = 0;
            image_speed = 0;
            audio_play_sound(ground_pound_midair, 2, false, 10);
            is_diving = false;
        }
        else if (air_attack_type == "ground_pound" && dive_available)
        {
            air_attack_type = "dive";
            is_air_attacking = true;
            image_angle = 0;
            global.in_groundpound = false;
            scr_dive_begin_from_current_speed();
            sprite_index = going_left ? dive_l : dive;
            image_index = 0;
            image_speed = 1;
            audio_play_sound(dive_sfx, 20, false, 10);
            is_diving = true;
            dive_available = false;
            image_angle = 0;
        }
    }

    // ───────── GROUND POUND EN VOL ─────────
    if (air_attack_type == "ground_pound")
    {
        global.in_groundpound = true;
        var total_time = max(1, round(ground_pound_delay));
        var spin_ratio = water_full ? water_ground_pound_spin_ratio : ground_pound_spin_ratio;
        var spin_min_frames = water_full ? water_ground_pound_spin_min_frames : ground_pound_spin_min_frames;
        var spin_frames = max(spin_min_frames, round(total_time * spin_ratio));
        spin_frames = clamp(spin_frames, 1, total_time);
        var elapsed = total_time - ground_pound_timer;

        sprite_index = going_left ? mario_groundpound_l : mario_groundpound;
        image_speed = 0;
        image_index = 0;

        if (ground_pound_timer > 0)
        {
            ground_pound_timer--;
            wanted_yspd = 0;
            var dir = going_left ? 1 : -1;
            var progress = clamp((elapsed + 1) / spin_frames, 0, 1);
            ground_pound_draw_angle = progress * 360 * dir;
            image_angle = 0;
        }
        else
        {
            if (global.key_jump_pressed)
            {
                air_attack_type = "";
                is_air_attacking = false;
                is_diving = false;
                dive_initialized = false;
                down_key_pressed = false;
                global.in_groundpound = false;
                ground_pound_draw_angle = 0;
                image_angle = 0;
                dive_draw_angle = 0;
                wanted_xspd = 0;
                wanted_yspd = 0;
                yspd = max(yspd, 0);
                jump_timer = 0;
                return;
            }

            if (water_full)
            {
                if (variable_instance_exists(id, "ground_pound_resume_after_pause") && ground_pound_resume_after_pause)
                {
                    wanted_yspd = ground_pound_slow_yspd;
                    yspd = wanted_yspd;
                    ground_pound_recover_timer = ground_pound_recover_duration;
                    ground_pound_resume_after_pause = false;
                }
                else if (variable_instance_exists(id, "ground_pound_recover_timer") && ground_pound_recover_timer > 0)
                {
                    ground_pound_recover_timer--;
                    var gp_recover_duration = max(1, ground_pound_recover_duration);
                    var gp_recover_progress = 1 - (ground_pound_recover_timer / gp_recover_duration);
                    wanted_yspd = lerp(ground_pound_slow_yspd, ground_pound_resume_yspd, gp_recover_progress);
                    yspd = wanted_yspd;
                }
                else
                {
                    wanted_yspd = min(wanted_yspd + water_ground_pound_grav, water_ground_pound_termvel);
                }
            }
            else
            {
                if (variable_instance_exists(id, "ground_pound_resume_after_pause") && ground_pound_resume_after_pause)
                {
                    ground_pound_resume_yspd = max(ground_pound_resume_yspd, 10);
                    ground_pound_slow_yspd = max(0, ground_pound_resume_yspd - 2);
                    wanted_yspd = ground_pound_slow_yspd;
                    yspd = wanted_yspd;
                    ground_pound_recover_timer = ground_pound_recover_duration;
                    ground_pound_resume_after_pause = false;
                }
                else if (variable_instance_exists(id, "ground_pound_recover_timer") && ground_pound_recover_timer > 0)
                {
                    ground_pound_recover_timer--;
                    var gp_recover_duration = max(1, ground_pound_recover_duration);
                    var gp_recover_progress = 1 - (ground_pound_recover_timer / gp_recover_duration);
                    wanted_yspd = lerp(ground_pound_slow_yspd, ground_pound_resume_yspd, gp_recover_progress);
                    yspd = wanted_yspd;
                }
                else
                {
                    wanted_yspd = 10;
                }
            }
            ground_pound_draw_angle = 0;
            image_angle = 0;
        }
    }

    // ───────── DIVE ─────────
    else if (air_attack_type == "dive")
    {
        sprite_index = going_left ? dive_l : dive;
        image_speed = 0.5;

        if (!dive_initialized)
        {
            scr_dive_begin_from_current_speed();
        }

        dive_yspd += 0.25;
        dive_yspd = min(dive_yspd, 6.3);

        wanted_xspd = dive_hspd;
        wanted_yspd = dive_yspd;

        var _dive_target_angle = variable_instance_exists(id, "dive_target_angle") ? dive_target_angle : (going_left ? 40 : -40);
        dive_draw_angle = lerp(dive_draw_angle, _dive_target_angle, 0.075);
        image_angle = 0;
    }
    else if (air_attack_type == "water_dive")
    {
        sprite_index = going_left ? dive_l : dive;
        image_speed = 0.5;
        image_angle = 0;

        if (!water_full || on_ground)
        {
            air_attack_type = "";
            is_air_attacking = false;
            is_diving = false;
            dive_initialized = false;
            water_dive_timer = 0;
            wanted_xspd = 0;
            wanted_yspd = 0;
            return;
        }

        if (!dive_initialized)
        {
            dive_initialized = true;
        }

        var total_water_dive_time = max(1, round(water_dive_duration));
        var water_dive_ratio = max(0.35, water_dive_timer / total_water_dive_time);

        wanted_xspd = dive_hspd * water_dive_ratio;
        wanted_yspd = dive_yspd;

        water_dive_timer--;
        if (water_dive_timer <= 0)
        {
            air_attack_type = "";
            is_air_attacking = false;
            is_diving = false;
            dive_initialized = false;
            water_dive_timer = 0;
            image_angle = 0;
            dive_draw_angle = 0;
        }
    }

    if (on_ground)
    {
        image_angle = 0;
        dive_draw_angle = 0;
    }
}
