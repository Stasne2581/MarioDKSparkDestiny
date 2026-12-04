function scr_leaf_power_ensure_globals()
{
    if (!variable_global_exists("leaf_power_active")) global.leaf_power_active = false;
    if (!variable_global_exists("p_meter_max")) global.p_meter_max = 7;
    if (!variable_global_exists("p_meter_value")) global.p_meter_value = 0;
    if (!variable_global_exists("p_meter_ready")) global.p_meter_ready = false;
    if (!variable_global_exists("p_meter_flash_timer")) global.p_meter_flash_timer = 0;
    if (!variable_global_exists("p_meter_charge_seconds")) global.p_meter_charge_seconds = 1.2;
    if (!variable_global_exists("p_meter_decay_seconds")) global.p_meter_decay_seconds = 1.1;
    if (!variable_global_exists("p_meter_flight_seconds")) global.p_meter_flight_seconds = 5;
    if (!variable_global_exists("leaf_glide_gravity_scale")) global.leaf_glide_gravity_scale = 0.18;
    if (!variable_global_exists("leaf_glide_max_fall_speed")) global.leaf_glide_max_fall_speed = 0.85;
    if (!variable_global_exists("leaf_flight_gravity_scale")) global.leaf_flight_gravity_scale = 0.22;
    if (!variable_global_exists("leaf_flight_max_fall_speed")) global.leaf_flight_max_fall_speed = 1.0;
    if (!variable_global_exists("leaf_flight_flap_cooldown_seconds")) global.leaf_flight_flap_cooldown_seconds = 0.16;
}

function scr_leaf_power_cache_pair(_base_name, _leaf_name)
{
    var _base_sprite = asset_get_index(_base_name);
    var _leaf_sprite = asset_get_index(_leaf_name);

    if (_base_sprite == -1 || _leaf_sprite == -1) {
        return;
    }

    ds_map_set(global.__leaf_base_to_leaf_map, _base_sprite, _leaf_sprite);
    ds_map_set(global.__leaf_leaf_to_base_map, _leaf_sprite, _base_sprite);
}

function scr_leaf_power_ensure_sprite_cache()
{
    var _cache_ready = variable_global_exists("__leaf_sprite_cache_ready")
        && global.__leaf_sprite_cache_ready
        && variable_global_exists("__leaf_base_to_leaf_map")
        && variable_global_exists("__leaf_leaf_to_base_map")
        && ds_exists(global.__leaf_base_to_leaf_map, ds_type_map)
        && ds_exists(global.__leaf_leaf_to_base_map, ds_type_map);

    if (_cache_ready) {
        return;
    }

    if (variable_global_exists("__leaf_base_to_leaf_map") && ds_exists(global.__leaf_base_to_leaf_map, ds_type_map)) {
        ds_map_destroy(global.__leaf_base_to_leaf_map);
    }

    if (variable_global_exists("__leaf_leaf_to_base_map") && ds_exists(global.__leaf_leaf_to_base_map, ds_type_map)) {
        ds_map_destroy(global.__leaf_leaf_to_base_map);
    }

    global.__leaf_base_to_leaf_map = ds_map_create();
    global.__leaf_leaf_to_base_map = ds_map_create();

    scr_leaf_power_cache_pair("dive", "dive_leaf");
    scr_leaf_power_cache_pair("dive_l", "dive_l_leaf");
    scr_leaf_power_cache_pair("mario_climb", "mario_climb_leaf");
    scr_leaf_power_cache_pair("mario_crouch", "mario_crouch_leaf");
    scr_leaf_power_cache_pair("mario_crouch_animation", "mario_crouch_animation_leaf");
    scr_leaf_power_cache_pair("mario_crouch_animation_l", "mario_crouch_animation_l_leaf");
    scr_leaf_power_cache_pair("mario_crouch_l", "mario_crouch_l_leaf");
    scr_leaf_power_cache_pair("mario_damage", "mario_damage_leaf");
    scr_leaf_power_cache_pair("mario_death", "mario_death_leaf");
    scr_leaf_power_cache_pair("mario_groundpound", "mario_groundpound_leaf");
    scr_leaf_power_cache_pair("mario_groundpound_l", "mario_groundpound_l_leaf");
    scr_leaf_power_cache_pair("mario_idle", "mario_idle_leaf");
    scr_leaf_power_cache_pair("mario_idle_l", "mario_idle_l_leaf");
    scr_leaf_power_cache_pair("mario_idle_l_world", "mario_idle_l_world_leaf");
    scr_leaf_power_cache_pair("mario_idle_world", "mario_idle_world_leaf");
    scr_leaf_power_cache_pair("mario_jump1", "mario_jump1_leaf");
    scr_leaf_power_cache_pair("mario_jump1_l", "mario_jump1_l_leaf");
    scr_leaf_power_cache_pair("mario_jump1_l_world", "mario_jump1_l_world_leaf");
    scr_leaf_power_cache_pair("mario_jump1_world", "mario_jump1_world_leaf");
    scr_leaf_power_cache_pair("mario_jump2", "mario_jump2_leaf");
    scr_leaf_power_cache_pair("mario_jump2_l", "mario_jump2_l_leaf");
    scr_leaf_power_cache_pair("mario_roll", "mario_roll_leaf");
    scr_leaf_power_cache_pair("mario_run", "mario_run_leaf");
    scr_leaf_power_cache_pair("mario_run_l", "mario_run_l_leaf");
    scr_leaf_power_cache_pair("mario_skid", "mario_skid_leaf");
    scr_leaf_power_cache_pair("mario_skid_l", "mario_skid_l_leaf");
    scr_leaf_power_cache_pair("mario_sprint", "mario_sprint_leaf");
    scr_leaf_power_cache_pair("mario_sprint_l", "mario_sprint_l_leaf");
    scr_leaf_power_cache_pair("mario_sprint_l_world", "mario_sprint_l_world_leaf");
    scr_leaf_power_cache_pair("mario_sprint_world", "mario_sprint_world_leaf");
    scr_leaf_power_cache_pair("mario_swim", "mario_swim_leaf");
    scr_leaf_power_cache_pair("mario_swim_l", "mario_swim_l_leaf");
    scr_leaf_power_cache_pair("mario_walk", "mario_walk_leaf");
    scr_leaf_power_cache_pair("mario_walk_l", "mario_walk_l_leaf");
    scr_leaf_power_cache_pair("mario_walk_l_world", "mario_walk_l_world_leaf");
    scr_leaf_power_cache_pair("mario_walk_world", "mario_walk_world_leaf");
    scr_leaf_power_cache_pair("mario_walljump", "mario_walljump_leaf");
    scr_leaf_power_cache_pair("mario_walljump_l", "mario_walljump_l_leaf");
    scr_leaf_power_cache_pair("spr_mario_hammer", "spr_mario_hammer_leaf");
    scr_leaf_power_cache_pair("spr_mario_hammer_l", "spr_mario_hammer_l_leaf");

    global.__leaf_sprite_cache_ready = true;
}

