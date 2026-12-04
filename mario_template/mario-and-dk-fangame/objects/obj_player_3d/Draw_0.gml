var _draw_z = variable_instance_exists(id, "z") ? z : global.height_player_z;

var _mat = matrix_build(
    x, y, _draw_z, // hauteur comme le ground
    -90,            // logique 3D normale (sprite debout)
    0,
    0,
    1, 1, 1
);

var _shadow_z = variable_instance_exists(id, "ground_z") ? ground_z : _draw_z;
scr_world_shadow_draw_flat_sprite(sprite_index, image_index, x, y, _shadow_z, 0, image_xscale, image_yscale, image_alpha, 0.82);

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
