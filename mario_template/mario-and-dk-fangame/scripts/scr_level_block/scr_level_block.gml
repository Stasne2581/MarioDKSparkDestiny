function scr_level_block_type(_block) {
    if (_block == noone || !instance_exists(_block)) return 0;
    if (!variable_instance_exists(_block, "block_type")) return 0;

    return clamp(round(_block.block_type), 0, 9);
}

function scr_level_block_is_spent(_block) {
    if (_block == noone || !instance_exists(_block)) return true;

    var _type = scr_level_block_type(_block);
    if (_type == 2 || _type == 9) {
        var _max_hits = variable_instance_exists(_block, "multi_coin_hits") ? max(1, round(_block.multi_coin_hits)) : 5;
        return variable_instance_exists(_block, "block_hits") && _block.block_hits >= _max_hits;
    }

    return variable_instance_exists(_block, "got_hit") && _block.got_hit;
}

function scr_level_block_apply_idle_sprite(_block) {
    if (_block == noone || !instance_exists(_block)) return;

    var _type = scr_level_block_type(_block);
    var _spent = scr_level_block_is_spent(_block);

    if (_spent && _type != 0) {
        _block.sprite_index = Q_block_dead;
        _block.image_index = 0;
        _block.image_speed = 0;
        return;
    }

    switch (_type) {
        case 3:
        case 4:
        case 5:
        case 6:
        case 8:
            _block.sprite_index = Q_block;
            _block.image_speed = 0.8;
            break;

        case 7:
            _block.sprite_index = inv_block;
            _block.image_index = 1;
            _block.image_speed = 0;
            break;

        default:
            _block.sprite_index = spr_Brick_no_hit;
            _block.image_index = 0;
            _block.image_speed = 0;
            break;
    }
}

function scr_level_block_spawn_coin(_block) {
    if (_block == noone || !instance_exists(_block)) return;

    instance_create_layer(_block.x, _block.y - 10, "obj", fake_coin_on_q_block);
    if (!variable_global_exists("coins")) global.coins = 0;
    global.coins += 1;
    audio_play_sound(coin_sound, 2, false);
}

function scr_level_block_break(_block) {
    if (_block == noone || !instance_exists(_block)) return;

    var _burst_x = _block.x - sprite_get_xoffset(spr_Brick_no_hit);
    var _burst_y = _block.y - sprite_get_yoffset(spr_Brick_no_hit);
    var _ps;
    if (_block.layer != -1 && layer_exists(_block.layer)) {
        _ps = part_system_create_layer(_block.layer, false);
    } else {
        _ps = part_system_create();
        part_system_depth(_ps, _block.depth);
    }
    part_particles_burst(_ps, _burst_x, _burst_y, brick_tombe);
    audio_play_sound(snd_break, 1, false);
    scr_online_send_block_state(_block, true);

    with (_block) {
        instance_destroy();
    }
}

function scr_level_block_do_action(_block) {
    if (_block == noone || !instance_exists(_block)) return false;

    var _type = scr_level_block_type(_block);
    var _max_hits = variable_instance_exists(_block, "multi_coin_hits") ? max(1, round(_block.multi_coin_hits)) : 5;

    switch (_type) {
        case 0:
            _block.block_breaking = true;
            _block.sprite_index = spr_Brick_hit;
            _block.image_index = 0;
            _block.image_speed = 0.8;
            if (variable_instance_exists(_block, "coin") && _block.coin) {
                scr_level_block_spawn_coin(_block);
            }
            return true;

        case 1:
            if (!_block.got_hit) {
                scr_level_block_spawn_coin(_block);
                _block.got_hit = true;
            }
            break;

        case 2:
            if (_block.block_hits < _max_hits) {
                _block.block_hits += 1;
                scr_level_block_spawn_coin(_block);
                if (_block.block_hits >= _max_hits) {
                    _block.got_hit = true;
                    _block.sprite_index = Q_block_dead;
                    _block.image_index = 0;
                    _block.image_speed = 0;
                } else {
                    _block.sprite_index = spr_Brick_no_hit;
                    _block.image_index = 0;
                    _block.image_speed = 0;
                }
            }
            return true;

        case 3:
            if (!_block.got_hit) {
                audio_play_sound(q_block_opening, 1, false);
                _block.got_hit = true;
            }
            break;

        case 4:
            if (!_block.got_hit) {
                audio_play_sound(q_block_opening, 1, false);
                scr_level_block_spawn_coin(_block);
                _block.got_hit = true;
            }
            break;

        case 5:
            if (!_block.got_hit) {
                audio_play_sound(q_block_opening, 1, false);
                _block.got_hit = true;
            }
            break;

        case 6:
            if (!_block.got_hit) {
                audio_play_sound(q_block_opening, 1, false);
                var _vine_y = _block.hit_from_ground_pound ? (_block.y_start + 16) : _block.y_start;
                _block.vine_instance = instance_create_layer(_block.x + 8, _vine_y, "obj", oVine);
                _block.got_hit = true;
            }
            break;

        case 7:
            if (!_block.got_hit) {
                audio_play_sound(q_block_opening, 1, false);
                scr_level_block_spawn_coin(_block);
                _block.got_hit = true;
            }
            break;

        case 8:
            if (!_block.got_hit) {
                audio_play_sound(q_block_opening, 1, false);
                _block.got_hit = true;
            }
            break;

        case 9: // brique multi-pièces
            if (_block.block_hits < _max_hits) {
                _block.block_hits += 1;
                scr_level_block_spawn_coin(_block);
                if (_block.block_hits >= _max_hits) {
                    _block.got_hit = true;
                    _block.sprite_index = Q_block_dead;
                    _block.image_index = 0;
                    _block.image_speed = 0;
                }
            }
            return true;
    }

    _block.sprite_index = Q_block_dead;
    _block.image_index = 0;
    _block.image_speed = 0;
    return true;
}

function scr_level_block_trigger(_block, _hitter = noone, _ground_pound = false, _stop_y = false) {
    if (_block == noone || !instance_exists(_block)) return false;
    if (scr_level_block_is_spent(_block) && scr_level_block_type(_block) != 0) return false;
    if (variable_instance_exists(_block, "block_hit_active") && _block.block_hit_active) return false;

    _block.is_hit = true;
    _block.hit_from_ground_pound = _ground_pound;
    _block.block_hit_active = true;
    _block.block_action_done = false;
    _block.anim_timer = max(variable_instance_exists(_block, "anim_timer") ? _block.anim_timer : 0, 10);

    if (_stop_y) {
        scr_block_stop_hitter_y(_hitter);
    }

    return true;
}
