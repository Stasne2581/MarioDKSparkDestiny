var _dir = scr_map3d_pipe_direction(pillar_direction);
var _base_x = x;
var _base_y = y;
var _base_z = pillar_z + 192;
var _base_z2 = _base_z - 43;


if (variable_instance_exists(id, "editor_3d_x_offset")) _base_x += editor_3d_x_offset;
if (variable_instance_exists(id, "editor_3d_y_offset")) _base_y += editor_3d_y_offset;
if (variable_instance_exists(id, "editor_3d_z_offset")) _base_z += editor_3d_z_offset;

if (scr_map3d_switch_culled(_base_x, _base_y, 1000)) exit;

z = _base_z;
image_alpha = pillar_alpha;

var _proj_a = pillar_alpha;
var _player = instance_nearest(x, y, oPlayer_world);
if (_player != noone) {
    var _dx = x - _player.x;
    var _dy = y - _player.y;
    var _dist = point_distance(0, 0, _dx, _dy);
    var _behind = (_dy > 0);
    var _fade_radius = 120;
    if (_dist < _fade_radius && _behind) {
        _proj_a = pillar_alpha * clamp(_dist / _fade_radius, 0, 1);
    }
}

var _radius = max(0, pillar_radius);
var _radius2 = max(0, 24);
var _length = max(0, pillar_length);
var _length2 = 43
var _xscale = image_xscale;
var _yscale = image_yscale;
var _alpha = _proj_a;
var _colour = image_blend;
var _shadow_size = 1 + min(0.7, _length / 230);
scr_world_shadow_draw_flat_sprite(toad_house_base_plate, 0, _base_x, _base_y, scr_world_shadow_ground_z(_base_z), image_angle, _xscale, _yscale, _alpha, _shadow_size);

var _cf = color_frame;

var _use_zwrite = (_alpha >= 0.99);
gpu_set_zwriteenable(_use_zwrite);

scr_map3d_pipe_submit_side(toad_house_base_plate_wall, _dir, _base_x, _base_y, _base_z, _radius, _length, 180, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_base_plate_angle, _dir, _base_x - 2, _base_y, _base_z, _radius, _length, 135, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_base_plate_angle, _dir, _base_x - 1, _base_y + 1, _base_z, _radius, _length, -135, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_base_plate_wall, _dir, _base_x, _base_y, _base_z, _radius, _length, 90, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_base_plate_wall, _dir, _base_x, _base_y, _base_z, _radius, _length, -90, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_base_plate_angle, _dir, _base_x + 2, _base_y, _base_z, _radius, _length, 45, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_base_plate_angle, _dir, _base_x + 1, _base_y + 1, _base_z, _radius, _length, -45, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_base_plate_wall, _dir, _base_x, _base_y, _base_z, _radius, _length, 0, _xscale, _yscale, _colour, _alpha, _cf);

scr_map3d_pipe_submit_cap(toad_house_base_plate, _dir, _base_x, _base_y, _base_z, _length, _xscale, _yscale, _colour, _alpha, _cf);

