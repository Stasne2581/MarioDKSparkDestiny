if ((variable_global_exists("is_paused") && global.is_paused) || (variable_global_exists("is_freeze") && global.is_freeze)) {
    image_speed = 0;
    exit;
}

var _move_dir = point_direction(x, y, target_x, target_y);
var _home_dir = point_direction(x, y, home_x, home_y);

if (is_dead) {
    image_alpha -= 0.08;
    x += emerge_x;
    y += emerge_y;
    if (image_alpha <= 0) instance_destroy();
    exit;
}

var _actor_near = false;
var _pipe = variable_instance_exists(id, "pipe_owner") ? pipe_owner : noone;

if (_pipe != noone && instance_exists(_pipe)) {
    var _pad = 2;
    var _p_left   = _pipe.bbox_left   - _pad;
    var _p_right  = _pipe.bbox_right  + _pad;
    var _p_top    = _pipe.bbox_top    - _pad;
    var _p_bottom = _pipe.bbox_bottom + _pad;

    var _m = instance_nearest(_pipe.x, _pipe.y, oPlayer);
    if (_m != noone
        && _m.bbox_left <= _p_right && _m.bbox_right >= _p_left
        && _m.bbox_top  <= _p_bottom && _m.bbox_bottom >= _p_top) {
        _actor_near = true;
    }

    var _dk = instance_nearest(_pipe.x, _pipe.y, oDonkey_kong);
    if (_dk != noone
        && _dk.bbox_left <= _p_right && _dk.bbox_right >= _p_left
        && _dk.bbox_top  <= _p_bottom && _dk.bbox_bottom >= _p_top) {
        _actor_near = true;
    }
}

switch (state) {
    case "hidden":
        image_speed = 0;
        image_index = 0;
        if (_actor_near) {
            wait_timer = max(1, round(2 * room_speed));
            break;
        }

        wait_timer--;
        if (wait_timer <= 0) {
            state = "rising";
        }
        break;

    case "rising":
        image_speed = 0.3;
        if (point_distance(x, y, target_x, target_y) <= move_speed) {
            x = target_x;
            y = target_y;
            state = "at_top";
            wait_timer = max(1, round(3 * room_speed));
        } else {
            x += lengthdir_x(move_speed, _move_dir);
            y += lengthdir_y(move_speed, _move_dir);
        }
        break;

    case "at_top":
        image_speed = 0.3;
        wait_timer--;
        if (wait_timer <= 0) {
            state = "descending";
        }
        break;

    case "descending":
        image_speed = 0.3;
        if (point_distance(x, y, home_x, home_y) <= move_speed) {
            x = home_x;
            y = home_y;
            state = "hidden";
            wait_timer = max(1, round(3 * room_speed));
        } else {
            x += lengthdir_x(move_speed, _home_dir);
            y += lengthdir_y(move_speed, _home_dir);
        }
        break;
}



var _emerged_amount = point_distance(x, y, home_x, home_y);
var _can_hurt = state != "hidden" && _emerged_amount > 10;

if (_can_hurt) {
    var _p = instance_place(x, y, oPlayer);
    if (_p != noone && (!variable_instance_exists(_p, "invincible") || !_p.invincible)) {
        _p.hp -= 1;
        _p.invincible = true;
        _p.inv_timer = _p.inv_duration;
    }

    var _k = instance_place(x, y, oDonkey_kong);
    if (_k != noone && (!variable_instance_exists(_k, "invincible") || !_k.invincible)) {
        _k.hp -= 1;
        _k.invincible = true;
        _k.inv_timer = _k.inv_duration;
    }
}
