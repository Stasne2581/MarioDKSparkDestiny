function scr_slope_scan_surface_y(_slope, _world_x, _fallback_y)
{
    var _scan_x = clamp(_world_x, _slope.bbox_left, _slope.bbox_right);
    var _scan_top = floor(_slope.bbox_top - 2);
    var _scan_bottom = ceil(_slope.bbox_bottom + 2);

    for (var _yy = _scan_top; _yy <= _scan_bottom; _yy++)
    {
        if (instance_position(_scan_x, _yy, oSlope) == _slope)
        {
            return _yy;
        }
    }

    return _fallback_y;
}

function scr_slope_get_smooth_surface_y(_slope, _world_x, _fallback_y)
{
    var _left_x = _slope.bbox_left + 1;
    var _right_x = _slope.bbox_right - 1;

    if (_right_x <= _left_x)
    {
        return _fallback_y;
    }

    if (!variable_instance_exists(_slope, "__slope_smooth_ready"))
    {
        variable_instance_set(_slope, "__slope_surface_left_x", _left_x);
        variable_instance_set(_slope, "__slope_surface_right_x", _right_x);
        variable_instance_set(_slope, "__slope_surface_left_y", scr_slope_scan_surface_y(_slope, _left_x, _fallback_y));
        variable_instance_set(_slope, "__slope_surface_right_y", scr_slope_scan_surface_y(_slope, _right_x, _fallback_y));
        variable_instance_set(_slope, "__slope_smooth_ready", true);
    }

    _left_x = variable_instance_get(_slope, "__slope_surface_left_x");
    _right_x = variable_instance_get(_slope, "__slope_surface_right_x");

    var _left_y = variable_instance_get(_slope, "__slope_surface_left_y");
    var _right_y = variable_instance_get(_slope, "__slope_surface_right_y");
    var _t = clamp((_world_x - _left_x) / max(1, _right_x - _left_x), 0, 1);

    return lerp(_left_y, _right_y, _t);
}

function scr_slope_get_actor_lift(_contact)
{
    if (is_undefined(_contact)) return 0;

    var _base_lift = variable_instance_exists(id, "slope_stand_offset") ? slope_stand_offset : 2;

    if (object_index != oPlayer && object_index != oDonkey_kong)
    {
        return 0;
    }

    return _base_lift;
}

function scr_slope_get_y(_slope, _probe_x)
{
    if (argument_count < 2) _probe_x = x;

    return scr_slope_get_smooth_surface_y(_slope, _probe_x, _slope.bbox_top);
}

function scr_slope_get_contact_at(_probe_x, _base_bottom, _look_ahead)
{
    if (argument_count < 3) _look_ahead = 4;

    var probe_y_start = floor(_base_bottom - 4);
    var probe_y_end = ceil(_base_bottom + max(6, _look_ahead));

    for (var yy = probe_y_start; yy <= probe_y_end; yy++)
    {
        var slope = instance_position(_probe_x, yy, oSlope);

        if (slope != noone)
        {
            return {
                inst: slope,
                surface_y: scr_slope_get_smooth_surface_y(slope, _probe_x, yy),
                probe_x: _probe_x
            };
        }
    }

    return undefined;
}

function scr_slope_get_contact(_probe_x, _look_ahead)
{
    if (argument_count < 1) _probe_x = x;
    if (argument_count < 2) _look_ahead = 4;

    return scr_slope_get_contact_at(_probe_x, bbox_bottom, _look_ahead);
}

function scr_slope_get_player_contact(_look_ahead)
{
    if (argument_count < 1) _look_ahead = 4;

    var move_sign = sign(xspd);
    var left_probe_x = bbox_left + 2;
    var right_probe_x = bbox_right - 2;
    var mid_probe_x = clamp(x, left_probe_x, right_probe_x);

    if (abs(xspd) < 0.1)
    {
        var idle_left_contact = scr_slope_get_contact(left_probe_x, _look_ahead);
        var idle_mid_contact = scr_slope_get_contact(mid_probe_x, _look_ahead);
        var idle_right_contact = scr_slope_get_contact(right_probe_x, _look_ahead);

        if (!is_undefined(idle_mid_contact))
        {
            return idle_mid_contact;
        }

        if (!is_undefined(idle_left_contact) && !is_undefined(idle_right_contact))
        {
            return {
                inst: idle_left_contact.inst,
                surface_y: (idle_left_contact.surface_y + idle_right_contact.surface_y) * 0.5,
                probe_x: mid_probe_x
            };
        }

        return !is_undefined(idle_left_contact) ? idle_left_contact : idle_right_contact;
    }

    var contact = scr_slope_get_contact(mid_probe_x, _look_ahead);

    if (is_undefined(contact) && move_sign != 0)
    {
        var lead_probe_x = clamp(mid_probe_x + move_sign * clamp(abs(xspd) * 0.35 + 2, 2, 5), left_probe_x, right_probe_x);

        if (lead_probe_x != mid_probe_x)
        {
            contact = scr_slope_get_contact(lead_probe_x, _look_ahead);
        }
    }

    if (is_undefined(contact) && move_sign == 0 && right_probe_x != mid_probe_x)
    {
        contact = scr_slope_get_contact(right_probe_x, _look_ahead);
    }

    return contact;
}

