// ── Direction helpers ──

function scr_pipe_dir(_dir) {
    switch (string_lower(string(_dir))) {
        case "up":    return { x: 0, y: -1 };
        case "down":  return { x: 0, y: 1 };
        case "left":  return { x: -1, y: 0 };
        case "right": return { x: 1, y: 0 };
    }
    return { x: 0, y: 1 };
}

function scr_pipe_opposite_dir(_dir) {
    switch (string_lower(string(_dir))) {
        case "up":    return "down";
        case "down":  return "up";
        case "left":  return "right";
        case "right": return "left";
    }
    return "up";
}

function scr_pipe_get_dir(_pipe) {
    if (_pipe.object_index == oLevelPipe) {
        var _a = round((_pipe.image_angle % 360 + 360) % 360 / 90) * 90 % 360;
        switch (_a) {
            case 0:   return "down";
            case 90:  return "right";
            case 180: return "up";
            case 270: return "left";
        }
    }
    var _dir = variable_instance_exists(_pipe, "pipe_direction") ? string(_pipe.pipe_direction) : "down";
    switch (string_lower(_dir)) {
        case "up": case "down": case "left": case "right": return _dir;
    }
    return "down";
}

// ── Actor helpers ──

function scr_pipe_actor_sprite(_actor) {
    var _left = variable_instance_exists(_actor, "going_left") && _actor.going_left;
    if (_actor.object_index == oDonkey_kong)
        return _left ? dk_idle_l : dk_idle;
    return _left ? mario_idle_l : mario_idle;
}

function scr_pipe_entry_pos(_actor, _pipe, _dir) {
    if (_pipe.object_index == oLevelDoor) return { x: _actor.x, y: _actor.y };
    if (abs(_dir.y) > 0) return { x: _pipe.x, y: _actor.y };
    return { x: _actor.x, y: _pipe.y };
}

function scr_pipe_exit_pos(_actor, _pipe, _dir) {
    var _pos = { x: _pipe.x, y: _pipe.y };
    if (_pipe.object_index == oLevelDoor) return _pos;
    var _l = _actor.bbox_left - _actor.x;
    var _r = _actor.bbox_right - _actor.x;
    var _t = _actor.bbox_top - _actor.y;
    var _b = _actor.bbox_bottom - _actor.y;
    if (_dir.y < 0) _pos.y = _pipe.bbox_top - 1 - _b;
    else if (_dir.y > 0) _pos.y = _pipe.bbox_bottom + 1 - _t;
    if (_dir.x < 0) _pos.x = _pipe.bbox_left - 1 - _r;
    else if (_dir.x > 0) _pos.x = _pipe.bbox_right + 1 - _l;
    return _pos;
}

// ── Find pipes ──

function scr_pipe_find_by_id(_id) {
    if (string(_id) == "") return noone;
    var _types = [oLevelPipe, oPipe_down, oLevelDoor];
    for (var _obj = 0; _obj < 3; _obj++) {
        var _type = _types[_obj];
        var _n = instance_number(_type);
        for (var _i = 0; _i < _n; _i++) {
            var _p = instance_find(_type, _i);
            if (variable_instance_exists(_p, "pipe_id") && string(_p.pipe_id) == string(_id))
                return _p;
        }
    }
    return noone;
}

function scr_pipe_find_dest(_source) {
    var _id = variable_instance_exists(_source, "target_pipe_id") ? string(_source.target_pipe_id) : "";
    var _t = scr_pipe_find_by_id(_id);
    if (_t != noone) return _t;
    var _best = noone;
    var _best_d = 999999999;
    var _types = [oLevelPipe, oPipe_down, oLevelDoor];
    for (var _obj = 0; _obj < 3; _obj++) {
        var _type = _types[_obj];
        var _n = instance_number(_type);
        for (var _i = 0; _i < _n; _i++) {
            var _p = instance_find(_type, _i);
            if (_p == _source) continue;
            var _d = point_distance(_source.x, _source.y, _p.x, _p.y);
            if (_d < _best_d) { _best = _p; _best_d = _d; }
        }
    }
    return _best;
}

// ── Input helpers ──

