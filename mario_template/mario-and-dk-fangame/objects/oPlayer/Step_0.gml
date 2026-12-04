scr_online_ensure_actor_instances();

if (scr_online_gameplay_active() && !instance_exists(oDonkey_kong)) {
    var _online_dk_x = x + 32;
    var _online_dk_y = y;
    var _online_dk_state = scr_online_remote_actor_state("dk");

    if (scr_online_actor_is_remote("dk") && _online_dk_state.valid && _online_dk_state.room_name == room_get_name(room)) {
        _online_dk_x = _online_dk_state.x;
        _online_dk_y = _online_dk_state.y;
    }

    var _online_dk = instance_create_layer(_online_dk_x, _online_dk_y, layer, oDonkey_kong);
    if (_online_dk != noone) {
        _online_dk.dk_is_controlled = scr_online_actor_is_local("dk");
        _online_dk.coop_player_slot = scr_coop_actor_input_slot("dk");
    }
}

if (scr_online_apply_remote_actor_state(id, "mario")) {
    exit;
}

// Reset du flag de toggle on/off pour ce frame
global.on_off_toggle_this_frame = false;

// ─────────────────────────────
// GROUND CHECK
// ─────────────────────────────
if (!variable_instance_exists(id, "geyser_support_timer")) geyser_support_timer = 0;
if (geyser_support_timer > 0) geyser_support_timer--;
if (!variable_instance_exists(id, "slope_support_timer")) slope_support_timer = 0;
if (slope_support_timer > 0) slope_support_timer--;

var prev_on_ground = on_ground;
var slope_contact = undefined;

if (prev_on_ground || yspd >= 0) {
    slope_contact = scr_slope_get_player_contact(max(6, abs(yspd) + abs(xspd) * 3 + 4));
}

var climb_card_floor_contact = scr_climb_card_minigame_floor_contact(id, 2);
var slope_support_grace = slope_support_timer > 0 && yspd >= -0.05 && abs(yspd) < 1.25;

global.on_ground = place_meeting(x, y + 1, oWall)
             || place_meeting(x, y + 1, Brick_block)
             || place_meeting(x, y + 1, oGeyser)
             || place_meeting(x, y + 1, Brick_block_piece)
             || place_meeting(x, y + 1, oQblock)
             || scr_player_is_on_semisolid(1)
             || geyser_support_timer > 0
            || !is_undefined(slope_contact)
            || slope_support_grace
            || !is_undefined(climb_card_floor_contact);


on_ground = global.on_ground;
jspd = global.jumpspd;

if (held_shell != noone && !instance_exists(held_shell)) {
    held_shell = noone;
}

if (!instance_exists(oSecretMaskController)) {
    instance_create_depth(0, 0, -1000000, oSecretMaskController);
}

if (global.audio_listener_ready)
{
    var _listener_x = x;
    var _listener_y = y;

    if (!mario_is_controlled && instance_exists(oDonkey_kong))
    {
        var _dk = instance_find(oDonkey_kong, 0);
        if (_dk != noone)
        {
            _listener_x = _dk.x;
            _listener_y = _dk.y;
        }
    }

    audio_listener_position(_listener_x, _listener_y, 0);
    audio_listener_orientation(0, 0, 1, 0, -1, 0);
}

if (on_ground) {
    canJump = max(canJump, 2);
} else if (canJump > 0) {
    canJump--;
}
scr_enemy_combo_reset_if_grounded(id);

// ─────────────────────────────
// PAUSE
// ─────────────────────────────
if (global.is_paused) {
    image_speed = 0;
    exit;
}

if (scr_player_health_update()) exit;

if (!global.oPlayeractive) exit;

