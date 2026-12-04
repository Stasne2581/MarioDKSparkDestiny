function scr_animation_dk() {
    if (rolling_after_barrel) {
        if (sprite_index != dk_roll_air) {
            sprite_index = dk_roll_air;
            image_index = 0;
            image_speed = 0.5;
        }

        if (place_meeting(x, y + 1, oWall)
            || place_meeting(x, y + 1, Brick_block)
            || place_meeting(x, y + 1, oGeyser)
            || place_meeting(x, y + 1, Brick_block_piece)
            || place_meeting(x, y + 1, oQblock)
            || place_meeting(x, y + 1, oSemiSolid)
            || place_meeting(x, y + 1, oWater)) {
            scr_barrel_finish_landing();
        }

        return;
    }

    if (hp < hp_old) {
        if (sprite_index != donkeykong_damage) {
            sprite_index = donkeykong_damage;
            image_index = 0;
        }

        is_taking_damage = true;
        image_speed = 0.1;
        damage_timer = room_speed * 0.5;
    }

    hp_old = hp;

    if (is_taking_damage) {
        sprite_index = donkeykong_damage;
        image_speed = 0.1;

        if (damage_timer > 0) {
            damage_timer--;
        } else {
            is_taking_damage = false;
            image_speed = 0;
        }

        return;
    }

    if (variable_instance_exists(id, "is_punching") && is_punching) {
        return;
    }

    if (scr_leaf_power_animation_dk()) {
        return;
    }

    if (is_rolling) {
        var roll_sprite = going_left ? dk_rolling_l : dk_rolling;
        if (!variable_instance_exists(id, "roll_anim_prev")) roll_anim_prev = 0;

        if (sprite_index != roll_sprite) {
            sprite_index = roll_sprite;
            image_index = 0;
            roll_anim_prev = 0;
        }

        var roll_frame_count = max(1, sprite_get_number(roll_sprite));
        var roll_finished = image_index >= roll_frame_count - 1
            || image_index < roll_anim_prev;

        if (roll_finished) {
            is_rolling = false;
            roll_timer = 0;
            roll_speed = 0;
            roll_anim_prev = 0;
            image_speed = 0;
            if (variable_instance_exists(id, "invincible")) invincible = false;
            return;
        }

        image_speed = 0.6;
        roll_anim_prev = image_index;
        jump_state = "roll";
        return;
    }

    if (on_ground) {
        if (abs(xspd) <= 0.1) {
            var idle_sprite = going_left ? dk_idle_l : dk_idle;
            if (sprite_index != idle_sprite) {
                sprite_index = idle_sprite;
                image_index = 0;
            }

            jump_state = "idle";
            image_speed = 0.2;
        } else {
            var run_sprite = going_left ? dk_run_l : dk_run;
            if (sprite_index != run_sprite) {
                sprite_index = run_sprite;
                image_index = 0;
            }

            jump_state = "run";
            image_speed = 0.5;
        }

        sprint_sound_played = false;
        return;
    }

    var jump_sprite = going_left ? dk_jump_l : dk_jump;
    if (sprite_index != jump_sprite) {
        sprite_index = jump_sprite;
        image_index = 0;
    }

    image_speed = yspd < 0 ? 0.4 : 0.3;
    jump_state = yspd < 0 ? "jump_start" : "fall";
}
