function scr_dk_punch_rect(_kind) {
    if (_kind == "up") {
        return [bbox_left, bbox_top - 32, bbox_right, bbox_top - 1];
    }

    if (_kind == "down") {
        return [bbox_left, y, bbox_right, y + 32];
    }

    if (going_left) {
        return [bbox_left - 32, bbox_top, bbox_left - 1, bbox_bottom];
    }

    return [bbox_right + 1, bbox_top, bbox_right + 32, bbox_bottom];
}

function scr_dk_punch_hit_enemies(_x1, _y1, _x2, _y2) {
    var enemy_list = ds_list_create();
    var enemy_count = collision_rectangle_list(_x1, _y1, _x2, _y2, oEnemyParent, false, true, enemy_list, false);

    for (var i = 0; i < enemy_count; i++) {
        var hit_enemy = enemy_list[| i];

        with (hit_enemy) {
            var already_dead = variable_instance_exists(id, "is_dead") && is_dead;
            if (!already_dead) {
                if (object_index == oShieldEnemy) {
                    shield_hit_by_dk = true;
                    shield_hit_actor = other;
                } else {
                    if (variable_instance_exists(id, "hp")) hp = 1;
                    if (variable_instance_exists(id, "is_dead")) is_dead = true;

                    if (object_index == obj_goomba) {
                        sprite_index = spr_goomba_dead;
                        image_speed = 0;
                        yspd = -5;
                        alarm[0] = 180;
                    } else {
                        alarm[0] = 60;
                    }

                    scr_enemy_combo_register(other);
                }
            }
        }
    }

    ds_list_destroy(enemy_list);
}

function scr_dk_punch_hit_blocks_of(_obj, _x1, _y1, _x2, _y2, _ground_pound) {
    var block_list = ds_list_create();
    var block_count = collision_rectangle_list(_x1, _y1, _x2, _y2, _obj, false, true, block_list, false);

    for (var i = 0; i < block_count; i++) {
        var block = block_list[| i];
        if (block == noone || !instance_exists(block)) continue;

        if (block.object_index == Brick_block_piece) {
            if (!block.is_hit && !block.got_hit) {
                block.is_hit = true;
                block.anim_timer = max(block.anim_timer, 6);
                block.hit_from_ground_pound = false;
            }
        } else if (block.object_index == Brick_block_piece_1) {
            if (!block.is_hit && block.hits < 5) {
                block.is_hit = true;
                block.anim_timer = max(block.anim_timer, 5);
                block.hit_from_ground_pound = false;
            }
        } else if (block.object_index == oQblock_piece) {
            if (!block.is_hit && !block.got_hit) {
                block.is_hit = true;
                block.anim_timer = max(block.anim_timer, 6);
                block.hit_from_ground_pound = false;
            }
        } else {
            scr_block_trigger(block, id, _ground_pound, false);
        }
    }

    ds_list_destroy(block_list);
}

function scr_dk_punch_signal_objects(_obj, _x1, _y1, _x2, _y2, _variable_name) {
    var object_list = ds_list_create();
    var object_count = collision_rectangle_list(_x1, _y1, _x2, _y2, _obj, false, true, object_list, false);

    for (var i = 0; i < object_count; i++) {
        var inst = object_list[| i];
        if (inst != noone && instance_exists(inst)) {
            variable_instance_set(inst, _variable_name, true);
        }
    }

    ds_list_destroy(object_list);
}

function scr_dk_punch_hit_coop_player(_kind, _x1, _y1, _x2, _y2) {
    if (!scr_multiplayer_active()) return;
    if (_kind != "up") return;

    var mario_hit = collision_rectangle(_x1, _y1, _x2, _y2, oPlayer, false, true);
    if (!scr_coop_actor_body_enabled(mario_hit)) return;

    var push_dir = sign(mario_hit.x - x);
    if (push_dir == 0) push_dir = going_left ? -1 : 1;

    if (variable_instance_exists(mario_hit, "air_attack_type")
        && (mario_hit.air_attack_type == "ground_pound" || mario_hit.air_attack_type == "dive")) {
        mario_hit.air_attack_type = "";
        mario_hit.is_air_attacking = false;
        mario_hit.is_diving = false;
        mario_hit.dive_initialized = false;
        mario_hit.ground_pound_draw_angle = 0;
        mario_hit.image_angle = 0;
        if (variable_global_exists("in_groundpound")) global.in_groundpound = false;
    }

    mario_hit.yspd = -6.4;
    mario_hit.wanted_yspd = -6.4;
    mario_hit.xspd += push_dir * 1.8;
    mario_hit.wanted_xspd = mario_hit.xspd;
    mario_hit.on_ground = false;
    mario_hit.canJump = 0;
    mario_hit.jump_timer = 0;

    coop_squash_duration = 10;
    coop_squash_timer = coop_squash_duration;
    scr_coop_play_player_contact_sound();
}

