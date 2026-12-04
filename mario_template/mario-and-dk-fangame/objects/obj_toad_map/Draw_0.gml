var _draw_z = z

var _mat = matrix_build(
    x, y, _draw_z,
    -90,
    0,
    0,
    1, 1, 1
);

var _shadow_z = variable_instance_exists(id, "ground_z") ? (ground_z - floor_to_player_z + 95) : _draw_z;
scr_world_shadow_draw_flat_sprite(shadow_char, image_index, x, y - 90, _shadow_z, 0, image_xscale, image_yscale, image_alpha, 0.32);

matrix_set(matrix_world, _mat);

draw_sprite_ext(
    sprite_index,
    image_index,
    0, 0,
    image_xscale,
    image_yscale,
    0,
    image_blend,
    image_alpha
);

matrix_set(matrix_world, matrix_build_identity());
