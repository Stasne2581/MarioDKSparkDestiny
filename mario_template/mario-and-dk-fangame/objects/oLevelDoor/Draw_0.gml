var _open = variable_instance_exists(id, "door_open_amount") ? clamp(door_open_amount, 0, 1) : 0;
var _side = image_xscale < 0 ? -1 : 1;

if (_open > 0.01) {
    draw_set_color(make_color_rgb(12, 8, 20));
    draw_set_alpha(image_alpha);
    draw_rectangle(bbox_left + 5, bbox_top + 4, bbox_right - 5, bbox_bottom, false);
    draw_set_alpha(1);
}

var _panel_scale_x = image_xscale * lerp(1, 0.64, _open);
var _panel_x = x + _side * lerp(0, 9, _open);

draw_sprite_ext(
    sprite_index,
    image_index,
    _panel_x,
    y,
    _panel_scale_x,
    image_yscale,
    image_angle,
    image_blend,
    image_alpha
);
