var _draw_x = cube_vis_x;
var _draw_y = cube_vis_y;
var _draw_z = cube_vis_z;

if (qblock_bump_timer > 0) {
    var _bump_p = qblock_bump_timer / max(1, qblock_bump_duration);
    _draw_z -= sin(_bump_p * pi) * qblock_bump_amount;
}

if (scr_map3d_switch_culled(_draw_x, _draw_y, 900)) exit;

z = _draw_z;
image_alpha = cube_alpha;

var _side_sprite = qblock_used ? Q_block_dead_map : spr_brick;
var _cap_sprite = qblock_used ? Q_block_dead_map_top : spr_brick_top;
var _side_frame = qblock_used ? 0 : floor(image_index);

scr_world_shadow_draw_flat_sprite(
    _side_sprite,
    0,
    _draw_x,
    _draw_y,
    scr_world_shadow_ground_z(_draw_z),
    image_angle,
    max(0.05, cube_size / max(1, sprite_get_width(_side_sprite))),
    max(0.05, cube_size / max(1, sprite_get_height(_side_sprite))),
    cube_alpha,
    1.15
);

scr_map3d_submit_cube_faces(
    _side_sprite,
    _cap_sprite,
    _draw_x,
    _draw_y,
    _draw_z,
    max(0, cube_size * abs(image_xscale)),
    max(0, cube_size * abs(image_yscale)),
    max(0, cube_size),
    image_blend,
    cube_alpha,
    _side_frame,
    0
);

matrix_set(matrix_world, matrix_build_identity());