function scr_slope_get_enemy_contact(_look_ahead, _lead_pixels)
{
    if (argument_count < 1) _look_ahead = 4;
    if (argument_count < 2) _lead_pixels = 4;

    var move_sign = sign(xspd);
    if (move_sign == 0 && variable_instance_exists(id, "facing")) {
        move_sign = sign(facing);
    }
    if (move_sign == 0) move_sign = 1;

    var left_probe_x = bbox_left + 2;
    var right_probe_x = bbox_right - 2;
    var mid_probe_x = clamp(x, left_probe_x, right_probe_x);
    var front_probe_x = (move_sign >= 0) ? right_probe_x : left_probe_x;
    var back_probe_x = (move_sign >= 0) ? left_probe_x : right_probe_x;

    var contact = scr_slope_get_contact(front_probe_x, _look_ahead);

    if (is_undefined(contact) && mid_probe_x != front_probe_x) {
        contact = scr_slope_get_contact(mid_probe_x, _look_ahead);
    }

    if (is_undefined(contact) && back_probe_x != mid_probe_x && back_probe_x != front_probe_x) {
        contact = scr_slope_get_contact(back_probe_x, _look_ahead);
    }

    return contact;
}

function scr_slope_apply_contact(_contact)
{
    if (is_undefined(_contact)) return false;

    var feet_offset = bbox_bottom - y;
    var x_speed_abs = variable_instance_exists(id, "xspd") ? abs(xspd) : 0;
    var y_speed_abs = variable_instance_exists(id, "yspd") ? abs(yspd) : 0;
    var grounded_now = variable_instance_exists(id, "on_ground") && on_ground;
    var slope_lift = scr_slope_get_actor_lift(_contact);
    var target_y = _contact.surface_y - feet_offset - slope_lift;

    if ((yspd >= 0 || grounded_now) && y <= target_y + max(8, y_speed_abs + x_speed_abs * 3 + 3))
    {
        y = target_y;
        yspd = 0;
        on_ground = true;
        if (variable_instance_exists(id, "canJump")) canJump = max(canJump, 3);
        if (variable_instance_exists(id, "slope_support_timer")) slope_support_timer = 4;
        if (variable_instance_exists(id, "jump_state")) jump_state = "idle";
        return true;
    }

    return false;
}

function scr_slope_try_flat_edge_snap(_max_drop)
{
    if (argument_count < 1) _max_drop = 4;
    if (variable_instance_exists(id, "yspd") && yspd < -0.05) return false;

    for (var _drop = 1; _drop <= _max_drop; _drop++)
    {
        if (place_meeting(x, y + _drop, oWall)
        || place_meeting(x, y + _drop, Brick_block)
        || place_meeting(x, y + _drop, oGeyser)
        || place_meeting(x, y + _drop, Brick_block_piece)
        || place_meeting(x, y + _drop, oQblock)
        || scr_player_is_on_semisolid(_drop))
        {
            y += max(0, _drop - 1);
            if (variable_instance_exists(id, "yspd")) yspd = 0;
            if (variable_instance_exists(id, "wanted_yspd")) wanted_yspd = 0;
            if (variable_instance_exists(id, "on_ground")) on_ground = true;
            if (variable_instance_exists(id, "canJump")) canJump = max(canJump, 4);
            if (variable_instance_exists(id, "slope_support_timer")) slope_support_timer = 4;
            if (variable_instance_exists(id, "jump_state")) jump_state = "idle";
            return true;
        }
    }

    return false;
}

