if (scr_online_apply_remote_koopa_control(id)) {
    exit;
}

// ─────────────────────────────
// PAUSE / FREEZE
// ─────────────────────────────
if (global.is_paused) {
    image_speed = 0;
    exit;
}

if (global.is_freeze) {
    image_speed = 0;
    xspd = 0;
    yspd = 0;
    exit;
}

if (is_dead) {
    scr_online_koopa_mark_local_control(id, shell_combo_owner);
    scr_online_send_koopa_state(id);

    if (held_by != noone && instance_exists(held_by) && held_by.held_shell == id) {
        held_by.held_shell = noone;
    }

    held_by = noone;
    is_shell_moving = false;
    shell_ignore_player = noone;
    shell_ignore_timer = 0;
    shell_combo_owner = noone;
    koopa_shell_combo = 0;

    yspd += 0.3;
    if (yspd > termVel) yspd = termVel;
    y += yspd;

    var target_angle = 20;
    image_angle = lerp(image_angle, target_angle, 0.15);

    if (abs(image_angle - target_angle) < 0.5) {
        image_angle = target_angle;
    }

    exit;
}

image_speed = 1.5;
koopa_type = clamp(round(koopa_type), 0, 1);
koopa_color = clamp(round(koopa_color), 0, 1);
var _koopa_is_para = koopa_type == 1;
var _koopa_is_red = koopa_color == 1;
var _koopa_blend = _koopa_is_red ? make_color_rgb(255, 115, 115) : c_white;
image_blend = _koopa_blend;

// ─────────────────────────────
// SWITCH CONTROL
// ─────────────────────────────
var switchKey = keyboard_check_pressed(ord("C"));
if (!global.noDK && switchKey) {
    controlled_oPlayer = !controlled_oPlayer;
}

if (shell_ignore_timer > 0) {
    shell_ignore_timer--;
    if (shell_ignore_timer <= 0) {
        shell_ignore_player = noone;
    }
}

if (revive_turn_lock > 0) {
    revive_turn_lock--;
}

var p = noone;
var _mario = instance_find(oPlayer, 0);
if (_mario != noone && (!variable_instance_exists(_mario, "mario_is_controlled") || _mario.mario_is_controlled)) {
    p = instance_place(x, y - max(yspd, 0), oPlayer);
    if (p == noone) {
        p = instance_place(x, y, oPlayer);
    }
}

if (p == noone) {
    var _dk = instance_find(oDonkey_kong, 0);
    if (_dk != noone && variable_instance_exists(_dk, "dk_is_controlled") && _dk.dk_is_controlled) {
        p = instance_place(x, y - max(yspd, 0), oDonkey_kong);
        if (p == noone) {
            p = instance_place(x, y, oDonkey_kong);
        }
    }
}

var player_touching = (p != noone);
var player_is_mario = false;
var player_has_shell_slot = false;

if (player_touching) {
    player_is_mario = p.object_index == oPlayer;

    if (player_is_mario) {
        player_has_shell_slot = p.held_shell == noone || p.held_shell == id;
    }
}
var _stomp_margin = _koopa_is_para ? 22 : 6;
var _player_prev_bottom = player_touching ? p.bbox_bottom - max(0, p.yspd) : 0;
var player_stomping = player_touching
    && p.yspd > 0
    && p.y < y
    && (_player_prev_bottom <= bbox_top + _stomp_margin || p.bbox_bottom <= bbox_top + _stomp_margin);
var player_ground_pounding = player_touching
    && variable_instance_exists(p, "air_attack_type")
    && p.air_attack_type == "ground_pound"
    && p.yspd > 0
    && p.y < y
    && p.bbox_bottom <= bbox_top + 16;
var sprint_held = variable_global_exists("key_sprint_held") && global.key_sprint_held;
var player_holding_sprint = player_is_mario && sprint_held;
var player_can_pick_shell = player_is_mario
    && is_shell
    && !is_shell_moving
    && held_by == noone
    && !player_stomping
    && player_holding_sprint
    && player_has_shell_slot;