scr_map3d_pipe_submit_side(toad_house_wall, _dir, _base_x, _base_y, _base_z2, _radius2, _length2, 180, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_wall_diago, _dir, _base_x - 2, _base_y - 3, _base_z2, _radius2, _length2, 135, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_wall_window, _dir, _base_x - 2, _base_y + 3, _base_z2, _radius2, _length2, -135, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_wall, _dir, _base_x, _base_y, _base_z2, _radius2, _length2, 90, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_wall_door, _dir, _base_x, _base_y, _base_z2, _radius2, _length2, -90, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_wall_diago, _dir, _base_x + 2, _base_y - 3, _base_z2, _radius2, _length2, 45, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_wall_window, _dir, _base_x + 2, _base_y + 3, _base_z2, _radius2, _length2, -45, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(toad_house_wall, _dir, _base_x, _base_y, _base_z2, _radius2, _length2, 0, _xscale, _yscale, _colour, _alpha, _cf);

var _roof_r1 = 10;
var _roof_h1 = 14;
var _roof_br = 16;
var _roof_bh = 12;
var _roof_r2 = 38;
var _roof_h2 = 32;
var _roof_r3 = 23;
var _roof_h3 = 15;
var _roof_total = _roof_h1 + _roof_h2 + _roof_h3;
var _roof_top = _base_z2 - _roof_total + 20;

var _col_up = make_color_rgb($de, $1d, $08);
var _col_down = color_rgb;
var _tri_hw = 25;

scr_map3d_pipe_submit_tilted_side(roof_wall_up_angle, _dir, _base_x, _base_y + 1, _roof_top, _roof_r3, _roof_h3, 180, _xscale, _yscale, _colour, _alpha, -60, _cf);
scr_map3d_pipe_submit_tilted_side(roof_wall_up_angle, _dir, _base_x, _base_y + 1, _roof_top, _roof_r3, _roof_h3, 135, _xscale, _yscale, _colour, _alpha, -60, _cf);
scr_map3d_pipe_submit_tilted_side(roof_wall_up_angle, _dir, _base_x, _base_y + 1, _roof_top, _roof_r3, _roof_h3, -135, _xscale, _yscale, _colour, _alpha, -60, _cf);
scr_map3d_pipe_submit_tilted_side(roof_wall_up_angle, _dir, _base_x, _base_y + 1, _roof_top, _roof_r3, _roof_h3, 90, _xscale, _yscale, _colour, _alpha, -60, _cf);
scr_map3d_pipe_submit_tilted_side(roof_wall_up_angle, _dir, _base_x, _base_y + 1, _roof_top, _roof_r3, _roof_h3, -90, _xscale, _yscale, _colour, _alpha, -60, _cf);
scr_map3d_pipe_submit_tilted_side(roof_wall_up_angle, _dir, _base_x, _base_y + 1, _roof_top, _roof_r3, _roof_h3, 45, _xscale, _yscale, _colour, _alpha, -60, _cf);
scr_map3d_pipe_submit_tilted_side(roof_wall_up_angle, _dir, _base_x, _base_y + 1, _roof_top, _roof_r3, _roof_h3, -45, _xscale, _yscale, _colour, _alpha, -60, _cf);
scr_map3d_pipe_submit_tilted_side(roof_wall_up_angle, _dir, _base_x, _base_y + 1, _roof_top, _roof_r3, _roof_h3, 0, _xscale, _yscale, _colour, _alpha, -60, _cf);

var _roof_z2 = _roof_top + _roof_h3;
scr_map3d_pipe_submit_side(roof_wall, _dir, _base_x, _base_y, _roof_z2, _roof_r2, _roof_h2, 180, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(roof_wall_diago, _dir, _base_x, _base_y, _roof_z2, _roof_r2, _roof_h2, 135, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(roof_wall_diago, _dir, _base_x, _base_y, _roof_z2, _roof_r2, _roof_h2, -135, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(roof_wall, _dir, _base_x, _base_y, _roof_z2, _roof_r2, _roof_h2, 90, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(roof_wall, _dir, _base_x, _base_y, _roof_z2, _roof_r2, _roof_h2, -90, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(roof_wall_diago, _dir, _base_x, _base_y, _roof_z2, _roof_r2, _roof_h2, 45, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(roof_wall_diago, _dir, _base_x, _base_y, _roof_z2, _roof_r2, _roof_h2, -45, _xscale, _yscale, _colour, _alpha, _cf);
scr_map3d_pipe_submit_side(roof_wall, _dir, _base_x, _base_y, _roof_z2, _roof_r2, _roof_h2, 0, _xscale, _yscale, _colour, _alpha, _cf);

var _roof_z3 = _roof_z2 + _roof_h2;
var _tri_r = _roof_r2 - 14;
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, 180, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, 157.5, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, 135, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, 112.5, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, 90, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, 67.5, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, 45, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, 22.5, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, 0, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, -22.5, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, -45, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, -67.5, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, -90, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, -112.5, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, -135, 18, _col_down, _alpha, 45, true);
scr_map3d_pipe_submit_colored_triangle(_dir, _base_x, _base_y, _roof_z3, _tri_r, _roof_h1, -157.5, 18, _col_down, _alpha, 45, true);

var _cap_scale = _roof_r3 / 32 * 1.5;
scr_map3d_pipe_submit_cap(roof_wall_top, _dir, _base_x, _base_y, _roof_top, + 10, _cap_scale, _cap_scale, _colour, _alpha, _cf);

gpu_set_zwriteenable(true);
matrix_set(matrix_world, matrix_build_identity());
