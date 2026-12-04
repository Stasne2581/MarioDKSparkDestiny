if (variable_global_exists("showhitbox") && global.showhitbox == true) {
    draw_set_color(c_red);
    draw_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, false);
    draw_set_color(c_white);
}

var _controlled = variable_instance_exists(id, "dk_is_controlled") && dk_is_controlled;
var _dead = variable_global_exists("player_dead") && global.player_dead;
var _hurt_freezing = variable_global_exists("player_hurt_freeze_timer") && global.player_hurt_freeze_timer > 0;

if (_dead) exit;

var _pipe_door_front = variable_instance_exists(id, "pipe_visual_mode") && pipe_visual_mode == "door";
var _card_minigame_front = scr_climb_card_minigame_find(id) != noone;
if (_pipe_door_front || _card_minigame_front) exit;

var _draw_alpha = image_alpha;
var _online_active = scr_online_gameplay_active();

if (!_online_active && !_controlled && !_dead) {
    _draw_alpha *= 0.78;
}

var _blink_hidden = false;
if (_controlled && invincible && !_dead && !_hurt_freezing) {
    _blink_hidden = (floor(current_time / 50) mod 2) == 0;
}

if (!_blink_hidden) {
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
        y + _squash * 5,
        image_xscale * (1 + _squash * 0.16),
        image_yscale * (1 - _squash * 0.20),
        image_angle,
        image_blend,
        _draw_alpha
    );
}

var _can_draw_aim = variable_instance_exists(id, "dk_launch_aiming") && dk_launch_aiming;
if (variable_global_exists("player_dead") && global.player_dead) {
    _can_draw_aim = false;
}

if (_can_draw_aim) {
    var _launch_left = variable_instance_exists(id, "dk_launch_locked_left") ? dk_launch_locked_left : going_left;
    var _aim_dir = _launch_left ? 180 - dk_launch_angle : dk_launch_angle;
    var _aim_x1 = x;
    var _aim_y1 = y - 10;
    var _aim_len = 54;
    var _aim_x2 = _aim_x1 + lengthdir_x(_aim_len, _aim_dir);
    var _aim_y2 = _aim_y1 + lengthdir_y(_aim_len, _aim_dir);

    var _aim_frame = (current_time div 100) mod 2;

    draw_sprite_ext(trow_indicator_line, _aim_frame, _aim_x1, _aim_y1, 1, 1, _aim_dir, c_white, 1);
    draw_sprite_ext(trow_indicator_X, _aim_frame, _aim_x2, _aim_y2, 1, 1, 0, c_white, 1);
}

if (variable_instance_exists(id, "dk_launch_waiting_mario") && dk_launch_waiting_mario) {
    if ((floor(current_time / 120) mod 2) == 0) {
        draw_set_font(mario_ds);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(c_black);
        draw_text_transformed(x + 2, y - 76 + 2, "!", 1.4, 1.4, 0);
        draw_set_color(c_yellow);
        draw_text_transformed(x, y - 76, "!", 1.4, 1.4, 0);
        draw_set_color(c_white);
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    }
}

scr_coop_draw_bubble(id);