function scr_leaf_power_setup_actor(_actor)
{
    if (_actor == noone || !instance_exists(_actor)) return;

    with (_actor)
    {
        is_leaf_powered = true;
        if (!variable_instance_exists(id, "leaf_flying")) leaf_flying = false;
        if (!variable_instance_exists(id, "leaf_gliding")) leaf_gliding = false;
        if (!variable_instance_exists(id, "leaf_flight_timer")) leaf_flight_timer = 0;
        if (!variable_instance_exists(id, "leaf_flight_timer_max")) leaf_flight_timer_max = max(1, round(room_speed * global.p_meter_flight_seconds));
        if (!variable_instance_exists(id, "leaf_flap_cooldown")) leaf_flap_cooldown = 0;

        if (object_index == oPlayer) {
            sprite_index = (variable_instance_exists(id, "going_left") && going_left) ? mario_idle_l_leaf : mario_idle_leaf;
        } else if (object_index == oDonkey_kong) {
            sprite_index = (variable_instance_exists(id, "going_left") && going_left) ? spr_leaf_dk_l : spr_leaf_dk;
        }
    }
}

function scr_leaf_power_collect(_collector)
{
    scr_leaf_power_ensure_globals();
    scr_leaf_power_ensure_sprite_cache();

    global.leaf_power_active = true;
    global.p_meter_value = 0;
    global.p_meter_ready = false;
    global.p_meter_flash_timer = 0;

    scr_leaf_power_setup_actor(_collector);

    if (instance_exists(oPlayer)) {
        scr_leaf_power_setup_actor(instance_find(oPlayer, 0));
    }

    if (instance_exists(oDonkey_kong)) {
        scr_leaf_power_setup_actor(instance_find(oDonkey_kong, 0));
    }

    audio_play_sound(power_up_sound, 1, false);
    audio_sound_gain(power_up_sound, 3, false);
}

function scr_leaf_power_actor_enabled()
{
    scr_leaf_power_ensure_globals();

    if (!global.leaf_power_active) return false;

    if (!variable_instance_exists(id, "is_leaf_powered")) {
        is_leaf_powered = true;
    }

    return is_leaf_powered;
}

