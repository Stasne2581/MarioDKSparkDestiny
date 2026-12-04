function scr_collision_horizontal(){
/// scr_collision_horizontal()

/// scr_collision_horizontal()

var _subPixel = 0.5; // précision pour la collision
var move_amount = abs(xspd);
var step = sign(xspd) * _subPixel;
var grounded_now = variable_instance_exists(id, "on_ground") && on_ground;
var step_up_rise = max(6, ceil(abs(xspd) * 3));
var dive_sliding_now = variable_instance_exists(id, "dive_ground_slide") && dive_ground_slide;

// Boucle pour vérifier chaque petit pas horizontal
while (move_amount > 0) {

    var _dive_through_door = false;
    if (variable_instance_exists(id, "air_attack_type")
        && (air_attack_type == "dive" || air_attack_type == "water_dive")
        && !grounded_now
        && place_meeting(x + step, y, oSpiningDoor_dive))
    {
        var _door = instance_place(x + step, y, oSpiningDoor_dive);
        if (_door != noone) {
            with (_door) { door_triggered = true; door_trigger_x = other.x; }
            _dive_through_door = true;
        }
    }

    var blocked = (place_meeting(x + step, y, oWall)
        && (dive_sliding_now || !place_meeting(x + step, y + step_up_rise, oSlope)))
        || place_meeting(x + step, y, Brick_block)
        || place_meeting(x + step, y, oGeyser)
        || place_meeting(x + step, y, Brick_block_piece)
        || place_meeting(x + step, y, oQblock)
        || (!_dive_through_door && place_meeting(x + step, y, oSpiningDoor_dive));

    if (blocked) {
        if (!dive_sliding_now && (grounded_now || yspd >= 0) && scr_slope_try_step_up(step, step_up_rise, true, false, false)) {
            move_amount -= _subPixel;
            continue;
        }

        if (dive_sliding_now) {
            dive_ground_slide = false;
            dive_ground_slide_timer = 0;
            is_diving = false;
            is_air_attacking = false;
            air_attack_type = "";
            dive_initialized = false;
            image_angle = 0;
            dive_draw_angle = 0;
            roll_draw_angle = 0;
            slide_boost_jump = false;
            wanted_xspd = 0;
            is_slope_sliding = false;
            is_crouch_sliding = false;
            slope_slide_anim_timer = 0;
        }

        var _slide_boost_air = variable_instance_exists(id, "slide_boost_jump") && slide_boost_jump && !grounded_now;

        if (blocked && _slide_boost_air) {
            slide_boost_jump = false;
            roll_draw_angle = 0;
            image_angle = 0;
            wanted_xspd = 0;
        }

        var _dive_hits_wall = variable_instance_exists(id, "air_attack_type")
            && (air_attack_type == "dive" || air_attack_type == "water_dive")
            && !grounded_now;

        if (_dive_hits_wall) {
            if (!variable_instance_exists(id, "dive_wall_jump_used")) dive_wall_jump_used = false;
            if (!variable_instance_exists(id, "dive_wall_jump_chain")) dive_wall_jump_chain = false;
            if (!variable_instance_exists(id, "dive_wall_slide_no_jump")) dive_wall_slide_no_jump = false;

            var _allow_dive_wall_jump = !dive_wall_jump_used;

            air_attack_type = "";
            is_air_attacking = false;
            is_diving = false;
            dive_initialized = false;
            dive_available = false;
            dive_ground_slide = false;
            dive_wall_jump_chain = _allow_dive_wall_jump;
            dive_wall_slide_no_jump = !_allow_dive_wall_jump;
            image_angle = 0;
            roll_draw_angle = 0;
            slide_boost_jump = false;
            wanted_xspd = 0;
            wanted_yspd = 0;

            if (!variable_instance_exists(id, "force_wall_slide_timer")) force_wall_slide_timer = 0;
            force_wall_slide_timer = max(force_wall_slide_timer, 8);
            going_left = step < 0;
            facing_left = going_left;
            is_wall_sliding = true;
            wall_jump_cooldown = 0;

            if (yspd < 0) yspd = 0;
            yspd = min(max(yspd, 1), 2);
        }

        var _door_wall_slide = !_dive_through_door
            && place_meeting(x + step, y, oSpiningDoor_dive)
            && !grounded_now;

        if (_door_wall_slide) {
            if (!variable_instance_exists(id, "force_wall_slide_timer")) force_wall_slide_timer = 0;
            force_wall_slide_timer = max(force_wall_slide_timer, 8);
        }

        xspd = 0;
        break;
    }

    x += step;
    move_amount -= _subPixel;
}


}