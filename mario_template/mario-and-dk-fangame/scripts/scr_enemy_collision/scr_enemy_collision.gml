function scr_enemy_collision(){
    if (is_dead) exit;

    enemy_blocked_horizontally = false;
    on_ground = false;

    var move_amount = abs(xspd);
    var step = sign(xspd) * 0.5;

    while (move_amount > 0) {
        var blocked = place_meeting(x + step, y, oWall) || place_meeting(x + step, y, Brick_block);

        if (blocked) {
            if ((on_ground || yspd >= 0) && scr_slope_try_step_up(step, 6, false, true, true)) {
                move_amount -= 0.5;
                continue;
            }

            enemy_blocked_horizontally = true;
            facing *= -1;
            xspd = 0;
            break;
        }

        x += step;
        move_amount -= 0.5;
    }

    var hit_vertical = place_meeting(x, y + yspd, oWall)
        || place_meeting(x, y + yspd, Brick_block)
        || (yspd >= 0 && place_meeting(x, y + yspd, oSemiSolid));

    if (hit_vertical) {
        if (yspd != 0) {
            var _subPixel = 0.5;
            var _pixelCheck = _subPixel * sign(yspd);

            while (
                !place_meeting(x, y + _pixelCheck, oWall) &&
                !place_meeting(x, y + _pixelCheck, Brick_block) &&
                !(yspd >= 0 && place_meeting(x, y + _pixelCheck, oSemiSolid))
            ) {
                y += _pixelCheck;
            }
        }

        if (yspd >= 0) on_ground = true;
        yspd = 0;
    } else {
        y += yspd;
    }

    var slope_contact = undefined;
    if (on_ground || yspd >= 0) {
        slope_contact = scr_slope_get_enemy_contact(max(4, abs(yspd) + 4), max(4, abs(xspd) + 4));
        scr_slope_apply_contact(slope_contact);
    }

    if (!on_ground) {
        if (is_undefined(slope_contact)) {
            slope_contact = scr_slope_get_enemy_contact(4, max(4, abs(xspd) + 4));
        }

        on_ground = place_meeting(x, y + 1, oWall)
            || place_meeting(x, y + 1, Brick_block)
            || place_meeting(x, y + 1, oSemiSolid)
            || !is_undefined(slope_contact);
    }
}
