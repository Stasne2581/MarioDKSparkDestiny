if (!variable_instance_exists(id, "pipe_direction")) pipe_direction = "up";
if (!variable_instance_exists(id, "pipe_z")) {
    pipe_z = 0;

    if (variable_instance_exists(id, "z")) {
        pipe_z = z;
    }
}
if (!variable_instance_exists(id, "pipe_length")) pipe_length = 48;
if (!variable_instance_exists(id, "pipe_radius")) pipe_radius = sprite_get_width(g_pipe_hole) * 0.5;
if (!variable_instance_exists(id, "pipe_alpha")) pipe_alpha = 1;
if (!variable_instance_exists(id, "pipe_skin")) pipe_skin = 0;

if (!variable_global_exists("map3d_textured_vertex_format")) {
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    global.map3d_textured_vertex_format = vertex_format_end();
}

z = pipe_z;
image_alpha = pipe_alpha;
