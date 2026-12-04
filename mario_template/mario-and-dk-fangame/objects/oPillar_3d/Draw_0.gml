var _dir = scr_map3d_pipe_direction(pillar_direction);
var _base_x = x;
var _base_y = y;
var _base_z = pillar_z;

if (variable_instance_exists(id, "editor_3d_x_offset")) _base_x += editor_3d_x_offset;
if (variable_instance_exists(id, "editor_3d_y_offset")) _base_y += editor_3d_y_offset;
if (variable_instance_exists(id, "editor_3d_z_offset")) _base_z += editor_3d_z_offset;

if (scr_map3d_switch_culled(_base_x, _base_y, 1000)) exit;

z = _base_z;
image_alpha = pillar_alpha;

var _radius = max(0, pillar_radius);
var _length = max(0, pillar_length);
var _xscale = image_xscale;
var _yscale = image_yscale;
var _alpha = pillar_alpha;
var _colour = image_blend;
var _shadow_size = 1 + min(0.7, _length / 230);
scr_world_shadow_draw_flat_sprite(pillar_top, 0, _base_x, _base_y, scr_world_shadow_ground_z(_base_z), image_angle, _xscale, _yscale, _alpha, _shadow_size);

scr_map3d_pipe_submit_side(pillar_side, _dir, _base_x, _base_y, _base_z, _radius, _length, 180, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(pillar_diago, _dir, _base_x, _base_y, _base_z, _radius, _length, 135, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(pillar_diago, _dir, _base_x, _base_y, _base_z, _radius, _length, -135, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(pillar_side, _dir, _base_x, _base_y, _base_z, _radius, _length, 90, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(pillar_side, _dir, _base_x, _base_y, _base_z, _radius, _length, -90, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(pillar_diago, _dir, _base_x, _base_y, _base_z, _radius, _length, 45, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(pillar_diago, _dir, _base_x, _base_y, _base_z, _radius, _length, -45, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(pillar_side, _dir, _base_x, _base_y, _base_z, _radius, _length, 0, _xscale, _yscale, _colour, _alpha);

scr_map3d_pipe_submit_cap(pillar_top, _dir, _base_x, _base_y, _base_z, _length, _xscale, _yscale, _colour, _alpha);

matrix_set(matrix_world, matrix_build_identity());
