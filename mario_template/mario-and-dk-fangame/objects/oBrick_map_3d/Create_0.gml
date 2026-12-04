if (!variable_instance_exists(id, "cube_z")) cube_z = 0;
cube_z = real(cube_z);
show_debug_message("QBLOCK id=" + string(id) + " cube_z=" + string(cube_z));
if (!variable_instance_exists(id, "cube_size")) cube_size = 24;
if (!variable_instance_exists(id, "cube_alpha")) cube_alpha = 1;
if (!variable_instance_exists(id, "qblock_anim_speed")) qblock_anim_speed = 0.36;
if (!variable_instance_exists(id, "event_id")) event_id = 0;

if (!variable_global_exists("map3d_textured_vertex_format")) {
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    global.map3d_textured_vertex_format = vertex_format_end();
}

var _editor_x_off = 0;
var _editor_y_off = 0;
var _editor_z_off = 0;
if (variable_instance_exists(id, "editor_3d_x_offset")) _editor_x_off = editor_3d_x_offset;
if (variable_instance_exists(id, "editor_3d_y_offset")) _editor_y_off = editor_3d_y_offset;
if (variable_instance_exists(id, "editor_3d_z_offset")) _editor_z_off = editor_3d_z_offset;

cube_draw_x = x + _editor_x_off;
cube_draw_y = y + _editor_y_off;
cube_draw_z = cube_z + _editor_z_off;

var _vis_off_x = 0;
var _vis_off_y = 0;
var _vis_off_z = 0;
if (variable_instance_exists(id, "cube_visual_offset_x")) _vis_off_x = cube_visual_offset_x;
if (variable_instance_exists(id, "cube_visual_offset_y")) _vis_off_y = cube_visual_offset_y;
if (variable_instance_exists(id, "cube_visual_offset_z")) _vis_off_z = cube_visual_offset_z;

cube_vis_x = cube_draw_x + _vis_off_x;
cube_vis_y = cube_draw_y + _vis_off_y;
cube_vis_z = cube_draw_z + _vis_off_z;

image_speed = qblock_anim_speed;
image_alpha = cube_alpha;

qblock_used = false;
qblock_bump_timer = 0;
qblock_bump_duration = 10;
qblock_bump_amount = 5;
