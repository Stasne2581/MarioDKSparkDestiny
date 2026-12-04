var _hurt_freezing = variable_global_exists("player_hurt_freeze_timer") && global.player_hurt_freeze_timer > 0;
var _dead = variable_global_exists("player_dead") && global.player_dead;

if (_dead) exit;

var _pipe_door_front = variable_instance_exists(id, "pipe_viz_mode") && pipe_viz_mode == "door";
var _card_minigame_front = scr_climb_card_minigame_find(id) != noone;
if (_pipe_door_front || _card_minigame_front) exit;

if (global.showhitbox == true) {
    draw_set_color(c_red);
    draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, false);
    draw_set_color(c_white);
}

var _controlled = !variable_instance_exists(id, "mario_is_controlled") || mario_is_controlled || (variable_global_exists("noDK") && global.noDK);
var _draw_alpha = image_alpha;
var _online_active = scr_online_gameplay_active();

if (!_online_active && !_controlled && !_dead) {
    _draw_alpha *= 0.55;
}

var _blink_hidden = false;
if (_controlled && invincible && !_dead && !_hurt_freezing) {
    _blink_hidden = (floor(current_time / 50) mod 2) == 0;
}

if (!_blink_hidden) {
    var _draw_angle = image_angle;
    if (air_attack_type == "ground_pound") _draw_angle = ground_pound_draw_angle;
    else if (air_attack_type == "dive") _draw_angle = variable_instance_exists(id, "dive_draw_angle") ? dive_draw_angle : 0;
    else if (dive_ground_slide || rolling_after_barrel || (variable_instance_exists(id, "slide_boost_jump") && slide_boost_jump)) _draw_angle = roll_draw_angle;

    scr_speed_trail_draw_mario(_draw_alpha);

    var _squash = 0;
    if (variable_instance_exists(id, "coop_squash_timer") && coop_squash_timer > 0) {
        var _squash_duration = variable_instance_exists(id, "coop_squash_duration") ? max(1, coop_squash_duration) : 14;
        _squash = power(clamp(coop_squash_timer / _squash_duration, 0, 1), 0.55);
        coop_squash_timer--;
    }

    draw_sprite_ext(
        sprite_index,
        image_index,
        x,
        y + _squash * 4,
        image_xscale * (1 + _squash * 0.16),
        image_yscale * (1 - _squash * 0.20),
        _draw_angle,
        image_blend,
        _draw_alpha
    );
}

scr_coop_draw_bubble(id);
