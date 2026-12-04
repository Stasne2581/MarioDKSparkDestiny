var _w = sprite_exists(sprite_index) ? sprite_get_width(sprite_index) * abs(image_xscale) : abs(bbox_right - bbox_left);
var _h = sprite_exists(sprite_index) ? sprite_get_height(sprite_index) * abs(image_yscale) : abs(bbox_bottom - bbox_top);

// The grab line follows the longest axis of the placed zone, including room rotation.
hang_angle = (_h > _w) ? image_angle - 90 : image_angle;
hang_grab_radius = 20;
hang_transition_radius = 44;
