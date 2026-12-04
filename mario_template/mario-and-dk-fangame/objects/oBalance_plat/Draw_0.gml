var _pulley_y = y + pulley_y_offset;
var _left_pulley_x = x - pulley_spacing * 0.5;
var _right_pulley_x = x + pulley_spacing * 0.5;

var _left_platform_x = x - platform_spacing * 0.5;
var _right_platform_x = x + platform_spacing * 0.5;
var _left_platform_y = y + platform_y_offset + balance_offset;
var _right_platform_y = y + platform_y_offset - balance_offset;

if (variable_instance_exists(id, "left_platform") && instance_exists(left_platform)) {
    _left_platform_x = left_platform.x;
    _left_platform_y = left_platform.y;
}

if (variable_instance_exists(id, "right_platform") && instance_exists(right_platform)) {
    _right_platform_x = right_platform.x;
    _right_platform_y = right_platform.y;
}

var _string_width = max(1, sprite_get_width(plat_sting));
var _horizontal_scale = max(0.01, pulley_spacing / _string_width);
draw_sprite_ext(plat_sting, 0, x, _pulley_y, _horizontal_scale, 1, 0, c_white, 1);

var _left_rope_len = max(1, _left_platform_y - _pulley_y);
var _right_rope_len = max(1, _right_platform_y - _pulley_y);
draw_sprite_ext(plat_sting, 0, _left_pulley_x, _pulley_y + _left_rope_len * 0.5, _left_rope_len / _string_width, 1, 90, c_white, 1);
draw_sprite_ext(plat_sting, 0, _right_pulley_x, _pulley_y + _right_rope_len * 0.5, _right_rope_len / _string_width, 1, 90, c_white, 1);

draw_sprite_ext(rotating_string_ball, 0, _left_pulley_x, _pulley_y, 1, 1, ball_angle, c_white, 1);
draw_sprite_ext(rotating_string_ball, 0, _right_pulley_x, _pulley_y, 1, 1, -ball_angle, c_white, 1);

draw_sprite_ext(plat_side, 0, _left_platform_x, _left_platform_y, platform_xscale, 1, 0, c_white, 1);
draw_sprite_ext(plat_side, 0, _right_platform_x, _right_platform_y, platform_xscale, 1, 0, c_white, 1);