function scr_pipe_input_matches(_dir) {
    switch (string_lower(string(_dir))) {
        case "up":    return (variable_global_exists("key_up") && global.key_up) || keyboard_check(vk_up)    || scr_gamepad_axis_value(gp_axislv) < -0.5;
        case "left":  return (variable_global_exists("key_left") && global.key_left) || keyboard_check(vk_left)  || scr_gamepad_axis_value(gp_axislh) < -0.5;
        case "right": return (variable_global_exists("key_right") && global.key_right) || keyboard_check(vk_right) || scr_gamepad_axis_value(gp_axislh) > 0.5;
    }
    return (variable_global_exists("key_down") && global.key_down) || keyboard_check(vk_down) || scr_gamepad_axis_value(gp_axislv) > 0.5;
}

// ── Room / music helpers ──

function scr_pipe_room_asset(_name) {
    return is_real(_name) ? _name : max(0, asset_get_index(string(_name)));
}

function scr_pipe_hint_music(_room) {
    var _rooms = ["level_1_1__1","level_1_2__1","level_1_3__1","level_1_4__1"];
    for (var _i = 0; _i < 4; _i++)
        if (_room == asset_get_index(_rooms[_i])) return asset_get_index("deep_keep");
    var _beach = ["level_1_A1__1","Room1_1","level_beach_template"];
    for (var _i = 0; _i < 3; _i++)
        if (_room == asset_get_index(_beach[_i])) return asset_get_index("beach_song");
    if (_room == asset_get_index("Room1")) return asset_get_index("beach_song2");
    return -1;
}

function scr_pipe_stop_music(_room, _override) {
    var _m = string(_override) != "" ? asset_get_index(string(_override)) : scr_pipe_hint_music(_room);
    if (_m >= 0 && variable_global_exists("room_music_above_asset") && global.room_music_above_asset >= 0 && global.room_music_above_asset != _m)
        scr_room_music_stop_current();
}

// ── Door visuals ──

function scr_pipe_door_begin(_actor) {
    if (!variable_instance_exists(_actor, "pipe_viz_mode") || _actor.pipe_viz_mode != "door") {
        _actor.pipe_viz_sx = _actor.image_xscale;
        _actor.pipe_viz_sy = _actor.image_yscale;
        _actor.pipe_viz_a = _actor.image_alpha;
    }
    _actor.pipe_viz_mode = "door";
}

function scr_pipe_door_reset(_actor) {
    if (variable_instance_exists(_actor, "pipe_viz_mode") && _actor.pipe_viz_mode == "door") {
        if (variable_instance_exists(_actor, "pipe_viz_sx")) _actor.image_xscale = _actor.pipe_viz_sx;
        if (variable_instance_exists(_actor, "pipe_viz_sy")) _actor.image_yscale = _actor.pipe_viz_sy;
        if (variable_instance_exists(_actor, "pipe_viz_a")) _actor.image_alpha = _actor.pipe_viz_a;
        _actor.pipe_viz_mode = "";
    }
}

// ── Overlap ratio helpers ──

function scr_pipe_bottom_overlap_ratio(_actor, _pipe) {
    var _aw = _actor.bbox_right - _actor.bbox_left;
    if (_aw <= 0) return 0;

    var _ox1 = max(_actor.bbox_left, _pipe.bbox_left);
    var _ox2 = min(_actor.bbox_right, _pipe.bbox_right);

    return max(0, _ox2 - _ox1) / _aw;
}

function scr_pipe_side_overlap_ratio(_actor, _pipe) {
    var _ah = _actor.bbox_bottom - _actor.bbox_top;
    if (_ah <= 0) return 0;

    var _oy1 = max(_actor.bbox_top, _pipe.bbox_top);
    var _oy2 = min(_actor.bbox_bottom, _pipe.bbox_bottom);

    return max(0, _oy2 - _oy1) / _ah;
}


function scr_pipe_feet_aligned(_actor, _pipe) {
    var _ph = _pipe.bbox_bottom - _pipe.bbox_top;
    if (_ph <= 0) return false;
    return _actor.bbox_bottom >= _pipe.bbox_bottom - _ph * 0.1;
}

// ── Entry zone detection ──

function scr_pipe_zone(_pipe) {
    var _w = variable_instance_exists(_pipe, "pipe_entry_width")  ? max(4, _pipe.pipe_entry_width)  : 36;
    var _d = variable_instance_exists(_pipe, "pipe_entry_depth")  ? max(4, _pipe.pipe_entry_depth)  : 22;
    var _dir = scr_pipe_get_dir(_pipe);
    var _dv = scr_pipe_dir(_dir);
    var _x1 = _pipe.x - _w * 0.5, _x2 = _pipe.x + _w * 0.5;
    var _y1 = _pipe.y - _w * 0.5, _y2 = _pipe.y + _w * 0.5;
    if (_dv.x > 0)      { _x1 = _pipe.x - _d;     _x2 = _pipe.x + 4; }
    else if (_dv.x < 0) { _x1 = _pipe.x - 4;      _x2 = _pipe.x + _d; }
    else if (_dv.y > 0) { _y1 = _pipe.y - _d;     _y2 = _pipe.y + 4; }
    else                { _y1 = _pipe.y - 4;       _y2 = _pipe.y + _d; }
    return { x1: _x1, y1: _y1, x2: _x2, y2: _y2 };
}

