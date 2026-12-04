if (!variable_instance_exists(id, "pillar_direction")) pillar_direction = "up";
if (!variable_instance_exists(id, "pillar_z")) {
    pillar_z = 0;

    if (variable_instance_exists(id, "z")) {
        pillar_z = z;
    }
}
if (!variable_instance_exists(id, "pillar_length")) pillar_length = 48;
if (!variable_instance_exists(id, "pillar_radius")) pillar_radius = sprite_get_width(toad_house_base_plate) * 0.5;
if (!variable_instance_exists(id, "pillar_alpha")) pillar_alpha = 1;
if (!variable_instance_exists(id, "color")) color = "red";

var _color_frame_map = [
    ["red", 0, make_color_rgb($de, $1d, $08)],
    ["blue", 1, make_color_rgb($24, $3e, $ec)],
    ["green", 2, make_color_rgb($11, $a0, $0f)],
    ["yellow", 3, make_color_rgb($fc, $ce, $53)],
    ["pink", 4, make_color_rgb($fc, $64, $e1)],
    ["purple", 5, make_color_rgb($a7, $46, $c9)],
    ["brown", 6, make_color_rgb($77, $48, $2b)],
    ["cyan", 7, make_color_rgb($72, $f2, $cd)],
    ["orange", 8, make_color_rgb($ec, $7b, $11)],
];
color_frame = 0;
color_rgb = c_red;
for (var _i = 0; _i < array_length(_color_frame_map); _i++) {
    if (_color_frame_map[_i][0] == color) {
        color_frame = _color_frame_map[_i][1];
        color_rgb = _color_frame_map[_i][2];
        break;
    }
}

if (!variable_global_exists("map3d_textured_vertex_format")) {
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    global.map3d_textured_vertex_format = vertex_format_end();
}

z = pillar_z;
image_alpha = pillar_alpha;