// ─────────────────────────────
// SHELL PORTÉE
// ─────────────────────────────
if (held_by != noone) {
    var holder = held_by;
    var launch_dir = facing;
    var release_shell = !instance_exists(holder);

    if (!release_shell) {
        if (holder.moveDir != 0) {
            launch_dir = holder.moveDir;
        } else {
            launch_dir = holder.going_left ? -1 : 1;
        }

        release_shell = holder.held_shell != id
            || !sprint_held
            || !holder.mario_is_controlled
            || !holder.can_move;
    }

    if (release_shell) {
        if (instance_exists(holder)) {
            x = holder.x + launch_dir * 14;
            y = holder.y - 4;

            if (holder.held_shell == id) {
                holder.held_shell = noone;
            }
        }

        held_by = noone;
        is_shell = true;
        is_shell_moving = true;
        shell_timer = shell_revive_time;
        facing = launch_dir;
        xspd = facing * shell_speed;
        yspd = -1;
        on_ground = false;
        shell_ignore_player = holder;
        shell_ignore_timer = 10;
        shell_combo_owner = holder;
        koopa_shell_combo = 0;
        sprite_index = koopa_green_in_shell;
        mask_index = koopa_green_in_shell;
        image_speed = 0;
        image_xscale = 1;
        scr_online_koopa_mark_local_control(id, holder);
        scr_online_send_koopa_state(id);
            audio_play_sound(koopa_trow, 1, false, 6);
    } else {
        is_shell = true;
        is_shell_moving = false;
        shell_timer = shell_revive_time;
        sprite_index = koopa_green_in_shell;
        mask_index = koopa_green_in_shell;
        image_speed = 0;
        image_xscale = 1;
        xspd = 0;
        yspd = 0;
        facing = holder.going_left ? -1 : 1;
        x = holder.x + facing * hold_offset_x;
        y = holder.y + hold_offset_y;
        on_ground = false;
        scr_online_koopa_mark_local_control(id, holder);
        scr_online_send_koopa_state(id);
        exit;
    }
}

// ─────────────────────────────
// INTERACTION JOUEUR
// ─────────────────────────────
if (player_ground_pounding) {
    if (held_by != noone && instance_exists(held_by) && held_by.held_shell == id) {
        held_by.held_shell = noone;
    }

    held_by = noone;
    is_shell = false;
    is_shell_moving = false;
    shell_timer = shell_revive_time;
    shell_ignore_player = p;
    shell_ignore_timer = 6;
    sprite_index = koopa_green_in_shell;
    mask_index = koopa_green_in_shell;
    image_speed = 0;
    image_xscale = 1;
    image_angle = 0;
    is_dead = true;
    yspd = -5;
    p.stomp_bounce_pending = true;

    if (!hit_sfx_played) {
        scr_enemy_combo_register(p);
        hit_sfx_played = true;
    }

    scr_online_koopa_mark_local_control(id, p);
    scr_online_send_koopa_state(id);
    exit;
}

if (player_can_pick_shell) {
    held_by = p;
    p.held_shell = id;
    is_shell = true;
    is_shell_moving = false;
    shell_timer = shell_revive_time;
    xspd = 0;
    yspd = 0;
    facing = p.going_left ? -1 : 1;
    shell_ignore_player = p;
    shell_ignore_timer = 6;
    sprite_index = koopa_green_in_shell;
    mask_index = koopa_green_in_shell;
    image_speed = 0;
    image_xscale = 1;
    x = p.x + facing * hold_offset_x;
    y = p.y + hold_offset_y;
    scr_online_koopa_mark_local_control(id, p);
    scr_online_send_koopa_state(id);
            audio_play_sound(mario_grab, 1, false, 6);
    exit;
}

