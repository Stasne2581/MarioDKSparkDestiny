var _base_x = x;
var _base_y = y;
var _ground_z = mushroom_z;

if (variable_instance_exists(id, "editor_3d_x_offset")) _base_x += editor_3d_x_offset;
if (variable_instance_exists(id, "editor_3d_y_offset")) _base_y += editor_3d_y_offset;
if (variable_instance_exists(id, "editor_3d_z_offset")) _ground_z += editor_3d_z_offset;

if (scr_map3d_switch_culled(_base_x, _base_y, 1000)) exit;

z = _ground_z;
image_alpha = mushroom_alpha;

var _xscale = image_xscale;
var _yscale = image_yscale;
var _alpha = mushroom_alpha;
var _colour = image_blend;

var _pole_w = max(1, mushroom_pole_width * abs(_xscale));
var _pole_h = max(1, mushroom_pole_length * abs(_yscale));
var _cap_r = max(1, mushroom_cap_radius * abs(_xscale));
var _rim_h = max(1, mushroom_cap_rim_height * abs(_yscale));
var _pole_r = _pole_w * 0.5;

// In this engine: pipe sides go from _base_z (top) downward to _base_z + _length (bottom)
// So place cap at the TOP, pole extends DOWN to ground level
var _total_h = _pole_h + _rim_h;
var _top_z = _ground_z - _total_h;

var _shadow_size = 1 + min(0.75, (_pole_h + _rim_h) / 220);
scr_world_shadow_draw_flat_sprite(mushroom_pole, 0, _base_x, _base_y, scr_world_shadow_ground_z(_ground_z), image_angle, _xscale, _yscale, _alpha, _shadow_size);

// --- Cap top: flat disc at the very top ---
scr_map3d_pipe_submit_cap(mushroom_cap_base, "up", _base_x, _base_y, _top_z, 0, _xscale, _yscale, _colour, _alpha);

// --- Cap rim: 8-sided cylinder just below the cap ---
var _rim_z = _top_z + _rim_h;

scr_map3d_pipe_submit_side(mushroom_cap_side, "up", _base_x, _base_y, _top_z, _cap_r, _rim_h, 180, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(mushroom_cap_side, "up", _base_x, _base_y, _top_z, _cap_r, _rim_h, 135, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(mushroom_cap_side, "up", _base_x, _base_y, _top_z, _cap_r, _rim_h, -135, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(mushroom_cap_side, "up", _base_x, _base_y, _top_z, _cap_r, _rim_h, 90, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(mushroom_cap_side, "up", _base_x, _base_y, _top_z, _cap_r, _rim_h, -90, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(mushroom_cap_side, "up", _base_x, _base_y, _top_z, _cap_r, _rim_h, 45, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(mushroom_cap_side, "up", _base_x, _base_y, _top_z, _cap_r, _rim_h, -45, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(mushroom_cap_side, "up", _base_x, _base_y, _top_z, _cap_r, _rim_h, 0, _xscale, _yscale, _colour, _alpha);

// --- Pole: square prism from below the rim down to ground ---
scr_map3d_pipe_submit_side(mushroom_pole, "up", _base_x, _base_y, _rim_z, _pole_r, _pole_h, 0, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(mushroom_pole, "up", _base_x, _base_y, _rim_z, _pole_r, _pole_h, 90, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(mushroom_pole, "up", _base_x, _base_y, _rim_z, _pole_r, _pole_h, 180, _xscale, _yscale, _colour, _alpha);
scr_map3d_pipe_submit_side(mushroom_pole, "up", _base_x, _base_y, _rim_z, _pole_r, _pole_h, -90, _xscale, _yscale, _colour, _alpha);

matrix_set(matrix_world, matrix_build_identity());
