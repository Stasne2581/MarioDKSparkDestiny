if (scr_online_apply_remote_actor_state(id, "dk")) {
    exit;
}

var _coop_active = scr_multiplayer_active();

if (!_coop_active && variable_global_exists("noDK") && global.noDK == true) {
    instance_destroy();
    exit;
}

if (_coop_active) {
    global.noDK = false;
    dk_is_controlled = true;
    coop_player_slot = scr_coop_actor_input_slot("dk");
    scr_multiplayer_apply_player_input(coop_player_slot, "dk");
}

if (global.is_paused) {
    image_speed = 0;
    exit;
}

if (scr_player_health_update()) exit;

if (!can_move_dk) {
    xspd = 0;
    yspd = 0;
    sprite_index = dk_idle;
    image_speed = 0.2;
    is_wall_sliding = false;
    exit;
}

if (!variable_instance_exists(id, "dk_waiting_for_mario_land")) dk_waiting_for_mario_land = false;
dk_waiting_for_mario_land = false;

var slope_contact = undefined;
if (on_ground || yspd >= 0) {
    slope_contact = scr_slope_get_player_contact(max(6, abs(yspd) + abs(xspd) * 3 + 4));
}
var climb_card_floor_contact = scr_climb_card_minigame_floor_contact(id, 2);

on_ground = place_meeting(x, y + 1, oWall)
    || place_meeting(x, y + 1, Brick_block)
    || place_meeting(x, y + 1, oGeyser)
    || place_meeting(x, y + 1, Brick_block_piece)
    || place_meeting(x, y + 1, oQblock)
    || scr_player_is_on_semisolid(1)
    || !is_undefined(slope_contact)
    || !is_undefined(climb_card_floor_contact);

if (on_ground) {
    canJump = max(canJump, 2);
} else if (canJump > 0) {
    canJump--;
}
scr_enemy_combo_reset_if_grounded(id);

if (!dk_is_controlled) {
    dk_hanging = false;
    dk_hang_zone = noone;
    follow_dk();
    scr_actor_unstuck_from_solid(72, 1);
    scr_invincibility();
    exit;
}

scr_player_inputs();
if (scr_pipe_state()) exit;
scr_water();
scr_barrel();
scr_vibration()

var _dk_launch_pressed_now = variable_global_exists("key_dk_launch_pressed") && global.key_dk_launch_pressed;
if (_dk_launch_pressed_now) {
    if (dk_launch_aiming || dk_launch_waiting_mario) {
        scr_dk_launch_cancel();
    } else {
        scr_dk_launch_request_wait();
    }
}

if (scr_dk_launch_update_wait()) {
    sprite_index = dk_idle;
    image_speed = 0.15;
    scr_invincibility();
    scr_life_and_coins();
    exit;
}

var _launch_handled = scr_dk_launch_update_aim();
if (_launch_handled) {
    if (!dk_launch_aiming) {
        scr_invincibility();
        exit;
    }

    if (!variable_instance_exists(id, "dk_launch_slow_factor")) dk_launch_slow_factor = 0.35;
    if (!variable_instance_exists(id, "dk_launch_locked_left")) dk_launch_locked_left = going_left;

    var _saved_move_spd = moveSpd;
    var _saved_max_spd = maxSpd;
    var _launch_left = dk_launch_locked_left;
    var _launch_max_x = max(0.45, _saved_move_spd * dk_launch_slow_factor);

    moveSpd = _launch_max_x;
    maxSpd = max(0.45, _saved_max_spd * dk_launch_slow_factor);
    is_rolling = false;
    roll_timer = 0;
    is_punching = false;
    dk_punch_timer = 0;

    is_wall_sliding = false;
    force_wall_slide_timer = 0;
    scr_movement_x_dk();
    scr_leaf_power_update_meter();
    xspd = clamp(xspd, -_launch_max_x, _launch_max_x);
    scr_movement_y_dk();

    scr_collision_horizontal();
    scr_collision_vertical_mario();
    scr_actor_unstuck_from_solid(72, 1);

    if (on_ground && air_attack_type == "" && !is_climbing) {
        yspd = 0;
        wanted_yspd = 0;
    }

    moveSpd = _saved_move_spd;
    maxSpd = _saved_max_spd;
    going_left = _launch_left;

    var _aim_mario = instance_find(oPlayer, 0);
    if (_aim_mario != noone) {
        scr_dk_launch_place_mario(id, _aim_mario);
    }

    scr_animation_dk();
    scr_invincibility();
    scr_life_and_coins();
    exit;
}

