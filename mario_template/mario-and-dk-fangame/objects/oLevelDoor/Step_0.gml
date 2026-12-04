pipe_type = clamp(round(door_type), 0, 1);
pipe_id = string(door_id);
target_pipe_id = string(target_door_id);
pipe_direction = "up";
pipe_enter_distance = max(0, enter_distance);
pipe_enter_frames = max(1, enter_frames);

if (!variable_instance_exists(id, "door_open_timer")) door_open_timer = 0;
if (!variable_instance_exists(id, "door_open_amount")) door_open_amount = 0;
if (!variable_instance_exists(id, "door_up_was_down")) door_up_was_down = false;

if (door_open_timer > 0) door_open_timer--;

var _open_target = door_open_timer > 0 ? 1 : 0;
door_open_amount = lerp(door_open_amount, _open_target, 0.32);
if (abs(door_open_amount - _open_target) < 0.01) door_open_amount = _open_target;

if (!variable_global_exists("pipe_transition_busy")) global.pipe_transition_busy = false;

if (door_cooldown > 0) door_cooldown--;

var _pad_up = scr_gamepad_any_connected()
    && (scr_gamepad_button_check(gp_padu) || scr_gamepad_axis_value(gp_axislv) < -0.5);
var _up_held = (variable_global_exists("key_up") && global.key_up) || keyboard_check(vk_up) || _pad_up;
var _up_pressed = _up_held && !door_up_was_down;
door_up_was_down = _up_held;

if (door_cooldown > 0) exit;

var _actor = collision_rectangle(bbox_left - 10, bbox_top - 2, bbox_right + 10, bbox_bottom + 8, oPlayer, false, true);
if (_actor != noone && variable_instance_exists(_actor, "mario_is_controlled") && !_actor.mario_is_controlled)
    _actor = noone;
if (_actor == noone) {
    var _dk = collision_rectangle(bbox_left - 10, bbox_top - 2, bbox_right + 10, bbox_bottom + 8, oDonkey_kong, false, true);
    if (_dk != noone && variable_instance_exists(_dk, "dk_is_controlled") && _dk.dk_is_controlled)
        _actor = _dk;
}
if (_actor == noone) exit;
if (variable_instance_exists(_actor, "pipe_state") && _actor.pipe_state != "none") exit;

if (_up_pressed) {
    door_cooldown = 12;
    door_open_timer = max(door_open_timer, pipe_enter_frames + 8);
    scr_pipe_start(_actor, id);
}
