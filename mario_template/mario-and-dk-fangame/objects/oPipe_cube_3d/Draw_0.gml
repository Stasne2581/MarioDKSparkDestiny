var _base_x = x;
var _base_y = y;
var _base_z = cube_z;

if (variable_instance_exists(id, "editor_3d_x_offset")) _base_x += editor_3d_x_offset;
if (variable_instance_exists(id, "editor_3d_y_offset")) _base_y += editor_3d_y_offset;
if (variable_instance_exists(id, "editor_3d_z_offset")) _base_z += editor_3d_z_offset;

if (scr_map3d_switch_culled(_base_x, _base_y, 900)) exit;

z = _base_z;
image_alpha = cube_alpha;

var _shadow_sx = max(0.05, (cube_size / max(1, sprite_get_width(pipe_cube))) * abs(image_xscale));
var _shadow_sy = max(0.05, (cube_size / max(1, sprite_get_height(pipe_cube))) * abs(image_yscale));
scr_world_shadow_draw_flat_sprite(pipe_cube, 0, _base_x, _base_y, scr_world_shadow_ground_z(_base_z), image_angle, _shadow_sx, _shadow_sy, cube_alpha, 1.2);

scr_map3d_submit_cube(
    pipe_cube,
    _base_x,
    _base_y,
    _base_z,
    max(0, cube_size * abs(image_xscale)),
    max(0, cube_size * abs(image_yscale)),
    max(0, cube_size),
    image_blend,
    cube_alpha
);

matrix_set(matrix_world, matrix_build_identity());
