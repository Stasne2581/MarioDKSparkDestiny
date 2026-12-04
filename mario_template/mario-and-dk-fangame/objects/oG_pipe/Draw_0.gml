z = pipe_z;
var base_z = pipe_z;
var _hole_sprite = scr_map3d_pipe_sprite("hole", pipe_skin);
var _top_sprite = scr_map3d_pipe_sprite("top", pipe_skin);
var _under_sprite = scr_map3d_pipe_sprite("under", pipe_skin);
var _side_gch_sprite = scr_map3d_pipe_sprite("side_gch", pipe_skin);
var _side_drt_sprite = scr_map3d_pipe_sprite("side_drt", pipe_skin);
var _diago1_sprite = scr_map3d_pipe_sprite("diago1", pipe_skin);
var _diago2_sprite = scr_map3d_pipe_sprite("diago2", pipe_skin);
var _diago3_sprite = scr_map3d_pipe_sprite("diago3", pipe_skin);
var _diago4_sprite = scr_map3d_pipe_sprite("diago4", pipe_skin);

// Back half first, then front half, then the top hole.
scr_map3d_draw_pipe_part(_under_sprite, pipe_under_x, pipe_under_y, base_z, 180, pipe_alpha);
scr_map3d_draw_pipe_part(_diago2_sprite, pipe_diago2_x, pipe_diago2_y, base_z, 135, pipe_alpha);
scr_map3d_draw_pipe_part(_diago3_sprite, pipe_diago3_x, pipe_diago3_y, base_z, -135, pipe_alpha);
scr_map3d_draw_pipe_part(_side_gch_sprite, pipe_left_x, pipe_left_y, base_z, 90, pipe_alpha);
scr_map3d_draw_pipe_part(_side_drt_sprite, pipe_right_x, pipe_right_y, base_z, -90, pipe_alpha);
scr_map3d_draw_pipe_part(_diago1_sprite, pipe_diago1_x, pipe_diago1_y, base_z, 45, pipe_alpha);
scr_map3d_draw_pipe_part(_diago4_sprite, pipe_diago4_x, pipe_diago4_y, base_z, -45, pipe_alpha);
scr_map3d_draw_pipe_part(_top_sprite, pipe_front_x, pipe_front_y, base_z, 0, pipe_alpha);

scr_map3d_draw_sprite_asset_at(
    _hole_sprite,
    0,
    x + pipe_hole_x,
    y + pipe_hole_y,
    base_z + pipe_hole_z,
    0,
    0,
    0,
    image_xscale,
    image_yscale,
    image_blend,
    pipe_alpha
);
