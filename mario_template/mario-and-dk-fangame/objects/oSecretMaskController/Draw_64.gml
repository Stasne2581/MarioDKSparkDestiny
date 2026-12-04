if (!debug_draw_mask) exit;
if (mask_sprite == noone) exit;

var _cam = view_camera[0];
if (_cam == -1) exit;

var _vx = camera_get_view_x(_cam);
var _vy = camera_get_view_y(_cam);
var _vw = max(1, camera_get_view_width(_cam));
var _vh = max(1, camera_get_view_height(_cam));
var _gw = max(1, display_get_gui_width());
var _gh = max(1, display_get_gui_height());
var _sx = _gw / _vw;
var _sy = _gh / _vh;
debug_gui_vx = _vx;
debug_gui_vy = _vy;
debug_gui_sx = _sx;
debug_gui_sy = _sy;

var _active = false;
if (variable_instance_exists(id, "secret_active")) _active = secret_active;

var _debug_col = _active ? c_lime : c_fuchsia;

draw_set_alpha(0.18);
with (oSecretPassage) {
    var _margin_x = variable_instance_exists(id, "detect_margin_x") ? detect_margin_x : 24;
    var _margin_top = variable_instance_exists(id, "detect_margin_top") ? detect_margin_top : 16;
    var _margin_bottom = variable_instance_exists(id, "detect_margin_bottom") ? detect_margin_bottom : 112;
    draw_rectangle_color(
        (bbox_left - _margin_x - other.debug_gui_vx) * other.debug_gui_sx,
        (bbox_top - _margin_top - other.debug_gui_vy) * other.debug_gui_sy,
        (bbox_right + _margin_x - other.debug_gui_vx) * other.debug_gui_sx,
        (bbox_bottom + _margin_bottom - other.debug_gui_vy) * other.debug_gui_sy,
        c_aqua,
        c_aqua,
        c_blue,
        c_blue,
        false
    );

    draw_rectangle_color(
        (bbox_left - other.debug_gui_vx) * other.debug_gui_sx,
        (bbox_top - other.debug_gui_vy) * other.debug_gui_sy,
        (bbox_right - other.debug_gui_vx) * other.debug_gui_sx,
        (bbox_bottom - other.debug_gui_vy) * other.debug_gui_sy,
        c_yellow,
        c_yellow,
        c_red,
        c_red,
        false
    );
}

draw_set_alpha(0.82);
with (oSecretPassage) {
    draw_rectangle_color(
        (bbox_left - other.debug_gui_vx) * other.debug_gui_sx,
        (bbox_top - other.debug_gui_vy) * other.debug_gui_sy,
        (bbox_right - other.debug_gui_vx) * other.debug_gui_sx,
        (bbox_bottom - other.debug_gui_vy) * other.debug_gui_sy,
        c_yellow,
        c_yellow,
        c_red,
        c_red,
        true
    );
}

draw_set_alpha(0.55);
draw_sprite_ext(
    mask_sprite,
    0,
    (mask_x - _vx) * _sx,
    (mask_y - _vy) * _sy,
    mask_xscale * _sx,
    mask_yscale * _sy,
    mask_angle,
    _debug_col,
    1
);

draw_set_alpha(1);
draw_set_color(c_white);

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_text(16, 16, "SECRET MASK " + (_active ? "ON" : "OFF") + " / layer: " + string(secret_layer_name));
