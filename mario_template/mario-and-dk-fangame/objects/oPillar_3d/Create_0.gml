if (!variable_instance_exists(id, "pillar_direction")) pillar_direction = "up";
if (!variable_instance_exists(id, "pillar_z")) {
    pillar_z = 0;

    if (variable_instance_exists(id, "z")) {
        pillar_z = z;
    }
}
if (!variable_instance_exists(id, "pillar_length")) pillar_length = 48;
if (!variable_instance_exists(id, "pillar_radius")) pillar_radius = sprite_get_width(pillar_top) * 0.5;
if (!variable_instance_exists(id, "pillar_alpha")) pillar_alpha = 1;

if (!variable_global_exists("map3d_textured_vertex_format")) {
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    global.map3d_textured_vertex_format = vertex_format_end();
}

z = pillar_z;
image_alpha = pillar_alpha;
