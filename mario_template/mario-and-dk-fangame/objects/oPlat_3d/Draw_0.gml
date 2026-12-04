if (variable_instance_exists(id, "platform_z_current")) z_height = platform_z_current;
var _z_offset = variable_instance_exists(id, "platform_z_offset") ? platform_z_offset : 197;
var _collision_z_offset = variable_instance_exists(id, "platform_collision_z_offset") ? platform_collision_z_offset : 150;
height_ground_z = z_height + _z_offset + _collision_z_offset;
z = height_ground_z;
image_alpha = platform_alpha;

var draw_x = x;
var draw_y = y;
var draw_z = z_height + _z_offset;

if (variable_instance_exists(id, "editor_3d_x_offset")) draw_x += editor_3d_x_offset;
if (variable_instance_exists(id, "editor_3d_y_offset")) draw_y += editor_3d_y_offset;

if (scr_map3d_switch_culled(draw_x, draw_y, 900)) exit;

matrix_set(matrix_world, matrix_build(draw_x, draw_y, draw_z, 0, 0, image_angle, image_xscale, image_yscale, 1));

var half_w = sprite_get_width(plat_top) * 0.5;
var half_d = sprite_get_height(plat_top) * 0.5;
var side_h = sprite_get_height(plat_side) * platform_side_height_scale;
var vf = global.map3d_textured_vertex_format;
var col = image_blend;
var alpha = image_alpha;
var _shadow_ground_z = variable_instance_exists(id, "shadow_ground_z") ? shadow_ground_z : 0;
scr_world_shadow_draw_flat_sprite(plat_top, 0, draw_x, draw_y, _shadow_ground_z, image_angle, image_xscale, image_yscale, alpha, 1.06);
matrix_set(matrix_world, matrix_build(draw_x, draw_y, draw_z, 0, 0, image_angle, image_xscale, image_yscale, 1));

var side_uv = sprite_get_uvs(plat_side, 0);
var su0 = side_uv[0];
var sv0 = side_uv[1];
var su1 = side_uv[2];
var sv1 = side_uv[3];
var side_vb = vertex_create_buffer();

// Each side's top edge sits on a plat_top edge, like plat_side's top-center origin touching it.
vertex_begin(side_vb, vf);

vertex_position_3d(side_vb,  half_w,  half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv0);
vertex_position_3d(side_vb, -half_w,  half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv0);
vertex_position_3d(side_vb, -half_w,  half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv1);
vertex_position_3d(side_vb,  half_w,  half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv0);
vertex_position_3d(side_vb, -half_w,  half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv1);
vertex_position_3d(side_vb,  half_w,  half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv1);

vertex_position_3d(side_vb, -half_w, -half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv0);
vertex_position_3d(side_vb,  half_w, -half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv0);
vertex_position_3d(side_vb,  half_w, -half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv1);
vertex_position_3d(side_vb, -half_w, -half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv0);
vertex_position_3d(side_vb,  half_w, -half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv1);
vertex_position_3d(side_vb, -half_w, -half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv1);

vertex_position_3d(side_vb, -half_w,  half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv0);
vertex_position_3d(side_vb, -half_w, -half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv0);
vertex_position_3d(side_vb, -half_w, -half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv1);
vertex_position_3d(side_vb, -half_w,  half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv0);
vertex_position_3d(side_vb, -half_w, -half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv1);
vertex_position_3d(side_vb, -half_w,  half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv1);

vertex_position_3d(side_vb,  half_w, -half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv0);
vertex_position_3d(side_vb,  half_w,  half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv0);
vertex_position_3d(side_vb,  half_w,  half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv1);
vertex_position_3d(side_vb,  half_w, -half_d, 0);       vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv0);
vertex_position_3d(side_vb,  half_w,  half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su1, sv1);
vertex_position_3d(side_vb,  half_w, -half_d, side_h);  vertex_colour(side_vb, col, alpha); vertex_texcoord(side_vb, su0, sv1);

vertex_end(side_vb);
vertex_submit(side_vb, pr_trianglelist, sprite_get_texture(plat_side, 0));
vertex_delete_buffer(side_vb);

var top_uv = sprite_get_uvs(plat_top, 0);
var tu0 = top_uv[0];
var tv0 = top_uv[1];
var tu1 = top_uv[2];
var tv1 = top_uv[3];
var top_vb = vertex_create_buffer();

vertex_begin(top_vb, vf);
vertex_position_3d(top_vb, -half_w, -half_d, 0); vertex_colour(top_vb, col, alpha); vertex_texcoord(top_vb, tu0, tv0);
vertex_position_3d(top_vb,  half_w, -half_d, 0); vertex_colour(top_vb, col, alpha); vertex_texcoord(top_vb, tu1, tv0);
vertex_position_3d(top_vb,  half_w,  half_d, 0); vertex_colour(top_vb, col, alpha); vertex_texcoord(top_vb, tu1, tv1);
vertex_position_3d(top_vb, -half_w, -half_d, 0); vertex_colour(top_vb, col, alpha); vertex_texcoord(top_vb, tu0, tv0);
vertex_position_3d(top_vb,  half_w,  half_d, 0); vertex_colour(top_vb, col, alpha); vertex_texcoord(top_vb, tu1, tv1);
vertex_position_3d(top_vb, -half_w,  half_d, 0); vertex_colour(top_vb, col, alpha); vertex_texcoord(top_vb, tu0, tv1);
vertex_end(top_vb);
vertex_submit(top_vb, pr_trianglelist, sprite_get_texture(plat_top, 0));
vertex_delete_buffer(top_vb);

matrix_set(matrix_world, matrix_build_identity());
