if (!variable_instance_exists(id, "z_height")) z_height = 0;
if (!variable_instance_exists(id, "z_height_end")) z_height_end = z_height;
if (!variable_instance_exists(id, "platform_move_speed")) platform_move_speed = 2;
if (!variable_instance_exists(id, "platform_pause_seconds")) platform_pause_seconds = 3;
if (!variable_instance_exists(id, "platform_collision_z_offset")) platform_collision_z_offset = 150;
if (!variable_instance_exists(id, "platform_min_stand_height")) platform_min_stand_height = 0;
if (!variable_instance_exists(id, "platform_side_height_scale")) platform_side_height_scale = 1;
if (!variable_instance_exists(id, "platform_alpha")) platform_alpha = 1;

target = noone;

platform_z_editor_offset = 0;

if (variable_instance_exists(id, "editor_3d_z_offset")) platform_z_editor_offset = editor_3d_z_offset;

if (!variable_global_exists("map3d_textured_vertex_format")) {
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    global.map3d_textured_vertex_format = vertex_format_end();
}

platform_z_start = z_height;
platform_z_current = z_height;
platform_z_direction = 1;
platform_z_pause_timer = max(0, round(room_speed * platform_pause_seconds));
platform_z_offset = 197 + platform_z_editor_offset;
platform_carry_player = true;

height_ground_z = platform_z_current + platform_z_offset + platform_collision_z_offset;
z_height = platform_z_current;
z = height_ground_z;
image_alpha = platform_alpha;
