var _nx = x;
var _ny = y;

if (!variable_global_exists("dialogue_cooldown")) global.dialogue_cooldown = 0;
if (global.dialogue_cooldown > 0) global.dialogue_cooldown--;

var _zone = instance_position(x, y, oToad_walk_zone);
if (_zone == noone) {
    _zone = instance_nearest(x, y, oToad_walk_zone);
}

if (scr_dialogue_is_active()) {
    if (in_dialogue) {
        image_speed = 0;
        image_index = 0;
        var _player = instance_nearest(x, y, oPlayer_world);
        if (_player != noone) {
            facing = (_player.x >= x) ? 1 : -1;
            image_xscale = 0.9 * facing;
        }
        exit;
    }
}

if (can_talk && !in_dialogue) {
    var _menu_active = (variable_global_exists("world_map_paused") && global.world_map_paused)
        || (variable_global_exists("start_menu_active") && global.start_menu_active)
        || (variable_global_exists("level_entry_menu_active") && global.level_entry_menu_active)
        || (variable_global_exists("map_view_active") && global.map_view_active);
    if (!_menu_active) {
        var _player = instance_nearest(x, y, oPlayer_world);
        if (_player != noone && point_distance(x, y, _player.x, _player.y) < 30) {
            if (scr_bind_select_pressed()) {
                if (scr_dialogue_start(id)) {
                    in_dialogue = true;
                    wander_state = "idle";
                    wander_timer = 0;
                    image_speed = 0;
                    image_index = 0;
                    exit;
                }
            }
        }
    }
}

switch (wander_state) {
    case "idle":
        image_speed = 0;
        image_index = 0;
        wander_timer++;
        if (wander_timer >= wander_idle_time) {
            wander_timer = 0;
            var _r = irandom(99);
            if (_r < 25) {
                wander_idle_time = irandom_range(20, 120);
            } else {
                wander_state = "walk";
                wander_dir = irandom_range(1, 4);
                wander_walk_time = irandom_range(20, 180);
                wander_change_timer = irandom_range(15, 40);
            }
        }
        break;

    case "walk":
        image_speed = 0.2;
        wander_timer++;
        _nx = x + moveSpd * ((wander_dir == 1) - (wander_dir == 3));
        _ny = y + moveSpd * ((wander_dir == 4) - (wander_dir == 2));

        if (wander_dir == 1) facing = 1;
        if (wander_dir == 3) facing = -1;
        image_xscale = 0.9 * facing;

        wander_change_timer--;
        if (wander_change_timer <= 0 && irandom(100) < 50) {
            var _opp = 0;
            if (wander_dir == 1) _opp = 3;
            else if (wander_dir == 3) _opp = 1;
            else if (wander_dir == 2) _opp = 4;
            else if (wander_dir == 4) _opp = 2;
            var _new_dir = irandom_range(1, 4);
            while (_new_dir == _opp) {
                _new_dir = irandom_range(1, 4);
            }
            wander_dir = _new_dir;
            wander_change_timer = irandom_range(15, 40);
        }

        if (wander_timer >= wander_walk_time) {
            wander_timer = 0;
            wander_state = "idle";
            wander_idle_time = irandom_range(30, 120);
        }
        break;
}

if (_zone != noone) {
    if (_nx < _zone.bbox_left || _nx > _zone.bbox_right
        || _ny < _zone.bbox_top || _ny > _zone.bbox_bottom) {
        _nx = x;
        _ny = y;
        if (wander_state == "walk") {
            wander_state = "idle";
            wander_timer = 0;
            wander_idle_time = irandom_range(30, 90);
        }
    }
}

var _try_x = _nx;
var _try_y = _ny;
var _hit_wall = place_meeting(_try_x, _try_y, oWall);
if (global.collisions_layer == 1) _hit_wall = _hit_wall || place_meeting(_try_x, _try_y, oWall_event_world1);
else if (global.collisions_layer == 2) _hit_wall = _hit_wall || place_meeting(_try_x, _try_y, oWall_2);

if (!_hit_wall) {
    var _edge_floor = instance_position(_try_x, _try_y, floor_height);
    var _found_valid_floor = false;

    if (_edge_floor != noone && _edge_floor.object_index != oPlat_3d
        && variable_instance_exists(_edge_floor, "height_ground_z")
        && scr_world_floor_active_for_z(_edge_floor, z)) {
        var _target_ground_z = _edge_floor.height_ground_z + floor_to_player_z;
        if (_target_ground_z >= ground_z - floor_height_step_margin) {
            _found_valid_floor = true;
        }
    }

    if (!_found_valid_floor && floor_height_step_ready) {
        _hit_wall = true;
    }
}

if (_hit_wall) {
    if (wander_state == "walk") {
        wander_state = "idle";
        wander_timer = 0;
        wander_idle_time = irandom_range(30, 90);
    }
} else {
    x = _try_x;
    y = _try_y;
}

var _floor_list = ds_list_create();
var _floor_count = collision_rectangle_list(
    bbox_left, bbox_top, bbox_right, bbox_bottom,
    floor_height, false, true, _floor_list, false
);

var _best_floor = noone;
var _best_ground_z = 1000000000;

for (var _i = 0; _i < _floor_count; _i++) {
    var _floor = _floor_list[| _i];
    if (_floor == noone) continue;
    if (_floor.object_index == oPlat_3d) continue;
    if (!variable_instance_exists(_floor, "height_ground_z")) continue;
    if (!scr_world_floor_active_for_z(_floor, z)) continue;

    var _candidate_ground_z = _floor.height_ground_z + floor_to_player_z;

    if (!floor_height_step_ready) {
        if (_candidate_ground_z >= ground_z - floor_height_step_margin) {
            _best_floor = _floor;
            _best_ground_z = _candidate_ground_z;
        }
        continue;
    }

    var _candidate_is_lower = _candidate_ground_z < ground_z - floor_height_step_margin;
    var _can_reach = !_candidate_is_lower || z <= _candidate_ground_z + floor_height_step_margin;

    if (_can_reach && _candidate_ground_z < _best_ground_z) {
        _best_floor = _floor;
        _best_ground_z = _candidate_ground_z;
    }
}

ds_list_destroy(_floor_list);

if (_best_floor != noone) {
    ground_z = _best_ground_z;
    floor_height_step_ready = true;
}

if (_zone != noone && variable_instance_exists(_zone, "zone_z")) {
    var _zone_ground_z = _zone.zone_z + floor_to_player_z;
    if (_zone_ground_z > ground_z) {
        ground_z = _zone_ground_z;
    }
}

z = ground_z;