function scr_pipe_touching_actor(_pipe) {
    var _z = scr_pipe_zone(_pipe);
    var _a = collision_rectangle(_z.x1, _z.y1, _z.x2, _z.y2, oPlayer, false, true);
    if (_a != noone && variable_instance_exists(_a, "mario_is_controlled") && !_a.mario_is_controlled) _a = noone;
    if (_a == noone) {
        _a = collision_rectangle(_z.x1, _z.y1, _z.x2, _z.y2, oDonkey_kong, false, true);
        if (_a != noone && (!variable_instance_exists(_a, "dk_is_controlled") || !_a.dk_is_controlled)) _a = noone;
    }
    return _a;
}

function scr_pipe_touching_bbox(_actor, _pipe) {
    var _pad = 2;
    return _actor.bbox_right  >= _pipe.bbox_left  - _pad
        && _actor.bbox_left   <= _pipe.bbox_right + _pad
        && _actor.bbox_bottom >= _pipe.bbox_top   - _pad
        && _actor.bbox_top    <= _pipe.bbox_bottom + _pad;
}

function scr_pipe_can_enter(_actor, _pipe) {
    if (_actor == noone || !instance_exists(_actor)) return false;
    if (_pipe == noone || !instance_exists(_pipe)) return false;
    if (!variable_global_exists("pipe_transition_busy")) global.pipe_transition_busy = false;
    if (global.pipe_transition_busy) return false;
    if (variable_instance_exists(_pipe, "one_way") && _pipe.one_way != 0) return false;
    if (!scr_pipe_touching_bbox(_actor, _pipe)) return false;
    var _pdir = scr_pipe_get_dir(_pipe);
    if (_pdir == "down" && scr_pipe_bottom_overlap_ratio(_actor, _pipe) < 0.9) return false;
    if ((_pdir == "left" || _pdir == "right") && !scr_pipe_feet_aligned(_actor, _pipe)) return false;
    if (variable_instance_exists(_actor, "pipe_state") && _actor.pipe_state != "none") return false;
    if (variable_instance_exists(_actor, "pipe_cooldown") && _actor.pipe_cooldown > 0) return false;
    return true;
}

// ── Start pipe transition (anim_in) ──