var _coop_active = scr_multiplayer_active();
if (_coop_active) {
    var _online_active = scr_online_gameplay_active();
    var _dk_local_control = !_online_active || scr_online_actor_is_local("dk");

    global.noDK = false;
    mario_is_controlled = !_online_active || scr_online_actor_is_local("mario");
    coop_player_slot = scr_coop_actor_input_slot("mario");
    scr_multiplayer_apply_player_input(coop_player_slot, "mario");

    if (!instance_exists(oDonkey_kong)) {
        instance_create_layer(x + 32, y, layer, oDonkey_kong);
    }

    var _coop_dk = instance_find(oDonkey_kong, 0);
    if (_coop_dk != noone && variable_instance_exists(_coop_dk, "dk_is_controlled")) {
        _coop_dk.dk_is_controlled = _dk_local_control;
    }

    if (!variable_global_exists("coop_level_spawn_sync_room") || global.coop_level_spawn_sync_room != room) {
        if (_coop_dk != noone && _dk_local_control) {
            var _spawn_offsets = [32, -32, 48, -48, 64, -64, 0];
            var _spawn_x = x + 32;
            var _spawn_y = y;
            for (var _spawn_i = 0; _spawn_i < array_length(_spawn_offsets); _spawn_i++) {
                _coop_dk.x = x + _spawn_offsets[_spawn_i];
                _coop_dk.y = y;
                if (!scr_coop_actor_hits_level_solid(_coop_dk, 0)) {
                    _spawn_x = _coop_dk.x;
                    _spawn_y = _coop_dk.y;
                    break;
                }
            }

            _coop_dk.x = _spawn_x;
            _coop_dk.y = _spawn_y;
            _coop_dk.coop_player_slot = scr_coop_actor_input_slot("dk");
            _coop_dk.dk_is_controlled = _dk_local_control;
            if (variable_instance_exists(_coop_dk, "xspd")) _coop_dk.xspd = 0;
            if (variable_instance_exists(_coop_dk, "yspd")) _coop_dk.yspd = 0;
            if (variable_instance_exists(_coop_dk, "wanted_xspd")) _coop_dk.wanted_xspd = 0;
            if (variable_instance_exists(_coop_dk, "wanted_yspd")) _coop_dk.wanted_yspd = 0;
            if (variable_instance_exists(_coop_dk, "coop_state")) _coop_dk.coop_state = "alive";
            if (variable_instance_exists(_coop_dk, "coop_life_lost")) _coop_dk.coop_life_lost = false;
            if (variable_instance_exists(_coop_dk, "hpmax")) _coop_dk.hp = _coop_dk.hpmax;
            if (variable_instance_exists(_coop_dk, "hp_old")) _coop_dk.hp_old = _coop_dk.hp;
            _coop_dk.image_alpha = 1;
            _coop_dk.image_angle = 0;
            _coop_dk.visible = true;
            if (variable_instance_exists(_coop_dk, "invincible")) _coop_dk.invincible = false;
            if (variable_instance_exists(_coop_dk, "inv_timer")) _coop_dk.inv_timer = 0;
        }

        coop_player_slot = scr_coop_actor_input_slot("mario");
        if (variable_instance_exists(id, "coop_state")) coop_state = "alive";
        if (variable_instance_exists(id, "coop_life_lost")) coop_life_lost = false;
        hp = hpmax;
        hp_old = hp;
        image_alpha = 1;
        image_angle = 0;
        visible = true;
        global.coop_level_spawn_sync_room = room;
    }
}

// ─────────────────────────────
// DEBUG
// ─────────────────────────────
if (keyboard_check_pressed(vk_f7)) {
    global.showhitbox = !global.showhitbox;
}

// ─────────────────────────────
// SWITCH CONTROL
// ─────────────────────────────
var switchKey = !_coop_active
              && (keyboard_check_pressed(ord("C"))
              || scr_gamepad_button_check_pressed(gp_shoulderl)
              || (variable_global_exists("key_switch_pressed") && global.key_switch_pressed));

if (!_coop_active) {
    follow_mario();
}
var _dk_launch_locked = (variable_instance_exists(id, "dk_launch_aiming") && dk_launch_aiming)
    || (variable_instance_exists(id, "dk_launched_by_dk") && dk_launched_by_dk);

if (switchKey && !global.noDK && !_dk_launch_locked) {
    var _switch_dk = instance_find(oDonkey_kong, 0);

    if (!mario_is_controlled) {
        if (_switch_dk != noone) {
            x = _switch_dk.x;
            y = _switch_dk.y;
            xspd = variable_instance_exists(_switch_dk, "xspd") ? _switch_dk.xspd : 0;
            yspd = variable_instance_exists(_switch_dk, "yspd") ? _switch_dk.yspd : 0;
            wanted_xspd = xspd;
            wanted_yspd = yspd;
            going_left = variable_instance_exists(_switch_dk, "going_left") ? _switch_dk.going_left : going_left;
            dk_launch_aiming = false;
            dk_launched_by_dk = false;
            image_angle = 0;
        }

        is_hammer_attacking = false;
        hammer_timer = 0;
        hammer_freeze_timer = 0;
        hammer_freeze_timer2 = 0;
        hammer_freezing = false;
        hammer_freezing2 = false;
        is_air_attacking = false;
        air_attack_type = "";
        is_diving = false;
        dive_initialized = false;
        ground_pound_landing = false;
        ground_pound_landing_timer = 0;
        ground_pound_draw_angle = 0;
        global.in_groundpound = false;
        down_key_pressed = false;
        is_crouching = false;
        crouch_anim_playing = false;
        is_wall_sliding = false;
        wall_jump_anim_timer = 0;
        image_angle = 0;

        mario_is_controlled = true;
        if (_switch_dk != noone) {
            _switch_dk.dk_is_controlled = false;
        }
    } else {
        is_hammer_attacking = false;
        hammer_timer = 0;
        hammer_freeze_timer = 0;
        hammer_freeze_timer2 = 0;
        hammer_freezing = false;
        hammer_freezing2 = false;
        is_air_attacking = false;
        air_attack_type = "";
        is_diving = false;
        dive_initialized = false;
        ground_pound_landing = false;
        ground_pound_landing_timer = 0;
        ground_pound_draw_angle = 0;
        global.in_groundpound = false;
        down_key_pressed = false;
        is_crouching = false;
        crouch_anim_playing = false;
        is_wall_sliding = false;
        wall_jump_anim_timer = 0;
        image_angle = 0;

        mario_is_controlled = false;
        if (_switch_dk != noone) {
            _switch_dk.dk_is_controlled = true;
        }
    }
}

