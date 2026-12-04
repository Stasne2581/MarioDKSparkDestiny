if (!variable_instance_exists(id, "cube_z")) {
    cube_z = 0;

    if (variable_instance_exists(id, "z")) {
        cube_z = z;
    }
}
if (!variable_instance_exists(id, "cube_size")) cube_size = sprite_get_width(pipe_cube);
if (!variable_instance_exists(id, "cube_alpha")) cube_alpha = 1;

if (!variable_global_exists("map3d_textured_vertex_format")) {
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    global.map3d_textured_vertex_format = vertex_format_end();
}

z = cube_z;
image_alpha = cube_alpha;