function scr_leaf_power_update_meter()
{
    if (!scr_leaf_power_actor_enabled()) return;
    if (variable_instance_exists(id, "leaf_flying") && leaf_flying) {
        global.p_meter_flash_timer++;
        return;
    }

    var _speed = abs(xspd);
    var _target_speed = 2.7;

    if (object_index == oDonkey_kong) {
        _target_speed = 2.35;
    }

    if (variable_instance_exists(id, "leaf_p_meter_full_speed")) {
        _target_speed = max(0.1, leaf_p_meter_full_speed);
    }

    var _ratio = _speed / max(0.1, _target_speed);
    var _water_full = variable_instance_exists(id, "water_full") && water_full;
    var _moving = variable_instance_exists(id, "moveDir") && moveDir != 0;
    var _at_full_speed = _moving && !_water_full && _ratio >= 0.98;
    var _charge_rate = global.p_meter_max / max(1, room_speed * max(0.1, global.p_meter_charge_seconds));
    var _decay_rate = global.p_meter_max / max(1, room_speed * max(0.1, global.p_meter_decay_seconds));

    if (_at_full_speed) {
        global.p_meter_value += _charge_rate;
    } else {
        global.p_meter_value -= _decay_rate;
    }

    global.p_meter_value = clamp(global.p_meter_value, 0, global.p_meter_max);
    global.p_meter_ready = global.p_meter_value >= global.p_meter_max - 0.01;
    if (global.p_meter_ready) global.p_meter_value = global.p_meter_max;
    global.p_meter_flash_timer++;
}

function scr_leaf_power_handle_flight_y()
{
    if (!scr_leaf_power_actor_enabled()) return false;

    if (!variable_instance_exists(id, "leaf_flying")) leaf_flying = false;
    if (!variable_instance_exists(id, "leaf_gliding")) leaf_gliding = false;
    if (!variable_instance_exists(id, "leaf_flight_timer")) leaf_flight_timer = 0;
    if (!variable_instance_exists(id, "leaf_flight_timer_max")) leaf_flight_timer_max = max(1, round(room_speed * global.p_meter_flight_seconds));
    if (!variable_instance_exists(id, "leaf_flap_cooldown")) leaf_flap_cooldown = 0;

    var _water_full = variable_instance_exists(id, "water_full") && water_full;
    var _water_surface = variable_instance_exists(id, "water_surface") && water_surface;
    var _in_barrel = variable_instance_exists(id, "in_barrel") && in_barrel;
    var _moving = variable_instance_exists(id, "moveDir") && moveDir != 0;
    var _can_jump = variable_instance_exists(id, "canJump") && canJump > 0;

    if (_water_full || _water_surface || _in_barrel)
    {
        leaf_flying = false;
        leaf_gliding = false;
        leaf_flight_timer = 0;
        global.p_meter_value = 0;
        global.p_meter_ready = false;
        return false;
    }

    if (leaf_flying)
    {
        if (on_ground && yspd >= 0)
        {
            leaf_flying = false;
            leaf_gliding = false;
            leaf_flight_timer = 0;
            global.p_meter_value = 0;
            global.p_meter_ready = false;
            return false;
        }

        leaf_flight_timer--;
        if (leaf_flap_cooldown > 0) leaf_flap_cooldown--;
        global.p_meter_value = clamp(global.p_meter_max * (leaf_flight_timer / max(1, leaf_flight_timer_max)), 0, global.p_meter_max);
        global.p_meter_ready = false;

        if (leaf_flight_timer <= 0)
        {
            leaf_flying = false;
            leaf_gliding = false;
            global.p_meter_value = 0;
            return false;
        }

        if (global.key_jump_pressed && leaf_flap_cooldown <= 0)
        {
            yspd = max(-5.4, min(yspd, -2.0) - 1.45);
            leaf_flap_cooldown = max(1, round(room_speed * global.leaf_flight_flap_cooldown_seconds));
            audio_play_sound(jump, 1, false);
        }

        leaf_gliding = global.key_jump_held;

        if (leaf_gliding) {
            yspd += grav * global.leaf_flight_gravity_scale;
            yspd = clamp(yspd, -5.4, global.leaf_flight_max_fall_speed);
        } else {
            yspd += grav;
            yspd = clamp(yspd, -5.4, 8);
        }

        jump_timer = 0;
        canJump = 0;
        on_ground = false;
        return true;
    }

    var _jump_start = global.key_jump_pressed || (global.key_jump_held && (on_ground || _can_jump));

    if (global.p_meter_ready && _jump_start && _moving && (on_ground || _can_jump))
    {
        leaf_flying = true;
        leaf_gliding = false;
        leaf_flight_timer_max = max(1, round(room_speed * global.p_meter_flight_seconds));
        leaf_flight_timer = leaf_flight_timer_max;
        global.p_meter_ready = false;
        global.p_meter_value = global.p_meter_max;
        yspd = -6.2;
        jump_timer = 0;
        canJump = 0;
        on_ground = false;
        audio_play_sound(jump, 1, false);
        return true;
    }

    var _air_attack = variable_instance_exists(id, "air_attack_type") ? air_attack_type : "";
    var _wall_sliding = variable_instance_exists(id, "is_wall_sliding") && is_wall_sliding;
    var _can_free_glide = global.key_jump_held
        && !on_ground
        && yspd > -1.0
        && !(global.key_jump_pressed && _can_jump)
        && _air_attack == ""
        && !_wall_sliding;

    if (_can_free_glide)
    {
        leaf_gliding = true;
        yspd += grav * global.leaf_glide_gravity_scale;
        yspd = min(yspd, global.leaf_glide_max_fall_speed);
        jump_timer = 0;
        canJump = 0;
        on_ground = false;
        return true;
    }

    leaf_gliding = false;
    return false;
}

