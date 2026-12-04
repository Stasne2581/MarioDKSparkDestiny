function scr_movement_x_dk() {
    if (!variable_instance_exists(id, "wanted_xspd")) wanted_xspd = 0;
    if (!variable_instance_exists(id, "is_braking")) is_braking = false;
    if (!variable_instance_exists(id, "wall_jump_active")) wall_jump_active = false;
    if (!variable_instance_exists(id, "wall_jump_dir")) wall_jump_dir = 0;
    if (!variable_instance_exists(id, "wall_jump_timer")) wall_jump_timer = 0;

    if (global.is_freeze) {
        xspd = 0;
        yspd = 0;
        return;
    }

    if (wall_jump_active) {
        xspd = wall_jump_dir * wall_jump_hspd;
        wall_jump_timer--;

        if (wall_jump_timer <= 0) {
            wall_jump_active = false;
        }

        return;
    }

    if (variable_instance_exists(id, "is_climbing") && is_climbing) {
        var _climb_speed_x = variable_instance_exists(id, "climb_speed_x") ? climb_speed_x : 0.5;
        xspd = climb_x * _climb_speed_x;
        return;
    }

    if (variable_instance_exists(id, "ground_pound_landing") && ground_pound_landing) {
        xspd = 0;
        wanted_xspd = 0;
        return;
    }

    if (variable_instance_exists(id, "air_attack_type") && (air_attack_type == "dive" || air_attack_type == "water_dive")) {
        xspd = wanted_xspd;
        return;
    }

    if (variable_instance_exists(id, "in_barrel") && in_barrel) {
        xspd = 0;
        yspd = 0;
        grav = 0;
        canJump = 0;
        return;
    }

    if (variable_instance_exists(id, "is_rolling") && is_rolling) {
        xspd = roll_dir * roll_speed;
        return;
    }

    if (variable_instance_exists(id, "air_attack_type") && air_attack_type == "ground_pound") {
        xspd = 0;
        wanted_xspd = 0;
        return;
    }

    var _water_full = variable_instance_exists(id, "water_full") && water_full;
    var _is_crouching = variable_instance_exists(id, "is_crouching") && is_crouching;

    var accel = 0.08;
    var base_frc = on_ground ? 0.2 : 0.1;
    var brake_frc = 0.2;
    var max_speed = moveSpd;

    if (_water_full) {
        accel *= 0.4;
        base_frc *= 1.5;
        brake_frc *= 1.2;
        max_speed *= 0.5;
    }

    if (_is_crouching) {
        accel *= 0.2;
        base_frc *= 1.2;
        max_speed *= 0.3;
    }

    is_braking = false;
    if (on_ground && moveDir != 0 && sign(xspd) != moveDir && abs(xspd) > 1) {
        is_braking = true;
    }

    var frc = is_braking ? brake_frc : base_frc;

    if (!on_ground && !_water_full) {
        var air_accel = 0.24;
        var air_turn_accel = 0.30;
        var air_release_frc = 0.09;

        if (moveDir != 0) {
            var air_target = moveDir * max_speed;
            var air_delta = air_target - xspd;
            var air_control = air_accel;

            if (sign(xspd) != moveDir && abs(xspd) > 0.1) {
                air_control = air_turn_accel;
            }

            if (abs(air_delta) <= air_control) {
                xspd = air_target;
            } else {
                xspd += sign(air_delta) * air_control;
            }

            going_left = (moveDir == -1);
        } else {
            if (xspd > 0) {
                xspd -= air_release_frc;
                if (xspd < 0) xspd = 0;
            } else if (xspd < 0) {
                xspd += air_release_frc;
                if (xspd > 0) xspd = 0;
            }
        }

        return;
    }

    if (moveDir != 0) {
        if (is_braking) {
            xspd -= sign(xspd) * frc;
        } else {
            xspd += moveDir * accel;

            if (xspd > max_speed) xspd = max_speed;
            if (xspd < -max_speed) xspd = -max_speed;

            going_left = (moveDir == -1);
        }
    } else {
        if (xspd > 0) {
            xspd -= frc;
            if (xspd < 0) xspd = 0;
        } else if (xspd < 0) {
            xspd += frc;
            if (xspd > 0) xspd = 0;
        }
    }
}
