var _draw_z = variable_instance_exists(id, "z") ? z : (variable_global_exists("height_player_z") ? global.height_player_z : 499);

var _mat = matrix_build(
    x, y, _draw_z,
    -90,
    0,
    0,
    1, 1, 1
);

var _shadow_z = variable_instance_exists(id, "ground_z") ? (ground_z - floor_to_player_z) : _draw_z;
scr_world_shadow_draw_flat_sprite(shadow_char, image_index, x, y, _shadow_z, 0, image_xscale, image_yscale, image_alpha, 0.38);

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
