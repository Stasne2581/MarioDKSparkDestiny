var _menu_transition = variable_global_exists("start_menu_camera_transition_active") && global.start_menu_camera_transition_active;

if (_menu_transition) {
    var _p = variable_global_exists("start_menu_camera_transition_progress") ? clamp(global.start_menu_camera_transition_progress, 0, 1) : 0;
    var _smooth = _p * _p * (3 - 2 * _p);
    var _player = instance_exists(oPlayer_world) ? instance_find(oPlayer_world, 0) : noone;

    var _target_x = (_player != noone) ? _player.x : title_menu_camera_x;
    var _target_y = (_player != noone) ? _player.y : title_menu_camera_y;
    var _target_z = (_player != noone) ? global.height_player_z : title_menu_camera_z;

    from_x = lerp(title_menu_camera_x, _target_x, _smooth);
    from_y = lerp(title_menu_camera_y, _target_y, _smooth);
    from_z = lerp(title_menu_camera_z, _target_z, _smooth);
    exit;
}

if ((variable_global_exists("start_menu_active") && global.start_menu_active)
    || (variable_global_exists("start_menu_fade_out_active") && global.start_menu_fade_out_active)) {
    from_x = title_menu_camera_x;
    from_y = title_menu_camera_y;
    from_z = title_menu_camera_z;
    exit;
}

if (!instance_exists(oPlayer_world)) exit;

var _map_target = variable_global_exists("map_view_active") ? global.map_view_active : false;
var _map_speed = 0.04;
if (_map_target) {
    map_view_transition = min(1, map_view_transition + _map_speed);
} else {
    map_view_transition = max(0, map_view_transition - _map_speed);
}

var target_x = oPlayer_world.x;
var target_y = oPlayer_world.y;
var target_z = variable_instance_exists(oPlayer_world, "z") ? oPlayer_world.z : global.height_player_z;

// In map view, lerp the look-at point to the fixed center
if (map_view_transition > 0) {
    target_x = lerp(target_x, map_view_look_x, map_view_transition);
    target_y = lerp(target_y, map_view_look_y, map_view_transition);
}

var _online_world_camera = scr_online_gameplay_active();
var _online_world_target = _online_world_camera ? scr_online_actor_instance_by_name(string(global.online_local_character)) : noone;

if (_online_world_target != noone) {
    target_x = _online_world_target.x;
    target_y = _online_world_target.y;
    target_z = variable_instance_exists(_online_world_target, "z") ? _online_world_target.z : target_z;
} else if (!_online_world_camera && scr_multiplayer_active() && instance_exists(oDonkey_kong_world)) {
    var _dk_world = instance_find(oDonkey_kong_world, 0);
    target_x = (target_x + _dk_world.x) * 0.5;
    target_y = (target_y + _dk_world.y) * 0.5;
    var _dk_z = variable_instance_exists(_dk_world, "z") ? _dk_world.z : target_z;
    target_z = (target_z + _dk_z) * 0.5;
}

from_x = target_x;
from_y = target_y;
from_z = target_z;
