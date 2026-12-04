if (scr_map3d_switch_culled(x, y, 900)) exit;

scr_world_shadow_draw_flat_sprite(sprite_index, image_index, x, y, scr_world_shadow_ground_z(z), 0, 1, 1, alpha, 0.6);

var _mat = matrix_build(x, y, z, -90, rot, 0, 1, 1, 1);
matrix_set(matrix_world, _mat);

draw_sprite_ext(
    sprite_index,
    image_index,
    0,
    0,
    1,
    1,
    0,
    c_white,
    alpha
);

matrix_set(matrix_world, matrix_build_identity());