// ─────────────────────────────
// MARIO
// ─────────────────────────────
if (mario_is_controlled)
{
    if (!can_move)
    {
        xspd = 0;
        yspd = 0;
        sprite_index = mario_idle;
        image_speed = 0.2;
        exit;
    }

    if (scr_mario_dk_launch_step()) {
        scr_invincibility();
        exit;
    }

    // ───────── INPUTS ─────────
    scr_player_inputs();

    // ───────── STATES (ne touche pas aux vitesses) ─────────
    if (scr_pipe_state()) exit;
    scr_crouch();
    scr_invincibility();
    scr_water();
    climb_vine();        // met à jour climb_x / climb_y
    scr_barrel();
    scr_vibration()
    scr_wall_slide();
    scr_air_attack();    // met à jour air_attack_type, wanted_xspd, wanted_yspd
    scr_hammer_attack();

    // ───────── PHYSIQUE → mise à jour de xspd / yspd ─────────
    scr_movement_x_mario();  // applique wanted_xspd, friction, sprint
    scr_leaf_power_update_meter();
    scr_movement_y();        // applique wanted_yspd, jump, gravité, climb

    // ───────── COLLISIONS
    scr_collision_horizontal();
    scr_collision_vertical_mario();  
    scr_actor_unstuck_from_solid(72, 1);
    if (_coop_active) scr_coop_body_collision_step(id);

    // ───────── RE-DETECT WALL SLIDE (après collisions) ─────────
    if (!on_ground && !is_wall_sliding && can_move && !is_climbing) {
        var _rws_left  = place_meeting(x - 1, y, oWall) || place_meeting(x - 1, y, Brick_block) || place_meeting(x - 1, y, oQblock);
        var _rws_right = place_meeting(x + 1, y, oWall) || place_meeting(x + 1, y, Brick_block) || place_meeting(x + 1, y, oQblock);
        var _rws_forced = variable_instance_exists(id, "force_wall_slide_timer") && force_wall_slide_timer > 0;
        if (_rws_forced || (_rws_left && (moveDir == -1 || moveDir == 0)) || (_rws_right && (moveDir == 1 || moveDir == 0))) {
            is_wall_sliding = true;
            going_left = _rws_left;
            wall_jump_cooldown = 0;
            if (!audio_is_playing(wall_jump_sound)) audio_play_sound(wall_jump_sound, 4, false);
            if (yspd > 0) yspd = min(yspd, 2);
        }
    }
    
    // ───────── RESET VITESSE SI STABLE SUR SOL ─────────
    if (on_ground && air_attack_type == "" && !is_climbing) {
        yspd = 0;
        wanted_yspd = 0;
    }

    // ───────── ANIMATIONS
    scr_leaf_power_prepare_mario_animation();
    scr_animation();
    scr_leaf_power_apply_current_mario_sprite();
    scr_speed_trail_step_mario();
    particles();

    // ───────── UI
    scr_life_and_coins();

    if (variable_instance_exists(id, "dk_launched_by_dk") && dk_launched_by_dk && on_ground) {
        dk_launched_by_dk = false;
        dk_launch_aiming = false;
        is_air_attacking = false;
        is_diving = false;
        dive_initialized = false;
        image_angle = 0;
        image_speed = 1;
        dk_throw_bounce_count = 0;
        dk_throw_timer = 0;

        with (oDonkey_kong) {
            if (variable_instance_exists(id, "dk_waiting_for_mario_land")) {
                dk_waiting_for_mario_land = false;
            }
        }
    }

    // Donkey Kong copies these coordinates with a delay in solo mode.
    if (!_coop_active) {
        scr_mario_record_follow_frame();
    }
}
else
{
    if (scr_mario_dk_launch_step()) {
        scr_invincibility();
        exit;
    }

    scr_collision_horizontal();
    scr_collision_vertical();
    scr_actor_unstuck_from_solid(72, 1);
    scr_tp_to_dk();
    scr_after_tp_mario();
    scr_barrel();
    
    
    scr_water_follow_mario();
    scr_invincibility();
}

scr_online_send_actor_state("mario", id);

// ─────────────────────────────
// CHECKPOINT
// ─────────────────────────────
if (y > room_height + 100)
{
    if (_coop_active) {
        scr_coop_start_actor_death(id, false);
        exit;
    }

    if (global.checkpoint_active)
    {
        x = global.checkpoint_x;
        y = global.checkpoint_y - 16;

        xspd = 0;
        yspd = 0;
        wanted_xspd = 0;
        wanted_yspd = 0;
    }
    else
    {
        x = xstart;
        y = ystart;
    }
}