if (!variable_instance_exists(id, "dk_hanging")) dk_hanging = false;
if (!variable_instance_exists(id, "dk_hang_zone")) dk_hang_zone = noone;
if (!variable_instance_exists(id, "dk_hang_move_speed")) dk_hang_move_speed = 1.5;
if (!variable_instance_exists(id, "dk_hang_cooldown")) dk_hang_cooldown = 0;
if (!variable_instance_exists(id, "dk_hang_no_grav_timer")) dk_hang_no_grav_timer = 0;
if (!variable_instance_exists(id, "dk_hang_trans_cooldown")) dk_hang_trans_cooldown = 0;
if (!variable_instance_exists(id, "dk_hang_t")) dk_hang_t = 0.5;

if (dk_hang_cooldown > 0) dk_hang_cooldown--;
if (dk_hang_trans_cooldown > 0) dk_hang_trans_cooldown--;

// ── Helper functions ──
function scr_hang_zone_endpoints(_zone) {
    if (_zone.object_index == oSlope_hang) {
        var _lx = _zone.bbox_left + 1;
        var _rx = _zone.bbox_right - 1;
        var _ly = scr_slope_get_hang_surface_y(_zone, _lx, _zone.bbox_bottom);
        var _ry = scr_slope_get_hang_surface_y(_zone, _rx, _zone.bbox_bottom);
        return [_lx, _ly, _rx, _ry];
    }

    var _spr = _zone.sprite_index;
    var _w = sprite_exists(_spr) ? sprite_get_width(_spr) * abs(_zone.image_xscale) : max(1, abs(_zone.bbox_right - _zone.bbox_left));
    var _h = sprite_exists(_spr) ? sprite_get_height(_spr) * abs(_zone.image_yscale) : max(1, abs(_zone.bbox_bottom - _zone.bbox_top));
    var _base_angle = _zone.image_angle;
    var _axis_angle = (_h > _w) ? _base_angle - 90 : _base_angle;
    var _axis_len = max(1, (_h > _w) ? _h : _w);

    // Sprite origins for these collision strips are top-left. Keeping the math explicit
    // makes rotated room instances transition cleanly from one strip to another.
    var _cx = _zone.x + lengthdir_x(_w * 0.5, _base_angle) + lengthdir_x(_h * 0.5, _base_angle - 90);
    var _cy = _zone.y + lengthdir_y(_w * 0.5, _base_angle) + lengthdir_y(_h * 0.5, _base_angle - 90);
    var _hx = lengthdir_x(_axis_len * 0.5, _axis_angle);
    var _hy = lengthdir_y(_axis_len * 0.5, _axis_angle);

    return [_cx - _hx, _cy - _hy, _cx + _hx, _cy + _hy];
}

function scr_hang_zone_angle(_zone) {
    var _p = scr_hang_zone_endpoints(_zone);
    return point_direction(_p[0], _p[1], _p[2], _p[3]);
}

function scr_hang_is_vertical(_a) {
    var _n = ((_a % 180) + 180) % 180;
    return abs(_n - 90) <= 24;
}

function scr_hang_project_t(_zone, _wx, _wy) {
    var _p = scr_hang_zone_endpoints(_zone);
    var _vx = _p[2] - _p[0];
    var _vy = _p[3] - _p[1];
    var _len2 = max(1, _vx * _vx + _vy * _vy);
    return clamp(((_wx - _p[0]) * _vx + (_wy - _p[1]) * _vy) / _len2, 0, 1);
}

function scr_hang_point_at_t(_zone, _t) {
    var _p = scr_hang_zone_endpoints(_zone);
    return [
        lerp(_p[0], _p[2], clamp(_t, 0, 1)),
        lerp(_p[1], _p[3], clamp(_t, 0, 1))
    ];
}