function scr_pipe_start(_actor, _pipe) {
    if (!scr_pipe_can_enter(_actor, _pipe)) return false;

    var _dir = scr_pipe_get_dir(_pipe);
    var _anim_frames = (_dir == "left" || _dir == "right") ? 22 : 14;

    if (_pipe.object_index == oLevelDoor) {
        scr_pipe_door_begin(_actor);
        if (variable_instance_exists(_pipe, "door_open_timer"))
            _pipe.door_open_timer = max(_pipe.door_open_timer, _anim_frames + 8);
    }

    _actor.pipe_src = _pipe;
    _actor.pipe_type = variable_instance_exists(_pipe, "pipe_type") ? round(_pipe.pipe_type) : 0;
    _actor.pipe_tgt_id = variable_instance_exists(_pipe, "target_pipe_id") ? string(_pipe.target_pipe_id) : "";
    _actor.pipe_tgt_room = variable_instance_exists(_pipe, "target_room") ? string(_pipe.target_room) : "";
    _actor.pipe_tgt_music = variable_instance_exists(_pipe, "target_music") ? string(_pipe.target_music) : "";
    _actor.pipe_tgt_x = variable_instance_exists(_pipe, "target_x") ? _pipe.target_x : 0;
    _actor.pipe_tgt_y = variable_instance_exists(_pipe, "target_y") ? _pipe.target_y : 0;
    _actor.pipe_kind = (_actor.object_index == oDonkey_kong) ? "dk" : "mario";
    _actor.pipe_cooldown = 0;
    _actor.pipe_dir = _dir;

    if (_actor.object_index == oDonkey_kong) {
        _actor.sprite_index = scr_pipe_actor_sprite(_actor);
    } else {
        var _is_gp = _dir == "down"
            && variable_instance_exists(_actor, "air_attack_type")
            && _actor.air_attack_type == "ground_pound";
        if (_is_gp) {
            var _z = scr_pipe_zone(_pipe);
            _actor.y = _z.y1 - (sprite_get_bbox_bottom(_actor.sprite_index) - sprite_get_yoffset(_actor.sprite_index)) - 1;
        }
        var _spr = -1;
        if (_is_gp) {
            _spr = asset_get_index("mario_pipe_in_gp");
            if (_spr == -1) _spr = asset_get_index("mario_pipe_in_gp_right");
        }
        if (_spr == -1) _spr = asset_get_index("mario_pipe_in_" + _dir);
        if (_spr != -1) {
            _actor.sprite_index = _spr;
            _actor.image_index = 0;
            _actor.image_speed = 0;
        }
    }

    _actor.pipe_state = "anim_in";
    _actor.pipe_timer = 0;
    _actor.pipe_duration = _anim_frames;
    _actor.xspd = 0; _actor.yspd = 0;
    _actor.wanted_xspd = 0; _actor.wanted_yspd = 0;

    if (_actor.object_index == oPlayer && _actor.pipe_type != 1) {
        var _tgt_pipe = scr_pipe_find_dest(_pipe);
        if (_tgt_pipe != noone) {
            var _od = scr_pipe_dir(scr_pipe_opposite_dir(_dir));
            var _ep = scr_pipe_exit_pos(_actor, _tgt_pipe, _od);
            global.pipe_cam_target_x = _ep.x - 75;
            global.pipe_cam_target_y = _ep.y;
        }
    }

    global.pipe_transition_busy = true;
    if (asset_get_index("pipe_enter") >= 0)
        audio_play_sound(pipe_enter, 1, false);

    return true;
}

// ── Exit from pipe (anim_out) ──

function scr_pipe_start_exit(_actor, _pipe, _instant) {
    if (_instant) {
        _actor.x = global.pipe_arrival_x;
        _actor.y = global.pipe_arrival_y;
        _actor.visible = true;
        _actor.pipe_state = "none";
        _actor.pipe_cooldown = 12;
        scr_pipe_door_reset(_actor);
        global.pipe_arrival_active = false;
        return;
    }

    var _dir = scr_pipe_get_dir(_pipe);
    var _od = scr_pipe_dir(scr_pipe_opposite_dir(_dir));
    var _ep = scr_pipe_exit_pos(_actor, _pipe, _od);
    var _anim_frames = 14;

    _actor.x = _ep.x;
    _actor.y = _ep.y;

    if (_pipe.object_index == oLevelDoor) {
        scr_pipe_door_begin(_actor);
        if (variable_instance_exists(_pipe, "door_open_timer"))
            _pipe.door_open_timer = max(_pipe.door_open_timer, _anim_frames + 8);
    }

    if (_actor.object_index == oDonkey_kong) {
        _actor.sprite_index = scr_pipe_actor_sprite(_actor);
    } else {
        var _spr = asset_get_index("mario_pipe_out_" + scr_pipe_opposite_dir(_dir));
        if (_spr != -1) {
            _actor.sprite_index = _spr;
            _actor.image_index = 0;
            _actor.image_speed = 0;
        }
    }

    _actor.pipe_state = "anim_out";
    _actor.pipe_timer = 0;
    _actor.pipe_duration = _anim_frames;
    _actor.visible = true;
}

// ── Room transition ──

function scr_pipe_go_room(_actor) {
    var _room = scr_pipe_room_asset(_actor.pipe_tgt_room);
    if (_room == noone || _room < 0) { scr_pipe_arrive_local(_actor); return; }

    _actor.pipe_state = "room_transition";
    _actor.visible = false;
    global.pipe_arrival_active = true;
    global.pipe_arrival_target_id = _actor.pipe_tgt_id;
    global.pipe_arrival_actor_kind = _actor.pipe_kind;
    global.pipe_arrival_x = _actor.pipe_tgt_x;
    global.pipe_arrival_y = _actor.pipe_tgt_y;

    scr_pipe_stop_music(_room, _actor.pipe_tgt_music);

    global.circle_transition_kind = "pipe_room";
    global.circle_transition_next_room = _room;
    global.circle_transition_close_sprite = transition_in_level_round;
    global.circle_transition_open_sprite = transition_after_level_round;
    global.circle_transition_speed = 0.55;
    if (!instance_exists(oCircleTransition))
        instance_create_depth(0, 0, -1000000, oCircleTransition);
}