function scr_slope_start_ground_pound_slide(_contact)
{
    if (is_undefined(_contact)) return false;

    if (!variable_instance_exists(id, "dive_ground_slide")) dive_ground_slide = false;
    if (!variable_instance_exists(id, "dive_ground_slide_timer")) dive_ground_slide_timer = 0;
    if (!variable_instance_exists(id, "is_slope_sliding")) is_slope_sliding = false;
    if (!variable_instance_exists(id, "is_crouch_sliding")) is_crouch_sliding = false;
    if (!variable_instance_exists(id, "slope_slide_anim_timer")) slope_slide_anim_timer = 0;
    if (!variable_instance_exists(id, "slope_support_timer")) slope_support_timer = 0;
    if (!variable_instance_exists(id, "ground_pound_draw_angle")) ground_pound_draw_angle = 0;

    var _downhill_dir = -sign(_contact.inst.slope_dir);
    if (_downhill_dir == 0) _downhill_dir = (variable_instance_exists(id, "going_left") && going_left) ? -1 : 1;

    var _current_xspd = variable_instance_exists(id, "xspd") ? xspd : 0;
    var _speed = max(3.4, abs(_current_xspd) + 2.1);
    _speed = clamp(_speed, 3.4, 5.2);

    xspd = _downhill_dir * _speed;
    wanted_xspd = xspd;
    yspd = 0;
    wanted_yspd = 0;

    air_attack_type = "";
    is_air_attacking = false;
    is_diving = false;
    dive_initialized = false;
    dive_ground_slide = true;
    dive_ground_slide_timer = max(1, round(room_speed * 0.42));
    ground_pound_landing = false;
    ground_pound_landing_timer = 0;
    down_key_pressed = false;
    image_angle = 0;
    ground_pound_draw_angle = 0;
    global.in_groundpound = false;

    on_ground = true;
    canJump = max(canJump, 4);
    is_slope_sliding = true;
    is_crouch_sliding = false;
    slope_slide_anim_timer = max(slope_slide_anim_timer, 6);
    slope_support_timer = max(slope_support_timer, 4);

    audio_play_sound(ground_pound_idle_snd, 1, false, 10);
    return true;
}

function scr_slope_has_support_at(_probe_x, _base_bottom, _look_ahead, _include_geyser, _include_semisolid)
{
    if (argument_count < 3) _look_ahead = 6;
    if (argument_count < 4) _include_geyser = false;
    if (argument_count < 5) _include_semisolid = false;

    var probe_y_start = floor(_base_bottom - 1);
    var probe_y_end = ceil(_base_bottom + max(2, _look_ahead));

    for (var yy = probe_y_start; yy <= probe_y_end; yy++)
    {
        if (place_meeting(_probe_x, yy, oWall)
        || place_meeting(_probe_x, yy, Brick_block)
        || (_include_geyser && place_meeting(_probe_x, yy, oGeyser))
        || (_include_semisolid && place_meeting(_probe_x, yy, oSemiSolid)))
        {
            return true;
        }
    }

    return !is_undefined(scr_slope_get_contact_at(_probe_x, _base_bottom, _look_ahead));
}

