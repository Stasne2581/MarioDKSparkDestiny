if (variable_global_exists("is_paused") && global.is_paused) exit;
if (variable_global_exists("is_freeze") && global.is_freeze) exit;

if (!variable_instance_exists(id, "balance_velocity")) balance_velocity = 0;
if (!variable_instance_exists(id, "balance_accel")) balance_accel = 0.035;
if (!variable_instance_exists(id, "balance_drag")) balance_drag = 0.9;

if (!variable_instance_exists(id, "left_platform") || !instance_exists(left_platform)) {
    left_platform = instance_create_depth(x - platform_spacing * 0.5, y + platform_y_offset + balance_offset, depth, oBalance_plat_collision);
    left_platform.owner = id;
    left_platform.side_index = -1;
    left_platform.visible = false;
}

if (!variable_instance_exists(id, "right_platform") || !instance_exists(right_platform)) {
    right_platform = instance_create_depth(x + platform_spacing * 0.5, y + platform_y_offset - balance_offset, depth, oBalance_plat_collision);
    right_platform.owner = id;
    right_platform.side_index = 1;
    right_platform.visible = false;
}

left_platform.image_xscale = platform_xscale;
left_platform.image_yscale = 1;
right_platform.image_xscale = platform_xscale;
right_platform.image_yscale = 1;

var _left_weight = 0;
var _right_weight = 0;
var _active_snap = max(rider_snap, abs(balance_velocity) + 16);
var _neutral_y = y + platform_y_offset;
var _left_pin_offset = undefined;
var _right_pin_offset = undefined;
var _ground_locked = false;

var _player = instance_find(oPlayer, 0);
if (_player != noone) {
    if (scr_balance_plat_actor_on_top(_player, left_platform, _active_snap)) _left_weight += 1;
    if (scr_balance_plat_actor_on_top(_player, right_platform, _active_snap)) _right_weight += 1;
    if (scr_balance_plat_actor_ground_locks_platform(_player, left_platform, _active_snap)) _ground_locked = true;
    if (scr_balance_plat_actor_ground_locks_platform(_player, right_platform, _active_snap)) _ground_locked = true;

    var _player_left_pin = scr_balance_plat_floor_pin_offset(_player, left_platform, _neutral_y, 1, max_drop, _active_snap);
    if (!is_undefined(_player_left_pin)) _left_pin_offset = is_undefined(_left_pin_offset) ? _player_left_pin : max(_left_pin_offset, _player_left_pin);

    var _player_right_pin = scr_balance_plat_floor_pin_offset(_player, right_platform, _neutral_y, -1, max_drop, _active_snap);
    if (!is_undefined(_player_right_pin)) _right_pin_offset = is_undefined(_right_pin_offset) ? _player_right_pin : min(_right_pin_offset, _player_right_pin);
}

var _dk = instance_find(oDonkey_kong, 0);
if (_dk != noone) {
    if (scr_balance_plat_actor_on_top(_dk, left_platform, _active_snap)) _left_weight += 1;
    if (scr_balance_plat_actor_on_top(_dk, right_platform, _active_snap)) _right_weight += 1;
    if (scr_balance_plat_actor_ground_locks_platform(_dk, left_platform, _active_snap)) _ground_locked = true;
    if (scr_balance_plat_actor_ground_locks_platform(_dk, right_platform, _active_snap)) _ground_locked = true;

    var _dk_left_pin = scr_balance_plat_floor_pin_offset(_dk, left_platform, _neutral_y, 1, max_drop, _active_snap);
    if (!is_undefined(_dk_left_pin)) _left_pin_offset = is_undefined(_left_pin_offset) ? _dk_left_pin : max(_left_pin_offset, _dk_left_pin);

    var _dk_right_pin = scr_balance_plat_floor_pin_offset(_dk, right_platform, _neutral_y, -1, max_drop, _active_snap);
    if (!is_undefined(_dk_right_pin)) _right_pin_offset = is_undefined(_right_pin_offset) ? _dk_right_pin : min(_right_pin_offset, _dk_right_pin);
}

balance_target = _ground_locked ? balance_offset : clamp((_left_weight - _right_weight) * max_drop, -max_drop, max_drop);

if (_ground_locked) {
    balance_velocity = 0;
} else if (!is_undefined(_left_pin_offset) && !is_undefined(_right_pin_offset)) {
    balance_target = balance_offset;
    balance_velocity = 0;
} else {
    if (!is_undefined(_left_pin_offset)) balance_target = max(balance_target, _left_pin_offset);
    if (!is_undefined(_right_pin_offset)) balance_target = min(balance_target, _right_pin_offset);
}

var _prev_offset = balance_offset;
if (!_ground_locked) {
    var _force = (balance_target - balance_offset) * balance_accel;
    balance_velocity = (balance_velocity + _force) * balance_drag;
    balance_velocity = clamp(balance_velocity, -balance_speed, balance_speed);

    if (abs(balance_target - balance_offset) <= 0.05 && abs(balance_velocity) <= 0.05) {
        balance_offset = balance_target;
        balance_velocity = 0;
    } else {
        balance_offset += balance_velocity;

        var _clamped_offset = clamp(balance_offset, -max_drop, max_drop);
        if (_clamped_offset != balance_offset) {
            balance_offset = _clamped_offset;
            balance_velocity = 0;
        }
    }

    if (!is_undefined(_left_pin_offset) && balance_offset < _left_pin_offset) {
        balance_offset = _left_pin_offset;
        balance_velocity = 0;
    }

    if (!is_undefined(_right_pin_offset) && balance_offset > _right_pin_offset) {
        balance_offset = _right_pin_offset;
        balance_velocity = 0;
    }
}

ball_angle += (balance_offset - _prev_offset) * ball_rotate_speed;

var _left_prev_y = left_platform.y;
var _left_prev_left = left_platform.bbox_left;
var _left_prev_top = left_platform.bbox_top;
var _left_prev_right = left_platform.bbox_right;
var _left_prev_bottom = left_platform.bbox_bottom;

var _right_prev_y = right_platform.y;
var _right_prev_left = right_platform.bbox_left;
var _right_prev_top = right_platform.bbox_top;
var _right_prev_right = right_platform.bbox_right;
var _right_prev_bottom = right_platform.bbox_bottom;

left_platform.x = x - platform_spacing * 0.5;
left_platform.y = _neutral_y + balance_offset;
right_platform.x = x + platform_spacing * 0.5;
right_platform.y = _neutral_y - balance_offset;

var _left_delta_y = left_platform.y - _left_prev_y;
var _right_delta_y = right_platform.y - _right_prev_y;

if (_player != noone) {
    scr_balance_plat_carry_actor(_player, left_platform, _left_prev_left, _left_prev_top, _left_prev_right, _left_prev_bottom, _left_delta_y, _active_snap);
    scr_balance_plat_carry_actor(_player, right_platform, _right_prev_left, _right_prev_top, _right_prev_right, _right_prev_bottom, _right_delta_y, _active_snap);
}

if (_dk != noone) {
    scr_balance_plat_carry_actor(_dk, left_platform, _left_prev_left, _left_prev_top, _left_prev_right, _left_prev_bottom, _left_delta_y, _active_snap);
    scr_balance_plat_carry_actor(_dk, right_platform, _right_prev_left, _right_prev_top, _right_prev_right, _right_prev_bottom, _right_delta_y, _active_snap);
}
