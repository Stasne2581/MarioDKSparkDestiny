draw_sprite_ext(sprite_index, image_index, x, y, 1, 1, roll_angle, image_blend, image_alpha);

var _rad = degtorad(-roll_angle);
var _cos = cos(_rad);
var _sin = sin(_rad);

var _lsx = x + socket_left_x * _cos - socket_left_y * _sin;
var _lsy = y + socket_left_x * _sin + socket_left_y * _cos;
var _lex = _lsx + lengthdir_x(socket_orbit_radius, eye_left_angle);
var _ley = _lsy + lengthdir_y(socket_orbit_radius, eye_left_angle);
draw_sprite_ext(grrrol_eye, 0, _lex, _ley, 1, 1, 0, image_blend, image_alpha);

var _rsx = x + socket_right_x * _cos - socket_right_y * _sin;
var _rsy = y + socket_right_x * _sin + socket_right_y * _cos;
var _rex = _rsx + lengthdir_x(socket_orbit_radius, eye_right_angle);
var _rey = _rsy + lengthdir_y(socket_orbit_radius, eye_right_angle);
draw_sprite_ext(grrrol_eye, 0, _rex, _rey, 1, 1, 0, image_blend, image_alpha);
