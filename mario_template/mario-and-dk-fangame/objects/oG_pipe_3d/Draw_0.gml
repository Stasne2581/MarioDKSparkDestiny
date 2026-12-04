var _dir = scr_map3d_pipe_direction(pipe_direction);
var _base_x = x;
var _base_y = y;
var _base_z = pipe_z;

if (variable_instance_exists(id, "editor_3d_x_offset")) _base_x += editor_3d_x_offset;
if (variable_instance_exists(id, "editor_3d_y_offset")) _base_y += editor_3d_y_offset;
if (variable_instance_exists(id, "editor_3d_z_offset")) _base_z += editor_3d_z_offset;

if (scr_map3d_switch_culled(_base_x, _base_y, 1000)) exit;

z = _base_z;
image_alpha = pipe_alpha;

var _radius = max(0, pipe_radius);
var _length = max(0, pipe_length);
var _xscale = image_xscale;
var _yscale = image_yscale;
var _alpha = pipe_alpha;
var _colour = image_blend;
var _hole_sprite = scr_map3d_pipe_sprite("hole", pipe_skin);
var _top_sprite = scr_map3d_pipe_sprite("top", pipe_skin);
var _under_sprite = scr_map3d_pipe_sprite("under", pipe_skin);
var _side_gch_sprite = scr_map3d_pipe_sprite("side_gch", pipe_skin);
var _side_drt_sprite = scr_map3d_pipe_sprite("side_drt", pipe_skin);
var _diago1_sprite = scr_map3d_pipe_sprite("diago1", pipe_skin);
var _diago2_sprite = scr_map3d_pipe_sprite("diago2", pipe_skin);
var _shadow_size = 1 + min(0.75, _length / 220);
scr_world_shadow_draw_flat_sprite(_hole_sprite, 0, _base_x, _base_y, scr_world_shadow_ground_z(_base_z), image_angle, _xscale, _yscale, _alpha, _shadow_size);

scr_map3d_pipe_submit_side(_under_sprite, _dir, _base_x, _base_y, _base_z, _radius, _length, 180, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(_diago2_sprite, _dir, _base_x, _base_y, _base_z, _radius, _length, 135, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(_diago2_sprite, _dir, _base_x, _base_y, _base_z, _radius, _length, -135, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(_side_gch_sprite, _dir, _base_x, _base_y, _base_z, _radius, _length, 90, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(_side_drt_sprite, _dir, _base_x, _base_y, _base_z, _radius, _length, -90, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(_diago1_sprite, _dir, _base_x, _base_y, _base_z, _radius, _length, 45, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(_diago1_sprite, _dir, _base_x, _base_y, _base_z, _radius, _length, -45, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(_top_sprite, _dir, _base_x, _base_y, _base_z, _radius, _length, 0, _xscale, _yscale, _colour, _alpha);

scr_map3d_pipe_submit_cap(_hole_sprite, _dir, _base_x, _base_y, _base_z, _length, _xscale, _yscale, _colour, _alpha);

matrix_set(matrix_world, matrix_build_identity());