function scr_hang_segment_len(_zone) {
    var _p = scr_hang_zone_endpoints(_zone);
    return max(1, point_distance(_p[0], _p[1], _p[2], _p[3]));
}

function scr_hang_find_other(_x, _y, _avoid, _radius) {
    var _best = noone;
    var _best_dist = _radius;

    var _count = instance_number(oDKHangZone);
    for (var _i = 0; _i < _count; _i++) {
        var _z = instance_find(oDKHangZone, _i);
        if (_z == noone || _z == _avoid) continue;
        var _t = scr_hang_project_t(_z, _x, _y);
        var _pt = scr_hang_point_at_t(_z, _t);
        var _d = point_distance(_x, _y, _pt[0], _pt[1]);
        if (_d < _best_dist) {
            _best = _z;
            _best_dist = _d;
        }
    }

    _count = instance_number(oSlope_hang);
    for (var _j = 0; _j < _count; _j++) {
        var _s = instance_find(oSlope_hang, _j);
        if (_s == noone || _s == _avoid) continue;
        var _st = scr_hang_project_t(_s, _x, _y);
        var _spt = scr_hang_point_at_t(_s, _st);
        var _sd = point_distance(_x, _y, _spt[0], _spt[1]);
        if (_sd < _best_dist) {
            _best = _s;
            _best_dist = _sd;
        }
    }

    return _best;
}

var _dk_ability_held = variable_global_exists("key_ability_dk_held") && global.key_ability_dk_held;
var _zone_now = instance_place(x, y, oDKHangZone);
if (_zone_now == noone) _zone_now = instance_place(x, y, oSlope_hang);

var _GRAB_TOL = 12;
var _top_off = bbox_top - y;

// ── Lâcher ──
if (dk_hanging && variable_global_exists("key_jump_pressed") && global.key_jump_pressed) {
    if (instance_exists(dk_hang_zone)) {
        xspd = going_left ? 2.5 : -2.5;
        yspd = scr_hang_is_vertical(scr_hang_zone_angle(dk_hang_zone)) ? 0 : 2;
    } else {
        yspd = 2;
    }
    dk_hanging = false;
    dk_hang_zone = noone;
    dk_hang_cooldown = 10;
    dk_hang_no_grav_timer = 18;
    on_ground = false;
    exit;
}

// ── Grab ──
if (!dk_hanging && dk_hang_cooldown <= 0 && _dk_ability_held) {
    var _anchor_y = y + _top_off + 2;
    var _candidate = scr_hang_find_other(x, _anchor_y, noone, _GRAB_TOL + 18);
    if (_candidate == noone && _zone_now != noone) _candidate = _zone_now;

    if (_candidate != noone) {
        dk_hang_zone = _candidate;
        dk_hang_t = scr_hang_project_t(_candidate, x, _anchor_y);
        var _grab_pt = scr_hang_point_at_t(_candidate, dk_hang_t);
        x = _grab_pt[0];
        y = _grab_pt[1] - _top_off - 2;
        dk_hanging = true;

        var _grab_angle = scr_hang_zone_angle(_candidate);
        var _gx = lengthdir_x(1, _grab_angle);
        going_left = (_gx < -0.05);
        facing_left = going_left;
    }
}

