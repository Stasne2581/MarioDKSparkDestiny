if (scr_map3d_switch_culled(x, y, 900)) exit;

scr_world_shadow_draw_flat_sprite(sprite_index, image_index, x + 3, y - 90, scr_world_shadow_ground_z(z), image_angle, 0.6, 0.6, image_alpha, 0.7);

var _mat = matrix_build(x + 3, y - 90, z, -80, 0, 0, 0.7, 0.7, 0.7);

matrix_set(matrix_world, _mat);

draw_sprite_ext(
    sprite_index,
    image_index,
    0,
    0,
    1,
    1,
    image_angle,
    c_white,
    image_alpha
);

matrix_set(matrix_world, matrix_build_identity());
