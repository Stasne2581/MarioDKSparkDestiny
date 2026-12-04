var _type = scr_level_block_type(id);
var _prev_y = y;

if (!block_hit_active) {
    var _hitter = scr_block_find_hitter(id, 8, 10);

    if (_hitter != noone) {
        var _ground_pound = scr_block_hitter_ground_pound(_hitter);
        var _hit_from_below = scr_block_hitter_from_below(_hitter, id);
        var _shell_from_below = scr_block_shell_hits_from_below(_hitter, id, 8, 10);
        var _shell_hit = scr_block_hitter_is_shell(_hitter);

        if (_ground_pound || _hit_from_below || _shell_from_below || _shell_hit) {
            scr_level_block_trigger(id, _hitter, _ground_pound, _hit_from_below || _shell_from_below);
        }
    } else if (is_hit) {
        scr_level_block_trigger(id, noone, hit_from_ground_pound, false);
    }
}

if (block_hit_active) {
    if (!block_action_done) {
        scr_level_block_do_action(id);
        block_action_done = true;
    }

    if (_type == 0) {
        if (hit_from_ground_pound) {
            scr_level_block_break(id);
            exit;
        }

        if (sprite_index != spr_Brick_hit) {
            sprite_index = spr_Brick_hit;
            image_index = 0;
            image_speed = 0.8;
        }

        y = (anim_timer > 5) ? y_start - 4 : y_start;
        anim_timer--;

        if (image_index >= 3 || anim_timer <= 0) {
            scr_level_block_break(id);
            exit;
        }
    } else {
        var _rebound = 4;
        if (hit_from_ground_pound) {
            y = (anim_timer > 5) ? y_start + _rebound : y_start;
        } else {
            y = (anim_timer > 5) ? y_start - _rebound : y_start;
        }

        // Spawn mushroom ou leaf pendant le rebond
        if (anim_timer > 5 && !champi_spawned) {
            var _spawn_obj = noone;
            if (_type == 5 && variable_instance_exists(id, "has_mushroom") && has_mushroom) _spawn_obj = mushroom;
            else if (_type == 8 && variable_instance_exists(id, "has_leaf") && has_leaf)     _spawn_obj = leaf;
            if (_spawn_obj != noone) {
                var _spawn_spr = object_get_sprite(_spawn_obj);
                var _spx = x;
                var _spy = hit_from_ground_pound ? (y_start + 20) : (y_start - 20);
                if (_spawn_spr != -1) {
                    _spx = x - sprite_get_width(_spawn_spr) / 2;
                    _spy = hit_from_ground_pound ? (y_start - sprite_get_yoffset(sprite_index) + sprite_get_height(sprite_index) + 4) : (y_start - sprite_get_yoffset(sprite_index) - sprite_get_height(_spawn_spr) - 2);
                }
                instance_create_layer(_spx, _spy, "player", _spawn_obj);
                champi_spawned = true;
            }
        }

        anim_timer--;

        if (anim_timer <= 0) {
            y = y_start;
            block_hit_active = false;
            block_action_done = false;
            hit_from_ground_pound = false;
            is_hit = false;
            scr_level_block_apply_idle_sprite(id);
        }
    }
} else {
    y = y_start;
    is_hit = false;
    scr_level_block_apply_idle_sprite(id);
}

var _delta_y = y - _prev_y;
if (_delta_y != 0 && !hit_from_ground_pound) {
    var _mario = instance_place(x, y - 2, oPlayer);
    if (_mario != noone) _mario.y += _delta_y;

    var _dk = instance_place(x, y - 2, oDonkey_kong);
    if (_dk != noone) _dk.y += _delta_y;
}

scr_online_track_block_state(id);