function scr_slope_try_step_up(_step_x, _max_rise, _include_geyser, _include_semisolid, _use_enemy_contact)
{
    if (argument_count < 2) _max_rise = 6;
    if (argument_count < 3) _include_geyser = false;
    if (argument_count < 4) _include_semisolid = false;
    if (argument_count < 5) _use_enemy_contact = false;

    if (_step_x == 0) return false;

    var current_contact = _use_enemy_contact
        ? scr_slope_get_enemy_contact(_max_rise + 4, max(4, abs(xspd) + 4))
        : scr_slope_get_player_contact(_max_rise + 4);

    if (is_undefined(current_contact))
    {
        return false;
    }

    var left_offset = bbox_left - x;
    var right_offset = bbox_right - x;
    var bottom_offset = bbox_bottom - y;
    var support_sign = sign(_step_x);
    if (support_sign == 0) support_sign = 1;
    var front_offset = max(4, min(8, (bbox_right - bbox_left) * 0.5));
    var check_player_blocks = !_use_enemy_contact;

    for (var rise = 1; rise <= _max_rise; rise++)
    {
        var test_x = x + _step_x;
        var test_y = y - rise;

        var blocked = place_meeting(test_x, test_y, oWall)
            || place_meeting(test_x, test_y, Brick_block)
            || (_include_geyser && place_meeting(test_x, test_y, oGeyser))
            || (check_player_blocks && place_meeting(test_x, test_y, Brick_block_piece))
            || (check_player_blocks && place_meeting(test_x, test_y, oQblock));

        if (blocked)
        {
            continue;
        }

        var future_left = test_x + left_offset;
        var future_right = test_x + right_offset;
        var future_bottom = test_y + bottom_offset;
        var probe_x = clamp(test_x + support_sign * front_offset, future_left + 2, future_right - 2);
        var mid_probe_x = clamp(test_x, future_left + 2, future_right - 2);
        var back_probe_x = clamp(test_x - support_sign * front_offset, future_left + 2, future_right - 2);
        var future_contact = scr_slope_get_contact_at(probe_x, future_bottom, _max_rise + 4);
        if (is_undefined(future_contact) && mid_probe_x != probe_x)
        {
            future_contact = scr_slope_get_contact_at(mid_probe_x, future_bottom, _max_rise + 4);
        }
        if (is_undefined(future_contact) && back_probe_x != probe_x && back_probe_x != mid_probe_x)
        {
            future_contact = scr_slope_get_contact_at(back_probe_x, future_bottom, _max_rise + 4);
        }

        var flat_support = scr_slope_has_support_at(probe_x, future_bottom, _max_rise + 2, _include_geyser, _include_semisolid)
            || (mid_probe_x != probe_x && scr_slope_has_support_at(mid_probe_x, future_bottom, _max_rise + 2, _include_geyser, _include_semisolid))
            || (back_probe_x != probe_x && back_probe_x != mid_probe_x && scr_slope_has_support_at(back_probe_x, future_bottom, _max_rise + 2, _include_geyser, _include_semisolid));

        if (check_player_blocks)
        {
            flat_support = flat_support
                || place_meeting(probe_x, future_bottom + 1, Brick_block_piece)
                || place_meeting(probe_x, future_bottom + 1, oQblock)
                || (mid_probe_x != probe_x && place_meeting(mid_probe_x, future_bottom + 1, Brick_block_piece))
                || (mid_probe_x != probe_x && place_meeting(mid_probe_x, future_bottom + 1, oQblock))
                || (back_probe_x != probe_x && back_probe_x != mid_probe_x && place_meeting(back_probe_x, future_bottom + 1, Brick_block_piece))
                || (back_probe_x != probe_x && back_probe_x != mid_probe_x && place_meeting(back_probe_x, future_bottom + 1, oQblock));
        }

        if (!is_undefined(future_contact) || flat_support)
        {
            x = test_x;
            y = test_y;
            return true;
        }
    }

    return false;
}

function scr_slope_get_hang_surface_y(_slope, _world_x, _fallback_y)
{
    if (!variable_instance_exists(_slope, "__hang_smooth_ready"))
    {
        variable_instance_set(_slope, "__hang_left_x", _slope.bbox_left + 1);
        variable_instance_set(_slope, "__hang_right_x", _slope.bbox_right - 1);
        for (var _yy = _slope.bbox_bottom; _yy >= _slope.bbox_top; _yy--)
        {
            if (instance_position(variable_instance_get(_slope, "__hang_left_x"), _yy, oSlope_hang) == _slope)
            {
                variable_instance_set(_slope, "__hang_left_y", _yy);
                break;
            }
        }
        for (var _yy = _slope.bbox_bottom; _yy >= _slope.bbox_top; _yy--)
        {
            if (instance_position(variable_instance_get(_slope, "__hang_right_x"), _yy, oSlope_hang) == _slope)
            {
                variable_instance_set(_slope, "__hang_right_y", _yy);
                break;
            }
        }
        variable_instance_set(_slope, "__hang_smooth_ready", true);
    }

    var _left_x = variable_instance_get(_slope, "__hang_left_x");
    var _right_x = variable_instance_get(_slope, "__hang_right_x");
    var _left_y = variable_instance_exists(_slope, "__hang_left_y") ? variable_instance_get(_slope, "__hang_left_y") : _fallback_y;
    var _right_y = variable_instance_exists(_slope, "__hang_right_y") ? variable_instance_get(_slope, "__hang_right_y") : _fallback_y;
    var _t = clamp((_world_x - _left_x) / max(1, _right_x - _left_x), 0, 1);

    return lerp(_left_y, _right_y, _t);
}

function scr_collision_slope()
{
    var x_speed_abs = variable_instance_exists(id, "xspd") ? abs(xspd) : 0;
    var y_speed_abs = variable_instance_exists(id, "yspd") ? abs(yspd) : 0;
    var slope_contact = scr_slope_get_player_contact(max(6, y_speed_abs + x_speed_abs * 3 + 4));
    return scr_slope_apply_contact(slope_contact);
}
