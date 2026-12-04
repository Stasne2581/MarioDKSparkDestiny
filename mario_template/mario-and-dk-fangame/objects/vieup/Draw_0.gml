if (variable_global_exists("is_paused") && global.is_paused) exit;

var _squash = variable_instance_exists(id, "mushroom_anim_squash") ? mushroom_anim_squash : 0;
var _stretch = variable_instance_exists(id, "mushroom_anim_stretch") ? mushroom_anim_stretch : 0;
var _lean = variable_instance_exists(id, "mushroom_anim_lean") ? mushroom_anim_lean : 0;
var _bob = variable_instance_exists(id, "mushroom_anim_bob") ? mushroom_anim_bob : 0;

var _spr_w = sprite_get_width(sprite_index);
var _spr_h = sprite_get_height(sprite_index);
var _xoff = sprite_get_xoffset(sprite_index);
var _yoff = sprite_get_yoffset(sprite_index);
var _base_left = x - _xoff;
var _base_top = y - _yoff;
var _base_center_x = _base_left + _spr_w * 0.5;
var _base_bottom = _base_top + _spr_h;

var _sx = 1 + _squash * 0.055 - _stretch * 0.025;
var _sy = 1 - _squash * 0.035 + _stretch * 0.055;
var _draw_w = _spr_w * _sx;
var _draw_h = _spr_h * _sy;
var _top_shift = _lean * 0.75 + facing * 0.15;
var _bottom_shift = -_top_shift * 0.08;

var _x1 = _base_center_x - _draw_w * 0.5 + _top_shift;
var _y1 = _base_bottom - _draw_h + _bob;
var _x2 = _base_center_x + _draw_w * 0.5 + _top_shift;
var _y2 = _y1;
var _x3 = _base_center_x + _draw_w * 0.5 + _bottom_shift;
var _y3 = _base_bottom;
var _x4 = _base_center_x - _draw_w * 0.5 + _bottom_shift;
var _y4 = _base_bottom;

draw_sprite_pos(sprite_index, image_index, _x1, _y1, _x2, _y2, _x3, _y3, _x4, _y4, image_alpha);