function scr_pipe_arrive_local(_actor) {
    var _tgt = scr_pipe_find_dest(_actor.pipe_src);
    if (_tgt != noone) {
        var _dir = scr_pipe_get_dir(_tgt);
        var _od = scr_pipe_dir(scr_pipe_opposite_dir(_dir));
        var _ep = scr_pipe_exit_pos(_actor, _tgt, _od);
        _actor.x = _ep.x;
        _actor.y = _ep.y;
        scr_pipe_start_exit(_actor, _tgt, false);
        return;
    }

    _actor.x = _actor.pipe_tgt_x;
    _actor.y = _actor.pipe_tgt_y;
    _actor.pipe_state = "none";
    _actor.pipe_cooldown = 12;
    _actor.visible = true;
    global.pipe_transition_busy = false;
    scr_pipe_door_reset(_actor);
}

// ── Room arrival (called by oCircleTransition on new room) ──

function scr_pipe_apply_arrival(_mario) {
    if (!variable_global_exists("pipe_arrival_active") || !global.pipe_arrival_active) return false;

    var _tgt = scr_pipe_find_by_id(global.pipe_arrival_target_id);
    var _actor = _mario;

    if (global.pipe_arrival_actor_kind == "dk" && instance_exists(oDonkey_kong)) {
        _actor = instance_find(oDonkey_kong, 0);
        _mario.mario_is_controlled = false;
        _actor.dk_is_controlled = true;
        _mario.x = _actor.x;
        _mario.y = _actor.y;
    } else {
        _mario.mario_is_controlled = true;
        if (instance_exists(oDonkey_kong))
            with (oDonkey_kong) dk_is_controlled = false;
    }

    if (_tgt != noone)
        scr_pipe_start_exit(_actor, _tgt, false);
    else
        scr_pipe_start_exit(_actor, noone, true);

    _actor.xspd = 0;
    _actor.yspd = 0;
    _actor.visible = true;
    global.pipe_arrival_active = false;
    return true;
}

// ── Main state machine (called by player/DK each step) ──

function scr_pipe_state() {
    if (!variable_instance_exists(id, "pipe_state")) pipe_state = "none";
    if (!variable_instance_exists(id, "pipe_cooldown")) pipe_cooldown = 0;
    if (pipe_cooldown > 0) pipe_cooldown--;

    if (pipe_state == "none") return false;

    xspd = 0; yspd = 0;
    wanted_xspd = 0; wanted_yspd = 0;
    image_angle = 0;

    // ── Anim In (playing entry sprite at pipe entrance) ──
    if (pipe_state == "anim_in" || pipe_state == "anim_out") {
        pipe_timer++;
        var _t = clamp(pipe_timer / max(1, pipe_duration), 0, 1);
        var _fc = sprite_get_number(sprite_index);
        if (_fc > 0) image_index = _t * (_fc - 1);
        image_speed = 0;

        if (_t >= 1) {
            if (pipe_state == "anim_in") {
                visible = false;
                if (pipe_type == 1) {
                    scr_pipe_go_room(id);
                } else {
                    scr_pipe_arrive_local(id);
                    pipe_duration = 60;
                    pipe_timer = 0;
                    var _cam = instance_find(oCamera, 0);
                    if (_cam != noone && variable_global_exists("pipe_cam_target_x")) {
                        global.pipe_camera_start_x = _cam.x;
                        global.pipe_camera_start_y = _cam.y;
                        global.pipe_camera_elapsed = -30;
                        global.pipe_camera_x = global.pipe_cam_target_x;
                        global.pipe_camera_y = global.pipe_cam_target_y;
                        global.pipe_camera_duration = pipe_duration;
                        global.pipe_camera_active = true;
                    }
                }
            } else {
                pipe_state = "none";
                pipe_cooldown = 12;
                visible = true;
                global.pipe_transition_busy = false;
                global.pipe_camera_active = false;
                scr_pipe_door_reset(id);
                sprite_index = scr_pipe_actor_sprite(id);
            }
        }
        return true;
    }

    // ── Room transition (waiting for circle transition) ──
    if (pipe_state == "room_transition") {
        visible = false;
        return true;
    }

    pipe_state = "none";
    visible = true;
    global.pipe_transition_busy = false;
    scr_pipe_door_reset(id);
    return false;
}
