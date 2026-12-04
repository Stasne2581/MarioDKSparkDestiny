var _len = max(1, ray_length);
var _top = max(1, ray_top_width);
var _bottom = max(1, ray_bottom_width);
var _alpha = clamp(ray_alpha, 0, 1);
var _col = make_color_rgb(clamp(ray_red, 0, 255), clamp(ray_green, 0, 255), clamp(ray_blue, 0, 255));

var _top_left = x - _top * 0.5;
var _top_right = x + _top * 0.5;
var _bottom_center = x + ray_skew;
var _bottom_left = _bottom_center - _bottom * 0.5;
var _bottom_right = _bottom_center + _bottom * 0.5;
var _bottom_y = y + _len;

gpu_set_blendmode(bm_add);

draw_primitive_begin(pr_trianglestrip);
draw_vertex_colour(_top_left, y, _col, 0);
draw_vertex_colour(x, y, _col, _alpha);
draw_vertex_colour(_bottom_left, _bottom_y, _col, 0);
draw_vertex_colour(_bottom_center, _bottom_y, _col, _alpha * 0.18);
draw_primitive_end();

draw_primitive_begin(pr_trianglestrip);
draw_vertex_colour(x, y, _col, _alpha);
draw_vertex_colour(_top_right, y, _col, 0);
draw_vertex_colour(_bottom_center, _bottom_y, _col, _alpha * 0.18);
draw_vertex_colour(_bottom_right, _bottom_y, _col, 0);
draw_primitive_end();

gpu_set_blendmode(bm_normal);