// ── Accroché — mouvement + transition aux bords ──
if (dk_hanging) {
    if (instance_exists(dk_hang_zone) && _dk_ability_held) {
        var _up = variable_global_exists("key_up") && global.key_up;
        var _down = variable_global_exists("key_down") && global.key_down;
        var _left = variable_global_exists("key_left") && global.key_left;
        var _right = variable_global_exists("key_right") && global.key_right;
        var _ix = (_right ? 1 : 0) - (_left ? 1 : 0);
        var _iy = (_down ? 1 : 0) - (_up ? 1 : 0);
        var _angle = scr_hang_zone_angle(dk_hang_zone);
        var _p = scr_hang_zone_endpoints(dk_hang_zone);
        var _len = max(1, point_distance(_p[0], _p[1], _p[2], _p[3]));
        var _dx = (_p[2] - _p[0]) / _len;
        var _dy = (_p[3] - _p[1]) / _len;
        var _input_along = _ix * _dx + _iy * _dy;
        var _moved = abs(_input_along) > 0.12;

        if (!variable_instance_exists(id, "dk_hang_t")) {
            dk_hang_t = scr_hang_project_t(dk_hang_zone, x, y + _top_off + 2);
        }

        if (_moved) {
            var _dir = sign(_input_along);
            var _wanted_t = dk_hang_t + (_dir * dk_hang_move_speed) / _len;
            var _edge_t = clamp(_wanted_t, 0, 1);
            var _hit_edge = (_wanted_t < 0 || _wanted_t > 1);
            dk_hang_t = _edge_t;

            if (_hit_edge && dk_hang_trans_cooldown <= 0) {
                var _edge_pt = scr_hang_point_at_t(dk_hang_zone, _edge_t);
                var _probe_x = _edge_pt[0] + _dx * _dir * 24;
                var _probe_y = _edge_pt[1] + _dy * _dir * 24;
                var _next = scr_hang_find_other(_probe_x, _probe_y, dk_hang_zone, 58);
                if (_next == noone) {
                    _next = scr_hang_find_other(_edge_pt[0], _edge_pt[1], dk_hang_zone, 58);
                }

                if (_next != noone) {
                    var _old_vx = _dx * _dir;
                    var _old_vy = _dy * _dir;
                    var _np = scr_hang_zone_endpoints(_next);
                    var _nlen = max(1, point_distance(_np[0], _np[1], _np[2], _np[3]));
                    var _ndx = (_np[2] - _np[0]) / _nlen;
                    var _ndy = (_np[3] - _np[1]) / _nlen;
                    var _next_dir = sign(_old_vx * _ndx + _old_vy * _ndy);
                    if (_next_dir == 0) _next_dir = sign(_ix * _ndx + _iy * _ndy);
                    if (_next_dir == 0) _next_dir = _dir;

                    dk_hang_zone = _next;
                    dk_hang_t = scr_hang_project_t(_next, _edge_pt[0], _edge_pt[1]);
                    dk_hang_t = clamp(dk_hang_t + (_next_dir * dk_hang_move_speed) / _nlen, 0, 1);
                    dk_hang_trans_cooldown = 3;
                }
            }

            var _look_angle = scr_hang_zone_angle(dk_hang_zone);
            var _look_x = lengthdir_x(_dir, _look_angle);
            if (abs(_look_x) > 0.08) {
                going_left = (_look_x < 0);
                facing_left = going_left;
            } else if (_left || _right) {
                going_left = _left;
                facing_left = _left;
            }
        }

        var _pt = scr_hang_point_at_t(dk_hang_zone, dk_hang_t);
        x = _pt[0];
        y = _pt[1] - _top_off - 2;

        xspd = 0;
        yspd = 0;
        wanted_xspd = 0;
        wanted_yspd = 0;
        is_rolling = false;
        roll_timer = 0;
        roll_speed = 0;
        is_punching = false;
        dk_punch_timer = 0;
        air_attack_type = "";
        is_air_attacking = false;
        is_diving = false;
        dive_initialized = false;
        on_ground = false;
        canJump = 0;
        sprite_index = going_left ? dk_idle_l : dk_idle;
        image_speed = (_up || _down || _left || _right) ? 0.25 : 0.15;
        scr_invincibility();
        scr_life_and_coins();
        exit;
    } else {
        dk_hanging = false;
        dk_hang_zone = noone;
        yspd = 0;
    }
}

var punching = scr_dk_punch();

if (!punching) {
    dk_roll();
    is_wall_sliding = false;
    force_wall_slide_timer = 0;
    scr_movement_x_dk();
    scr_leaf_power_update_meter();
    scr_movement_y_dk();
} else {
    wanted_xspd = 0;
    wanted_yspd = 0;
}

scr_collision_horizontal();
scr_collision_vertical_mario();
scr_actor_unstuck_from_solid(72, 1);
if (_coop_active) scr_coop_body_collision_step(id);

if (on_ground && air_attack_type == "" && !is_climbing) {
    yspd = 0;
    wanted_yspd = 0;
}

scr_animation_dk();
scr_invincibility();
scr_life_and_coins();
scr_online_send_actor_state("dk", id);

if (_coop_active && y > room_height + 100) {
    scr_coop_start_actor_death(id, false);
}
