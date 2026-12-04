if (!variable_instance_exists(id, "color")) color = "red";

var _color_sprite_map = {
    "red":    [red_base,    red_side],
    "blue":   [blue_base,   blue_side],
    "green":  [green_base,  green_side],
    "yellow": [yellow_base, yellow_side],
    "pink":   [pink_base,   pink_side],
    "brown":  [brown_base,  brown_side],
    "purple": [purple_base, purple_side],
    "cyan":   [cyan_base,   cyan_side],
    "orange": [orange_base, orange_side],
};

var _sprites = _color_sprite_map[$ color];
if (is_undefined(_sprites)) _sprites = _color_sprite_map[$ "red"];
mushroom_cap_base = _sprites[0];
mushroom_cap_side = _sprites[1];

if (!variable_instance_exists(id, "mushroom_z")) {
    mushroom_z = 0;
    if (variable_instance_exists(id, "z")) { mushroom_z = z; }
}
if (!variable_instance_exists(id, "mushroom_alpha")) mushroom_alpha = 1;
if (!variable_instance_exists(id, "mushroom_pole_length")) mushroom_pole_length = sprite_get_height(mushroom_pole);
if (!variable_instance_exists(id, "mushroom_cap_radius")) mushroom_cap_radius = sprite_get_width(mushroom_cap_base) * 0.5;
if (!variable_instance_exists(id, "mushroom_cap_rim_height")) mushroom_cap_rim_height = sprite_get_height(mushroom_cap_side);
if (!variable_instance_exists(id, "mushroom_pole_width")) mushroom_pole_width = sprite_get_width(mushroom_pole);

if (!variable_global_exists("map3d_textured_vertex_format")) {
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    global.map3d_textured_vertex_format = vertex_format_end();
}

z = mushroom_z;
image_alpha = mushroom_alpha;