if (player_stomping) {
    p.stomp_bounce_pending = true;

    if (!is_shell) {
        if (koopa_type == 1) {
            koopa_type = 0;
            xspd = facing * walk_speed;
            yspd = -2.5;
            held_by = noone;
            sprite_index = koopa_green_walk_l;
            mask_index = spr_mask_goomba;
            image_speed = 1.5;
            image_xscale = facing * -1;
            shell_ignore_player = p;
            shell_ignore_timer = 6;
        } else {
            is_shell = true;
            is_shell_moving = false;
            shell_timer = shell_revive_time;
            xspd = 0;
            yspd = 0;
            held_by = noone;
            sprite_index = koopa_green_in_shell;
            mask_index = koopa_green_in_shell;
            image_speed = 0;
            image_xscale = 1;
            shell_ignore_player = p;
            shell_ignore_timer = 6;
            shell_combo_owner = noone;
            koopa_shell_combo = 0;
        }
        audio_play_sound(enemy_hit_sfx, 1, false);
    } else if (is_shell_moving) {
        is_shell_moving = false;
        shell_timer = shell_revive_time;
        xspd = 0;
        yspd = 0;
        shell_ignore_player = p;
        shell_ignore_timer = 6;
        shell_combo_owner = noone;
        koopa_shell_combo = 0;
        audio_play_sound(enemy_hit_sfx, 1, false);
    } else {
        facing = (p.x < x) ? 1 : -1;
        is_shell_moving = true;
        shell_timer = shell_revive_time;
        xspd = facing * shell_speed;
        shell_ignore_player = p;
        shell_ignore_timer = 10;
        shell_combo_owner = p;
        koopa_shell_combo = 0;
                audio_play_sound(koopa_kick, 1, false, 6);
    }
}
else if (player_touching) {
    if (is_shell) {
        if (is_shell_moving) {
            if (!(shell_ignore_player == p && shell_ignore_timer > 0) && !p.invincible) {
                p.hp -= 1;
                p.invincible = true;
                p.inv_timer = p.inv_duration;
            }
        } else {
            facing = (p.x < x) ? 1 : -1;
            is_shell_moving = true;
            shell_timer = shell_revive_time;
            xspd = facing * shell_speed;
            shell_ignore_player = p;
            shell_ignore_timer = 10;
            shell_combo_owner = p;
            koopa_shell_combo = 0;
            audio_play_sound(koopa_kick, 1, false, 6);
        }
    } else if (!(shell_ignore_player == p && shell_ignore_timer > 0) && !p.invincible) {
        p.hp -= 1;
        p.invincible = true;
        p.inv_timer = p.inv_duration;
    }
}

if (player_stomping || player_touching) {
    scr_online_koopa_mark_local_control(id, p);
    scr_online_send_koopa_state(id);
}

if (!is_shell && koopa_type == 1 && koopa_color == 1) {
    var _old_x = x;
    var _old_y = y;
    var _axis = string_lower(string(parakoopa_fly_axis));
    parakoopa_phase += max(0.01, parakoopa_speed);

    sprite_index = spr_paratroopa;
    mask_index = spr_mask_goomba;
    image_speed = 0.22;
    image_angle = 0;

    var _offset = sin(parakoopa_phase) * max(0, parakoopa_range);
    if (_axis == "horizontal" || _axis == "x") {
        x = parakoopa_start_x + _offset;
        y = parakoopa_start_y;

        var _fly_dir = sign(cos(parakoopa_phase));
        if (_fly_dir != 0) facing = _fly_dir;
    } else {
        x = parakoopa_start_x;
        y = parakoopa_start_y + _offset;
    }

    xspd = x - _old_x;
    yspd = y - _old_y;
    on_ground = false;
    image_xscale = -facing;
    exit;
}

// ─────────────────────────────
// ÉTAT / SPRITE
// ─────────────────────────────
if (is_shell) {
    sprite_index = koopa_green_in_shell;
    mask_index = koopa_green_in_shell;
    image_speed = 0;
    image_xscale = 1;
    image_angle = 0;
    xspd = is_shell_moving ? facing * shell_speed : 0;
    image_blend = _koopa_blend;
} else {
    sprite_index = (koopa_type == 1) ? spr_paratroopa : koopa_green_walk_l;
    mask_index = spr_mask_goomba;
    image_speed = (koopa_type == 1) ? 0.22 : 1.5;
    image_angle = 0;
    image_xscale = (koopa_type == 1) ? -facing : facing * -1;
    xspd = facing * walk_speed;
    image_blend = _koopa_blend;
}

if (!is_shell && koopa_type == 1 && koopa_color == 0) {
    if (parakoopa_jump_timer > 0) parakoopa_jump_timer--;

    if (on_ground && parakoopa_jump_timer <= 0) {
        yspd = -max(1, parakoopa_jump_power);
        on_ground = false;
        parakoopa_jump_timer = max(1, round(parakoopa_jump_interval_seconds * room_speed));
    }
}

// ─────────────────────────────
// PHYSIQUE
// ─────────────────────────────
var current_grav = grav;
if (is_shell && is_shell_moving) {
    current_grav = shell_move_grav;
}

yspd += current_grav;
if (yspd > termVel) yspd = termVel;

// ─────────────────────────────
// COLLISIONS HORIZONTALES
// ─────────────────────────────
var h_step_size = 0.5;
var h_step = sign(xspd) * h_step_size;
var h_remaining = abs(xspd);
var blocked_horizontally = false;

