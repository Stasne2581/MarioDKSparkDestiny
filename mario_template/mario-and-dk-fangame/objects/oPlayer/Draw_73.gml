var _dead = variable_global_exists("player_dead") && global.player_dead;

var _mario_front = !_dead
    && ((variable_instance_exists(id, "pipe_viz_mode") && pipe_viz_mode == "door")
    || scr_climb_card_minigame_find(id) != noone);

var _dk = instance_find(oDonkey_kong, 0);
var _dk_front = !_dead
    && _dk != noone
    && (((variable_instance_exists(_dk, "pipe_viz_mode") && _dk.pipe_viz_mode == "door")
    || scr_climb_card_minigame_find(_dk) != noone));

if (!_dead && !_mario_front && !_dk_front) exit;

var _cam = view_camera[0];
var _view_x = camera_get_view_x(_cam);
var _view_y = camera_get_view_y(_cam);
var _view_w = camera_get_view_width(_cam);
var _view_h = camera_get_view_height(_cam);
var _backdrop_alpha = variable_global_exists("player_damage_backdrop_alpha") ? global.player_damage_backdrop_alpha : 0.35;
var _online_active = scr_online_gameplay_active();

if (_dead) {
    draw_set_color(c_black);
    draw_set_alpha(_backdrop_alpha);
    draw_rectangle(_view_x, _view_y, _view_x + _view_w, _view_y + _view_h, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

if (_dk != noone && (_dead || _dk_front)) {
    var _dk_alpha = _dk.image_alpha;
    if (!_online_active && !_dead && (!variable_instance_exists(_dk, "dk_is_controlled") || !_dk.dk_is_controlled)) {
        _dk_alpha *= 0.78;
    }

    draw_sprite_ext(
        _dk.sprite_index,
        _dk.image_index,
        _dk.x,
        _dk.y,
        _dk.image_xscale,
        _dk.image_yscale,
        _dk.image_angle,
        _dk.image_blend,
        _dk_alpha
    );
}

if (!_dead && !_mario_front) exit;

var _mario_alpha = image_alpha;
var _mario_controlled = !variable_instance_exists(id, "mario_is_controlled") || mario_is_controlled || (variable_global_exists("noDK") && global.noDK);
if (!_online_active && !_dead && !_mario_controlled) {
    _mario_alpha *= 0.55;
}

var _mario_angle = image_angle;
if (air_attack_type == "ground_pound") _mario_angle = ground_pound_draw_angle;
else if (air_attack_type == "dive") _mario_angle = variable_instance_exists(id, "dive_draw_angle") ? dive_draw_angle : 0;
else if (dive_ground_slide || rolling_after_barrel || (variable_instance_exists(id, "slide_boost_jump") && slide_boost_jump)) _mario_angle = roll_draw_angle;

draw_sprite_ext(
    sprite_index,
    image_index,
    x,
    y,
    image_xscale,
    image_yscale,
    _mario_angle,
    image_blend,
    _mario_alpha
);
