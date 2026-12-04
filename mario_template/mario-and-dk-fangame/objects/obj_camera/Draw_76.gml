var _menu_transition = variable_global_exists("start_menu_camera_transition_active") && global.start_menu_camera_transition_active;
var _transition_progress = _menu_transition && variable_global_exists("start_menu_camera_transition_progress")
    ? clamp(global.start_menu_camera_transition_progress, 0, 1)
    : 0;
var _transition_smooth = _transition_progress * _transition_progress * (3 - 2 * _transition_progress);
var _title_menu_camera = _menu_transition
    || (variable_global_exists("start_menu_active") && global.start_menu_active)
    || (variable_global_exists("start_menu_fade_out_active") && global.start_menu_fade_out_active);

if (!_title_menu_camera && !instance_exists(oPlayer_world)) exit;

camera_set_view_size(cam, global.res_w, global.res_h);
camera_set_view_pos(cam, 0, 0);
camera_set_proj_mat(cam, proj_mat);

var _distance_xy = _title_menu_camera ? title_menu_distance_xy : cam_distance_xy;
var _distance_z = _title_menu_camera ? title_menu_distance_z : cam_distance_z;
var _angle_x = _title_menu_camera ? title_menu_angle_x : cam_angle_x;
var _camera_x_offset = _title_menu_camera ? title_menu_camera_x_offset : 0;

// Map view transition
var _map_t = variable_global_exists("map_view_active") ? map_view_transition : 0;
if (_map_t > 0) {
    var _map_ease = _map_t * _map_t * (3 - 2 * _map_t);
    _distance_xy = lerp(_distance_xy, map_view_distance_xy, _map_ease);
    _distance_z = lerp(_distance_z, map_view_distance_z, _map_ease);
    _angle_x = lerp(_angle_x, map_view_angle_x, _map_ease);
}

if (_menu_transition) {
    _distance_xy = lerp(title_menu_distance_xy, cam_distance_xy, _transition_smooth);
    _distance_z = lerp(title_menu_distance_z, cam_distance_z, _transition_smooth);
    _angle_x = lerp(title_menu_angle_x, cam_angle_x, _transition_smooth);
    _camera_x_offset = lerp(title_menu_camera_x_offset, 0, _transition_smooth);
}

if (!_title_menu_camera && !scr_online_gameplay_active() && scr_multiplayer_active() && instance_exists(oPlayer_world) && instance_exists(oDonkey_kong_world)) {
    var _wm_mario = instance_find(oPlayer_world, 0);
    var _wm_dk = instance_find(oDonkey_kong_world, 0);
    var _wm_dist = point_distance(_wm_mario.x, _wm_mario.y, _wm_dk.x, _wm_dk.y);
    var _wm_zoom = clamp((_wm_dist - 90) / 620, 0, 1);
    _distance_xy *= lerp(1.12, 2.35, _wm_zoom);
    _distance_z *= lerp(1.08, 2.02, _wm_zoom);
}

var cam_x = from_x + _camera_x_offset;
var cam_y = from_y + _distance_xy;
var cam_z = from_z + _distance_z;

var look_x = from_x;
var look_y = from_y;
var look_z = cam_z + tan(degtorad(_angle_x)) * _distance_xy;

// Z-rotation for map view (45° diamond perspective)
if (_map_t > 0.01) {
    var _rot = degtorad(map_view_angle_z * _map_t);
    var _dx = cam_x - look_x;
    var _dy = cam_y - look_y;
    cam_x = look_x + _dx * cos(_rot) - _dy * sin(_rot);
    cam_y = look_y + _dx * sin(_rot) + _dy * cos(_rot);
}

view_mat = matrix_build_lookat(
    cam_x,
    cam_y,
    cam_z,

    look_x,
    look_y,
    look_z,

    0, 0, 1
);

camera_set_view_mat(cam, view_mat);