while (h_remaining > 0) {
    var hit_brick_block = instance_place(x + h_step, y, Brick_block);
    var hit_q_block = instance_place(x + h_step, y, oQblock);
    var blocked = place_meeting(x + h_step, y, oWall)
        || hit_brick_block != noone
        || hit_q_block != noone;

    if (blocked) {
        if ((on_ground || yspd >= 0) && scr_slope_try_step_up(h_step, 6, false, true, true)) {
            h_remaining -= h_step_size;
            continue;
        }

        blocked_horizontally = true;

        if (is_shell && is_shell_moving) {
            var shell_hit_block = (hit_brick_block != noone) ? hit_brick_block : hit_q_block;
            if (shell_hit_block != noone) {
                scr_block_trigger(shell_hit_block, id, false, false);
            }

            audio_play_sound_at(koopa_bounce, x, y, 0, bounce_sound_ref, bounce_sound_max, bounce_sound_factor, false, 1, bounce_sound_gain);
            facing *= -1;
            xspd = facing * shell_speed;
        } else if (revive_turn_lock > 0) {
            xspd = 0;
        } else {
            facing *= -1;
            xspd = is_shell ? 0 : facing * walk_speed;
        }

        break;
    }

    x += h_step;
    h_remaining -= h_step_size;
}

// ─────────────────────────────
// COLLISIONS VERTICALES
// ─────────────────────────────
on_ground = false;

var hit_vertical_brick = instance_place(x, y + yspd, Brick_block);
var hit_vertical_q = instance_place(x, y + yspd, oQblock);
var hit_vertical_block = (hit_vertical_brick != noone) ? hit_vertical_brick : hit_vertical_q;
var shell_bumped_block = is_shell && is_shell_moving && yspd < 0 && hit_vertical_block != noone;

var hit_vertical = place_meeting(x, y + yspd, oWall)
    || hit_vertical_block != noone
    || (yspd >= 0 && place_meeting(x, y + yspd, oSemiSolid));

if (hit_vertical) {
    if (shell_bumped_block) {
        scr_block_trigger(hit_vertical_block, id, false, false);
    }

    if (yspd != 0) {
        var _subPixel = 0.5;
        var _pixelCheck = _subPixel * sign(yspd);

        while (
            !place_meeting(x, y + _pixelCheck, oWall) &&
            !place_meeting(x, y + _pixelCheck, Brick_block) &&
            !place_meeting(x, y + _pixelCheck, oQblock) &&
            !(yspd >= 0 && place_meeting(x, y + _pixelCheck, oSemiSolid))
        ) {
            y += _pixelCheck;
        }
    }

    if (yspd >= 0) on_ground = true;
    if (shell_bumped_block) {
        yspd = max(1.2, abs(yspd) * 0.35);
    } else {
        yspd = 0;
    }
} else {
    y += yspd;
}

// ─────────────────────────────
// COLLISIONS PENTE
// ─────────────────────────────
var slope_contact = undefined;
if (on_ground || yspd >= 0) {
    slope_contact = scr_slope_get_enemy_contact(max(4, abs(yspd) + 4), max(4, abs(xspd) + 4));
    scr_slope_apply_contact(slope_contact);
}

if (!on_ground) {
    if (is_undefined(slope_contact)) {
        slope_contact = scr_slope_get_enemy_contact(4, max(4, abs(xspd) + 4));
    }

    on_ground = place_meeting(x, y + 1, oWall)
        || place_meeting(x, y + 1, Brick_block)
        || place_meeting(x, y + 1, oQblock)
        || place_meeting(x, y + 1, oSemiSolid)
        || !is_undefined(slope_contact);
}

