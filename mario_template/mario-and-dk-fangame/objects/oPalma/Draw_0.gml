var _draw_xscale = image_xscale * (variable_instance_exists(id, "palma_draw_xscale") ? palma_draw_xscale : 1);
var _draw_yscale = image_yscale * (variable_instance_exists(id, "palma_draw_yscale") ? palma_draw_yscale : 1);
var _draw_angle = variable_instance_exists(id, "palma_draw_angle") ? palma_draw_angle : image_angle;

draw_sprite_ext(sprite_index, image_index, x, y, _draw_xscale, _draw_yscale, _draw_angle, image_blend, image_alpha);

if (global.showhitbox == true) {
    var _old_color = draw_get_color();
    draw_set_color(c_red);
    draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, false);
    draw_set_color(_old_color);
}
