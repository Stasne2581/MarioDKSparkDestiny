function dk_roll() {
    if (!variable_instance_exists(id, "is_rolling")) is_rolling = false;
    if (!variable_instance_exists(id, "roll_timer")) roll_timer = 0;
    if (!variable_instance_exists(id, "roll_speed")) roll_speed = 0;
    if (!variable_instance_exists(id, "roll_dir")) roll_dir = going_left ? -1 : 1;
    if (!variable_instance_exists(id, "roll_jump_used")) roll_jump_used = false;
    if (!variable_instance_exists(id, "roll_coyote_timer")) roll_coyote_timer = 0;
    if (!variable_instance_exists(id, "roll_coyote_duration")) roll_coyote_duration = max(1, round(room_speed * 0.7));
    if (!variable_instance_exists(id, "roll_anim_prev")) roll_anim_prev = 0;

    var _action_pressed = variable_global_exists("key_dk_punch_pressed") && global.key_dk_punch_pressed;
    var _is_advancing = moveDir != 0;
    var _can_start_roll = _action_pressed
        && _is_advancing
        && on_ground
        && !is_rolling
        && (!variable_instance_exists(id, "is_punching") || !is_punching)
        && (!variable_instance_exists(id, "in_barrel") || !in_barrel)
        && !(variable_global_exists("key_up") && global.key_up)
        && !(variable_global_exists("key_crouch_held") && global.key_crouch_held);

    if (_can_start_roll) {
        is_rolling = true;
        roll_dir = moveDir;
        roll_timer = max(1, round(room_speed * 0.75));
        roll_speed = max(abs(xspd), moveSpd * 0.85);
        roll_peak_speed = moveSpd * 1.85;
        roll_jump_used = false;
        roll_coyote_timer = roll_coyote_duration;
        going_left = (roll_dir < 0);
        sprite_index = going_left ? dk_rolling_l : dk_rolling;
        image_index = 0;
        image_speed = 0.6;
        roll_anim_prev = 0;
    }

    if (!is_rolling) return;

    if (on_ground) {
        roll_coyote_timer = roll_coyote_duration;
        roll_jump_used = false;
    } else if (roll_coyote_timer > 0) {
        roll_coyote_timer--;
    }

    roll_timer--;

    var _peak = variable_instance_exists(id, "roll_peak_speed") ? roll_peak_speed : moveSpd * 1.85;
    var _accelerating = roll_timer > round(room_speed * 0.45);

    if (_accelerating) {
        roll_speed = min(_peak, roll_speed + 0.22);
    } else {
        roll_speed = lerp(roll_speed, moveSpd, 0.12);
    }

    xspd = roll_dir * roll_speed;
    moveDir = roll_dir;
    going_left = (roll_dir < 0);

    if (variable_instance_exists(id, "invincible")) invincible = true;

    scr_dk_punch_hit_enemies(bbox_left, bbox_top, bbox_right, bbox_bottom);

    // La fin de roulade est décidée par scr_animation_dk quand l'animation se termine.
}