// ─────────────────────────────
// TIMER SHELL
// ─────────────────────────────
if (is_shell) {
    if (is_shell_moving || !on_ground) {
        shell_timer = shell_revive_time;
    } else {
        shell_timer--;

        if (shell_timer <= 0) {
            is_shell = false;
            is_shell_moving = false;
            held_by = noone;
            shell_timer = shell_revive_time;
            sprite_index = koopa_green_walk_l;
            mask_index = spr_mask_goomba;
            image_angle = 0;
            image_speed = 1.5;
            revive_turn_lock = 8;

            var wall_left = place_meeting(x - 1, y, oWall) || place_meeting(x - 1, y, Brick_block) || place_meeting(x - 1, y, oQblock);
            var wall_right = place_meeting(x + 1, y, oWall) || place_meeting(x + 1, y, Brick_block) || place_meeting(x + 1, y, oQblock);

            if (wall_left && !wall_right) {
                facing = 1;
            } else if (wall_right && !wall_left) {
                facing = -1;
            }

            var revive_clear = !place_meeting(x, y, oWall) && !place_meeting(x, y, Brick_block) && !place_meeting(x, y, oQblock);

            if (!revive_clear) {
                for (var push = 1; push <= revive_unstuck_pixels && !revive_clear; push++) {
                    var push_dir = -facing;
                    var test_x = x + push_dir * push;

                    if (!place_meeting(test_x, y, oWall) && !place_meeting(test_x, y, Brick_block) && !place_meeting(test_x, y, oQblock)) {
                        x = test_x;
                        revive_clear = true;
                        break;
                    }

                    push_dir = facing;
                    test_x = x + push_dir * push;

                    if (!place_meeting(test_x, y, oWall) && !place_meeting(test_x, y, Brick_block) && !place_meeting(test_x, y, oQblock)) {
                        x = test_x;
                        revive_clear = true;
                        break;
                    }
                }
            }

            if (!revive_clear) {
                for (var push_y = 1; push_y <= 6 && !revive_clear; push_y++) {
                    var test_y = y - push_y;

                    if (!place_meeting(x, test_y, oWall) && !place_meeting(x, test_y, Brick_block) && !place_meeting(x, test_y, oQblock)) {
                        y = test_y;
                        revive_clear = true;
                        break;
                    }
                }
            }
        }
    }
}

// ─────────────────────────────
// COLLISIONS ENNEMIS SHELL
// ─────────────────────────────
if (is_shell && is_shell_moving) {
    var _shell_dir = sign(xspd);
    if (_shell_dir == 0) _shell_dir = facing;

    var _hit_list = ds_list_create();
    var _hit_x1 = min(bbox_left, bbox_left + _shell_dir * max(2, abs(xspd)));
    var _hit_x2 = max(bbox_right, bbox_right + _shell_dir * max(2, abs(xspd)));
    var _hit_count = collision_rectangle_list(_hit_x1, bbox_top - 2, _hit_x2, bbox_bottom + 2, oEnemyParent, false, true, _hit_list, false);
    for (var _i = 0; _i < _hit_count; _i++) {
        var _enemy = _hit_list[| _i];

        if (_enemy == noone || _enemy == id || !instance_exists(_enemy)) {
            continue;
        }

        if (variable_instance_exists(_enemy, "is_dead") && _enemy.is_dead) {
            continue;
        }

        with (_enemy) {
            if (variable_instance_exists(id, "held_by")) held_by = noone;
            if (variable_instance_exists(id, "is_shell")) is_shell = false;
            if (variable_instance_exists(id, "is_shell_moving")) is_shell_moving = false;
            if (variable_instance_exists(id, "shield_active")) shield_active = false;
            if (variable_instance_exists(id, "hp")) hp = 0;
            if (variable_instance_exists(id, "death_timer")) death_timer = 0;

            var _can_mark_dead = variable_instance_exists(id, "is_dead");
            if (variable_instance_exists(id, "is_dead")) {
                is_dead = true;
            } else {
                instance_destroy();
            }

            if (_can_mark_dead) {
                if (object_index == obj_goomba) {
                    sprite_index = spr_goomba_dead;
                    image_speed = 0;
                    if (variable_instance_exists(id, "yspd")) yspd = -5;
                    alarm[0] = 180;
                } else {
                    if (object_index == oShieldEnemy && asset_get_index("spr_shield_enemy_broken") != -1) {
                        sprite_index = spr_shield_enemy_broken;
                        image_speed = 0.25;
                    }

                    if (variable_instance_exists(id, "xspd")) xspd = other.facing * 2;
                    if (variable_instance_exists(id, "yspd")) yspd = -4;
                    alarm[0] = max(alarm[0], 60);
                }
            }
        }

        scr_koopa_shell_combo_register(id, shell_combo_owner);
    }

    ds_list_destroy(_hit_list);
}

// ─────────────────────────────
// TURNAROUND KOOPA NORMAL
// ─────────────────────────────
if (!is_shell && koopa_type == 0 && koopa_color == 1 && on_ground && revive_turn_lock <= 0 && !blocked_horizontally) {
    var front_x = x + facing * max(6, (bbox_right - bbox_left) * 0.5);
    var floor_ahead = scr_slope_has_support_at(front_x, bbox_bottom, 8, false, true);

    if (!floor_ahead) {
        facing *= -1;
    }
}

scr_online_send_koopa_state(id);