function scr_leaf_power_map_sprite_pair(_sprite, _base_name, _leaf_name, _to_leaf)
{
    var _base_sprite = asset_get_index(_base_name);
    var _leaf_sprite = asset_get_index(_leaf_name);

    if (_base_sprite == -1 || _leaf_sprite == -1) {
        return _sprite;
    }

    if (_to_leaf) {
        return (_sprite == _base_sprite) ? _leaf_sprite : _sprite;
    }

    return (_sprite == _leaf_sprite) ? _base_sprite : _sprite;
}

function scr_leaf_power_mario_map_sprite(_sprite, _to_leaf)
{
    scr_leaf_power_ensure_sprite_cache();

    var _map = _to_leaf ? global.__leaf_base_to_leaf_map : global.__leaf_leaf_to_base_map;

    if (ds_map_exists(_map, _sprite)) {
        return ds_map_find_value(_map, _sprite);
    }

    return _sprite;
}

function scr_leaf_power_mario_leaf_sprite(_sprite)
{
    return scr_leaf_power_mario_map_sprite(_sprite, true);
}

function scr_leaf_power_mario_base_sprite(_sprite)
{
    return scr_leaf_power_mario_map_sprite(_sprite, false);
}

function scr_leaf_power_prepare_mario_animation()
{
    if (!scr_leaf_power_actor_enabled()) return false;

    var _base_sprite = scr_leaf_power_mario_base_sprite(sprite_index);
    if (_base_sprite != sprite_index)
    {
        var _old_index = image_index;
        sprite_index = _base_sprite;
        image_index = clamp(_old_index, 0, max(0, sprite_get_number(sprite_index) - 1));
    }

    return true;
}

function scr_leaf_power_apply_current_mario_sprite()
{
    if (!scr_leaf_power_actor_enabled()) return false;

    var _leaf_sprite = scr_leaf_power_mario_leaf_sprite(sprite_index);
    if (_leaf_sprite != sprite_index)
    {
        var _old_index = image_index;
        sprite_index = _leaf_sprite;
        image_index = clamp(_old_index, 0, max(0, sprite_get_number(sprite_index) - 1));
    }

    return true;
}

function scr_leaf_power_animation_dk()
{
    if (!scr_leaf_power_actor_enabled()) return false;
    if (variable_global_exists("player_dead") && global.player_dead) return false;
    if (variable_instance_exists(id, "is_taking_damage") && is_taking_damage) return false;

    var _left = variable_instance_exists(id, "going_left") && going_left;
    var _flying = variable_instance_exists(id, "leaf_flying") && leaf_flying;
    var _gliding = variable_instance_exists(id, "leaf_gliding") && leaf_gliding;
    var _spr = _left ? spr_leaf_dk_l : spr_leaf_dk;

    if (_flying || _gliding || (!on_ground && global.p_meter_ready)) {
        _spr = _left ? spr_leaf_dk_fly_l : spr_leaf_dk_fly;
    }

    if (sprite_index != _spr)
    {
        sprite_index = _spr;
        image_index = 0;
    }

    image_speed = (_flying || _gliding || abs(xspd) > 0.2) ? 0.35 : 0.15;
    return true;
}

function scr_leaf_power_draw_p_meter(_x, _y, _scale)
{
    scr_leaf_power_ensure_globals();
    if (!global.leaf_power_active) return;

    var _filled = floor(global.p_meter_value + 0.001);
    var _gap = 10 * _scale;

    for (var _i = 0; _i < global.p_meter_max; _i++)
    {
        var _spr = (_i < _filled) ? spr_p_meter_arrow_red : spr_p_meter_arrow_empty;
        draw_sprite_ext(_spr, 0, _x + _i * _gap, _y, _scale, _scale, 0, c_white, 1);
    }

    var _p_spr = spr_p_meter_wing_p;

    if (global.p_meter_ready && ((global.p_meter_flash_timer div 5) mod 2) == 0) {
        _p_spr = spr_p_meter_wing_p_flash;
    }

    draw_sprite_ext(_p_spr, 0, _x + global.p_meter_max * _gap + 6 * _scale, _y - 2 * _scale, _scale, _scale, 0, c_white, 1);
}
