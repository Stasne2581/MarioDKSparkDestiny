function scr_animation() {
    if (!variable_instance_exists(id, "anim_going_left")) anim_going_left = going_left;
    if (!variable_instance_exists(id, "wall_jump_anim_dir")) wall_jump_anim_dir = false;
    if (!variable_instance_exists(id, "_prev_going_left_air")) _prev_going_left_air = going_left;
    if (!variable_instance_exists(id, "_air_dir_changed")) _air_dir_changed = false;

    // ─── Direction animation ───
    var _is_wall_jump_anim = variable_instance_exists(id, "wall_jump_anim_timer") && wall_jump_anim_timer > 0;

    // ─── Air direction change detection ───
    if (!on_ground) {
        _air_dir_changed = (going_left != _prev_going_left_air);
    } else {
        _air_dir_changed = false;
    }
    _prev_going_left_air = going_left;

    if (_is_wall_jump_anim) {
        // Durant le wall jump, on garde la direction du push
    } else if (on_ground) {
        anim_going_left = going_left;
    }

    var _anim_left;
    if (_is_wall_jump_anim) {
        _anim_left = wall_jump_anim_dir;
    } else if (!on_ground) {
        // En l'air, le sprite suit la direction de movement
        _anim_left = going_left;
    } else {
        _anim_left = anim_going_left;
    }

    // ─── DÉTECTION DÉGÂTS ───
    if (hp < hp_old && !is_taking_damage) {
        is_taking_damage = true;
        damage_timer = max(1, round(room_speed * 0.35));
        sprite_index = mario_damage;
        image_index = 0;
        image_speed = 0.4;
    }

    if (is_taking_damage) {
        sprite_index = mario_damage;
        if (damage_timer > 0) {
            damage_timer--;
            image_speed = 0.4;
        } else {
            is_taking_damage = false;
            image_speed = 0;
        }
        hp_old = hp;
        exit;
    }

    hp_old = hp;

    // ─── HAMMER ───
    if (is_hammer_attacking) {
        exit;
    }

    // ─── CLIMBING ───
    if (is_climbing) {
        if (sprite_index != mario_climb) {
            sprite_index = mario_climb;
            image_index = 0;
        }
        image_speed = (variable_instance_exists(id, "climb_moving") && climb_moving) ? 0.5 : 0;
        exit;
    }

    // ─── WALL SLIDE ───
    if (!on_ground && is_wall_sliding) {
        var _ws_left  = place_meeting(x - 1, y, oWall) || place_meeting(x - 1, y, Brick_block) || place_meeting(x - 1, y, oQblock);
        var _ws_right = place_meeting(x + 1, y, oWall) || place_meeting(x + 1, y, Brick_block) || place_meeting(x + 1, y, oQblock);

        // Annuler le wall_jump_anim si on slide
        if (wall_jump_anim_timer > 0) {
            wall_jump_anim_timer = 0;
            wj_jump_state = "";
            wj_jump_freeze_timer = 0;
            wj_jump_freeze_done = false;
        }

        going_left = _ws_left;
        sprite_index = _ws_left ? mario_walljump_l : mario_walljump;
        image_index = 0;
        image_speed = 0;
        jump_state = "wall_slide";
        exit;
    }

    // ─── WALL JUMP ANIM (même logique que saut normal, dans la direction du push) ───
    if (!variable_instance_exists(id, "wall_jump_anim_timer")) wall_jump_anim_timer = 0;
    if (!variable_instance_exists(id, "wj_jump_state")) wj_jump_state = "";
    if (!variable_instance_exists(id, "wj_jump_freeze_timer")) wj_jump_freeze_timer = 0;
    if (!variable_instance_exists(id, "wj_jump_freeze_done")) wj_jump_freeze_done = false;
    if (wall_jump_anim_timer > 0) {
        if (on_ground) {
            wall_jump_anim_timer = 0;
            wj_jump_state = "";
            wj_jump_freeze_timer = 0;
            wj_jump_freeze_done = false;
            dive_wall_jump_used = false;
        } else {
            var _wj_sprite_a = _anim_left ? mario_jump1_l : mario_jump1;
            var _wj_sprite_b = _anim_left ? mario_jump2_l : mario_jump2;
            var _wj_fall_sprite = _anim_left ? mario_jump_fall_l : mario_jump_fall;

            if (yspd < 0) {
                if (wj_jump_state != "wj_a" && wj_jump_state != "wj_b") {
                    wj_jump_state = "wj_a";
                    sprite_index = _wj_sprite_a;
                    image_index = 0;
                    image_speed = 0.5;
                    wj_jump_freeze_timer = 0;
                    wj_jump_freeze_done = false;
                }
                if (wj_jump_state == "wj_a" && floor(image_index) >= 2 && !wj_jump_freeze_done) {
                    image_index = 2;
                    image_speed = 0;
                    wj_jump_freeze_timer++;
                    if (wj_jump_freeze_timer >= room_speed * 0.3) {
                        wj_jump_freeze_done = true;
                        wj_jump_state = "wj_b";
                        sprite_index = _wj_sprite_b;
                        image_index = 0;
                        image_speed = 0;
                    }
                }
            } else if (yspd > 0) {
                if (wj_jump_state != "wj_fall") {
                    wj_jump_state = "wj_fall";
                    sprite_index = _wj_fall_sprite;
                    image_index = 0;
                    image_speed = 0.7;
                }
                if (wj_jump_state == "wj_fall" && floor(image_index) >= 3) {
                    image_index = 3;
                    image_speed = 0;
                }
            }
            wall_jump_anim_timer--;
            exit;
        }
    }

    // ─── BRAKING ───
    if (is_braking) {
        sprite_index = _anim_left ? mario_skid_l : mario_skid;
        exit;
    }

    // ─── DIVE GROUND SLIDE ───
    if (dive_ground_slide) {
        sprite_index = _anim_left ? mario_roll_l : mario_roll;
        image_speed = 0;
        image_index = 0;
        exit;
    }

    // ─── DIVE (air) ───
    if (is_diving) {
        sprite_index = _anim_left ? dive_l : dive;
        exit;
    }

    // ─── GROUND POUND (air) ───
    if (air_attack_type == "ground_pound") {
        sprite_index = _anim_left ? mario_groundpound_l : mario_groundpound;
        image_index = 0;
        image_speed = 0;
        exit;
    }

    // ─── ROLLING AFTER BARREL ───
    if (rolling_after_barrel) {
        if (sprite_index != mario_roll && sprite_index != mario_roll_l) {
            sprite_index = _anim_left ? mario_roll_l : mario_roll;
            image_index = 0;
            image_speed = 0.5;
        }
        if (on_ground) {
            scr_barrel_finish_landing();
        }
        exit;
    }

    // ─── GROUND POUND LANDING ───
    if (ground_pound_landing) {
        sprite_index = _anim_left ? mario_groundpound_l : mario_groundpound;
        image_index = 2;
        image_speed = 0;
        exit;
    }

    // ─── SKID ───
    if (is_skidding) {
        sprite_index = _anim_left ? mario_skid_l : mario_skid;
        image_speed = 0.2;
    }

    // ─── CROUCH SLIDE / SLOPE SLIDE ───
    var _slope_ground_grace = variable_instance_exists(id, "slope_support_timer")
        && slope_support_timer > 0
        && yspd >= -0.05
        && abs(yspd) < 1.25;

    var _slide_anim_grace = variable_instance_exists(id, "slope_slide_anim_timer") && slope_slide_anim_timer > 0;
    var _slide_speed_abs = variable_instance_exists(id, "xspd") ? abs(xspd) : 0;
    var _dive_slide_pose = variable_instance_exists(id, "dive_ground_slide") && dive_ground_slide && _slide_speed_abs > 0.18;
    var _real_crouch_slide = !crouch_anim_playing
        && _slide_speed_abs > 0.35
        && ((variable_instance_exists(id, "is_slope_sliding") && is_slope_sliding)
        || (variable_instance_exists(id, "is_crouch_sliding") && is_crouch_sliding)
        || (_slide_anim_grace && !is_crouching));
    var _is_slide_pose = (on_ground || _slope_ground_grace || _slide_anim_grace)
        && (_dive_slide_pose || _real_crouch_slide);

    if (_is_slide_pose && !dive_ground_slide) {
        sprite_index = _anim_left ? mario_slide_l : mario_slide;
        image_index = 0;
        image_speed = 0;
        jump_state = "idle";
        exit;
    }

    // ─── CROUCH ───
    if (is_crouching && (on_ground || _slope_ground_grace)) {
        jump_state = "idle";
        if (crouch_anim_playing) {
            var _crouch_anim_sprite = _anim_left ? mario_crouch_animation_l : mario_crouch_animation;
            if (sprite_index != _crouch_anim_sprite) {
                sprite_index = _crouch_anim_sprite;
                image_index = 0;
            }
            image_speed = 0.9;
        } else {
            sprite_index = _anim_left ? mario_crouch_l : mario_crouch;
            image_index = 0;
            image_speed = 0;
        }
        exit;
    }

    // ─── EAU / NAGE ───
    if (!in_water && !water_full && !water_surface) {
        swim_anim_playing = false;
    }

    if (in_water || water_full || water_surface) {
        var swim_sprite = _anim_left ? mario_swim_l : mario_swim;
        jump_state = "idle";
        if (global.key_jump_pressed) {
            swim_anim_playing = true;
            sprite_index = swim_sprite;
            image_index = 0;
            image_speed = swim_anim_speed;
        } else if (swim_anim_playing) {
            if (sprite_index != swim_sprite) {
                sprite_index = swim_sprite;
                image_index = 0;
            }
            image_speed = swim_anim_speed;
            if (image_index >= image_number - 1) {
                image_index = image_number - 1;
                image_speed = 0;
                swim_anim_playing = false;
            }
        } else {
            sprite_index = swim_sprite;
            image_index = 0;
            image_speed = 0;
        }
        exit;
    }

    // ─── AU SOL ───
    if (on_ground || _slope_ground_grace) {
        jump_state = "idle";
        var spd = abs(xspd);

        if (spd < 0.1) {
            sprite_index = _anim_left ? mario_idle_l : mario_idle;
            image_speed = 0.2;
        } else if (mario_is_sprinting) {
            sprite_index = _anim_left ? mario_sprint_l : mario_sprint;
            image_speed = 1;
        } else {
            sprite_index = _anim_left ? mario_walk_l : mario_walk;
            if (spd < 1.01) image_speed = 1.7;
            else image_speed = clamp(lerp(1.7, 7, (spd - 1.71) / (7 - 1.71)), 1.7, 7);
        }
    }
    // ─── EN L'AIR ───
    else {
        if (variable_instance_exists(id, "slide_boost_jump") && slide_boost_jump) {
            sprite_index = _anim_left ? mario_roll_l : mario_roll;
            image_speed = 0;
            image_index = 0;
            exit;
        }

        if (!variable_instance_exists(id, "block_hit_anim_timer")) block_hit_anim_timer = 0;
        if (block_hit_anim_timer > 0) block_hit_anim_timer--;

        if (block_hit_anim_timer > 0) {
            sprite_index = _anim_left ? mario_jump_hit_l : mario_jump_hit;
            image_index = 0;
            image_speed = 0;
            exit;
        }

        var _sprinting = variable_instance_exists(id, "mario_is_sprinting") && mario_is_sprinting;

        var _jump_sprite_a = _sprinting
            ? (_anim_left ? mario_jump_sprint1_l : mario_jump_sprint1)
            : (_anim_left ? mario_jump1_l : mario_jump1);
        var _jump_sprite_b = _sprinting
            ? (_anim_left ? mario_jump_sprint2_l : mario_jump_sprint2)
            : (_anim_left ? mario_jump2_l : mario_jump2);
        var _fall_sprite = _sprinting
            ? (_anim_left ? mario_jump_sprint_fall_l : mario_jump_sprint_fall)
            : (_anim_left ? mario_jump_fall_l : mario_jump_fall);
        var _state_a = _sprinting ? "jump_sprint1" : "jump_start";
        var _state_b = _sprinting ? "jump_sprint2" : "jump_hold";
        var _state_fall = _sprinting ? "fall_sprint" : "fall";

        if (yspd < 0) {
            // ── MONTÉE: jump1 puis jump2 ──
            if (jump_state != _state_a && jump_state != _state_b) {
                jump_state = _state_a;
                sprite_index = _jump_sprite_a;
                image_index = 0;
                image_speed = 0.5;
                jump_freeze_timer = 0;
                jump_freeze_done = false;
            }
            else if (_air_dir_changed) {
                // Changement de direction: on garde la même frame, on change juste le sprite
                sprite_index = (jump_state == _state_a) ? _jump_sprite_a : _jump_sprite_b;
            }
            // Freeze à frame 2 puis transition vers jump2
            if (jump_state == _state_a && floor(image_index) >= 2 && !jump_freeze_done) {
                image_index = 2;
                image_speed = 0;
                jump_freeze_timer++;
                if (jump_freeze_timer >= room_speed * 0.3) {
                    jump_freeze_done = true;
                    jump_state = _state_b;
                    sprite_index = _jump_sprite_b;
                    image_index = 0;
                    image_speed = 0;
                }
            }
        }
        else if (yspd > 0) {
            // ── CHUTE: jump_fall, hold dernière frame ──
            if (jump_state != _state_fall) {
                jump_state = _state_fall;
                sprite_index = _fall_sprite;
                image_index = 0;
                image_speed = 0.7;
            }
            else if (_air_dir_changed) {
                sprite_index = _fall_sprite;
            }
            if (jump_state == _state_fall && floor(image_index) >= 3) {
                image_index = 3;
                image_speed = 0;
            }
        }
    }
}