function scr_dk_punch_apply_hit(_kind) {
    var rect = scr_dk_punch_rect(_kind);
    var x1 = min(rect[0], rect[2]);
    var y1 = min(rect[1], rect[3]);
    var x2 = max(rect[0], rect[2]);
    var y2 = max(rect[1], rect[3]);
    var ground_pound_hit = _kind == "down";

    scr_dk_punch_hit_enemies(x1, y1, x2, y2);
    scr_dk_punch_hit_blocks_of(Brick_block_vrai, x1, y1, x2, y2, ground_pound_hit);
    scr_dk_punch_hit_blocks_of(Brick_block_piece, x1, y1, x2, y2, false);
    scr_dk_punch_hit_blocks_of(Brick_block_piece_1, x1, y1, x2, y2, false);
    scr_dk_punch_hit_blocks_of(oLevelBlock, x1, y1, x2, y2, ground_pound_hit);
    scr_dk_punch_hit_blocks_of(oQblock, x1, y1, x2, y2, ground_pound_hit);
    scr_dk_punch_hit_blocks_of(oQblock_piece, x1, y1, x2, y2, false);

    if (_kind == "down") {
        scr_dk_punch_signal_objects(oDKWeightButton, x1, y1, x2, y2, "dk_weight_hit_requested");
    }

    scr_dk_punch_signal_objects(oOnOffSwitch, x1, y1, x2, y2, "onoff_hit_requested");

    var crate_list = ds_list_create();
    var crate_count = collision_rectangle_list(x1, y1, x2, y2, oCrate, false, true, crate_list, false);
    for (var i = 0; i < crate_count; i++) {
        var crate = crate_list[| i];
        if (crate != noone && instance_exists(crate)) crate.crate_destroyed = true;
    }
    ds_list_destroy(crate_list);

    scr_dk_punch_hit_coop_player(_kind, x1, y1, x2, y2);
}

function scr_dk_punch_sprite(_kind) {
    if (_kind == "up") return going_left ? spr_dk_punch_up_l : spr_dk_punch_up;
    if (_kind == "down") return going_left ? spr_dk_punch_down_l : spr_dk_punch_down;
    return going_left ? spr_dk_punch_l : spr_dk_punch;
}

function scr_dk_punch() {
    if (!variable_instance_exists(id, "is_punching")) is_punching = false;
    if (!variable_instance_exists(id, "dk_punch_timer")) dk_punch_timer = 0;
    if (!variable_instance_exists(id, "dk_punch_cooldown")) dk_punch_cooldown = 0;
    if (!variable_instance_exists(id, "dk_punch_hit_done")) dk_punch_hit_done = false;
    if (!variable_instance_exists(id, "dk_punch_type")) dk_punch_type = "front";
    if (!variable_instance_exists(id, "dk_punch_hit_frame")) dk_punch_hit_frame = 0;

    if (dk_punch_cooldown > 0) dk_punch_cooldown--;

    var action_pressed = variable_global_exists("key_dk_punch_pressed") && global.key_dk_punch_pressed;
    var up_held = variable_global_exists("key_up") && global.key_up;
    var crouch_held = (variable_global_exists("key_crouch_held") && global.key_crouch_held)
        || (variable_global_exists("key_down") && global.key_down);

    if (moveDir != 0) {
        going_left = (moveDir < 0);
    }

    var requested_type = "front";
    if (up_held) {
        requested_type = "up";
    } else if (crouch_held) {
        requested_type = "down";
    }

    var wants_punch = up_held || crouch_held || moveDir == 0;
    var can_start_punch = dk_is_controlled
        && action_pressed
        && wants_punch
        && on_ground
        && !in_barrel
        && !is_rolling
        && !is_punching
        && dk_punch_cooldown <= 0;

    if (can_start_punch) {
        is_punching = true;
        dk_punch_type = requested_type;
        dk_punch_timer = 40;
        dk_punch_cooldown = 16;
        dk_punch_hit_done = false;
        xspd = 0;
        yspd = 0;

        sprite_index = scr_dk_punch_sprite(dk_punch_type);
        image_index = 0;
        image_speed = 0.42;
        dk_punch_hit_frame = max(0, floor(sprite_get_number(sprite_index) * 0.45));
    }

    if (!is_punching) return false;

    xspd = 0;
    moveDir = 0;
    is_rolling = false;
    roll_speed = 0;

    var punch_sprite = scr_dk_punch_sprite(dk_punch_type);
    if (sprite_index != punch_sprite) {
        sprite_index = punch_sprite;
        image_index = min(image_index, sprite_get_number(sprite_index) - 1);
    }

    if (!dk_punch_hit_done && floor(image_index) >= dk_punch_hit_frame) {
        scr_dk_punch_apply_hit(dk_punch_type);
        dk_punch_hit_done = true;
    }

    dk_punch_timer--;
    if (dk_punch_timer <= 0 || image_index >= sprite_get_number(sprite_index) - 1) {
        is_punching = false;
        dk_punch_hit_done = false;
        image_speed = 0;
        sprite_index = going_left ? dk_idle_l : dk_idle;
        image_index = 0;
    }

    return is_punching;
}
