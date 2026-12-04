function scr_movement_x_mario()
{
    

    
    
    // ───────── INIT (idéalement dans Create) ─────────
    if (!variable_instance_exists(id, "is_braking")) is_braking = false;
    if (!variable_instance_exists(id, "wanted_xspd")) wanted_xspd = 0;
    if (!variable_instance_exists(id, "crouch_jump_momentum_x")) crouch_jump_momentum_x = 0;
    if (!variable_instance_exists(id, "crouch_jump_momentum_timer")) crouch_jump_momentum_timer = 0;
    if (!variable_instance_exists(id, "dive_ground_slide")) dive_ground_slide = false;
    if (!variable_instance_exists(id, "dive_ground_slide_timer")) dive_ground_slide_timer = 0;
    if (!variable_instance_exists(id, "dive_ground_slide_friction")) dive_ground_slide_friction = 0.12;
    if (!variable_instance_exists(id, "dive_ground_slide_min_speed")) dive_ground_slide_min_speed = 0.25;
    if (!variable_instance_exists(id, "is_slope_sliding")) is_slope_sliding = false;
    if (!variable_instance_exists(id, "is_crouch_sliding")) is_crouch_sliding = false;
    if (!variable_instance_exists(id, "slope_slide_anim_timer")) slope_slide_anim_timer = 0;
    

    var _water_full_now = variable_instance_exists(id, "water_full") && water_full;
    

    is_slope_sliding = false;
    is_crouch_sliding = false;
    if (slope_slide_anim_timer > 0) slope_slide_anim_timer--;

    // ───────── FREEZE ─────────
    if (global.is_freeze) {
        xspd = 0;
        yspd = 0;
        return;
    }


    
// ───────── WALL JUMP BOOST ─────────
if (wall_jump_active)
{
    xspd = wall_jump_dir * wall_jump_hspd;
    wall_jump_timer--;

    if (wall_jump_timer <= 0)
        wall_jump_active = false;

    return; // empêche friction et acceleration de casser la propulsion
}

// ───────── BLOCAGE RETOUR MUR (0.5s après wall jump) ─────────
if (!variable_instance_exists(id, "wall_jump_return_block_timer")) wall_jump_return_block_timer = 0;
if (!variable_instance_exists(id, "wall_jump_return_dir")) wall_jump_return_dir = 0;
if (wall_jump_return_block_timer > 0) {
    wall_jump_return_block_timer--;
    if (moveDir == wall_jump_return_dir) {
        moveDir = 0;
    }
}
    
    
    // ───────── PRIORITÉS ─────────
    if (is_climbing) {
        var _climb_speed_x = variable_instance_exists(id, "climb_speed_x") ? climb_speed_x : 0.5;
        xspd = climb_x * _climb_speed_x;
        return;
    }

    if (dive_ground_slide) {
        var _roll_dir = going_left ? 1 : -1;
        roll_draw_angle = roll_draw_angle + 20 * _roll_dir;
        if (roll_draw_angle >= 360) roll_draw_angle -= 360;
        if (roll_draw_angle < 0) roll_draw_angle += 360;

        if (dive_ground_slide_timer > 0) {
            dive_ground_slide_timer--;
        }

        var _slide_dir = sign(xspd);
        if (_slide_dir == 0) _slide_dir = going_left ? -1 : 1;
        var _stop_slide = false;

        var _slope_contact = scr_slope_get_player_contact(8);
        if (!is_undefined(_slope_contact)) {
            var _downhill_dir = -sign(_slope_contact.inst.slope_dir);
            if (_downhill_dir != 0) {
                if (_slide_dir != 0 && _slide_dir != _downhill_dir) {
                    _stop_slide = true;
                } else {
                    xspd += _downhill_dir * 0.02;
                    is_slope_sliding = true;
                    slope_slide_anim_timer = max(slope_slide_anim_timer, 4);
                }
            }
        }

        if (dive_ground_slide_timer <= 0) {
            _stop_slide = true;
        }

        if (moveDir != 0 && sign(xspd) != moveDir) {
            xspd -= sign(xspd) * 0.18;
        } else {
            xspd -= sign(xspd) * dive_ground_slide_friction;
        }

        if (_stop_slide || abs(xspd) <= dive_ground_slide_min_speed || sign(xspd) != _slide_dir) {
            xspd = 0;
            wanted_xspd = 0;
            dive_ground_slide = false;
            dive_ground_slide_timer = 0;
            is_diving = false;
            is_air_attacking = false;
            air_attack_type = "";
            dive_initialized = false;
            image_angle = 0;
            dive_draw_angle = 0;
            roll_draw_angle = 0;
            is_slope_sliding = false;
            is_crouch_sliding = false;
            slope_slide_anim_timer = 0;
        } else {
            wanted_xspd = xspd;
            going_left = xspd < 0;
        }

        if (audio_is_playing(mario_walk_sfx)) audio_stop_sound(mario_walk_sfx);
        if (audio_is_playing(mario_run_sfx)) audio_stop_sound(mario_run_sfx);
        return;
    }

    if (ground_pound_landing) {
        if (!variable_instance_exists(id, "ground_pound_landing_timer")) ground_pound_landing_timer = 0;

        if (ground_pound_landing_timer <= 0) {
            ground_pound_landing = false;
            air_attack_type = "";
            global.in_groundpound = false;

            var _gp_slope = scr_slope_get_player_contact(8);
            if (!is_undefined(_gp_slope)) {
                var _gp_downhill = -sign(_gp_slope.inst.slope_dir);
                if (_gp_downhill != 0) {
                    xspd = _gp_downhill * 1.2;
                    going_left = (_gp_downhill < 0);
                    is_slope_sliding = true;
                    slope_slide_anim_timer = max(slope_slide_anim_timer, 4);
                }
            }
        } else {
            xspd = 0;
            wanted_xspd = 0;
            return;
        }
    }

    if (air_attack_type == "dive" || air_attack_type == "water_dive") {
        xspd = wanted_xspd;
        return;
    }


    if (is_hammer_attacking) {
        xspd = 0;
        return;
    }

    if (in_barrel) {
        xspd = 0;
        yspd = 0;
        grav = 0;
        canJump = 0;
        return;
    }

// ───────── GROUND POUND PHYSICS ─────────
if (air_attack_type == "ground_pound")
{
    var control = 0.1;   // contrôle réduit
    var max1 = 2;         // vitesse max réduite

    // léger contrôle horizontal
    if (moveDir != 0)
    {
        xspd += moveDir * control;

        if (xspd > max1) xspd = max1;
        if (xspd < -max1) xspd = -max1;

        going_left = (moveDir == -1);
    }

    // un peu de friction dans l’air
    xspd = 0;

    return;
}

    // ───────── SPRINT ─────────
    var _sprint_full_speed = max(sprint_pre_max_speed + 0.01, sprint_full_max_speed);
    var _sprint_pre_speed = min(sprint_pre_max_speed, _sprint_full_speed - 0.01);
    var _sprint_can_charge = on_ground
        && !water_full
        && !is_crouching
        && global.key_sprint_held
        && moveDir != 0;

    if (!_sprint_can_charge)
{
    sprint_full_charge_timer = 0;
    sprint_full_speed_ready = false;
    sprint_full_speed_snap_done = false;
    sprint_full_charge_dir = 0;
}
else
{
    sprint_full_charge_dir = moveDir;
}
    
    if (moveDir != 0)
    {
        if (global.key_sprint_held) {
            moveSpd = min(moveSpd + 0.013, _sprint_full_speed);
        } else {
            moveSpd = max(moveSpd - 0.05, 1.5);
        }
    }
    else
    {
        moveSpd = max(moveSpd - 0.05, 1.5);
    }

    var _sprint_speed_threshold = 2.7;
    mario_is_sprinting = (abs(xspd) >= _sprint_speed_threshold);

    // ───────── BRAKE STATE (AVANT PHYSIQUE) ─────────
    is_braking = false;

    if (on_ground && moveDir != 0) {
        if (sign(xspd) != moveDir && abs(xspd) > 1) {
            
            is_braking = true;
        }
    }
    
    if (is_braking == true) {
        
        if brake_sound == false {
            audio_play_sound(snd_brake, 2, false, 10)
        brake_sound = true
        }
        
    }
    
    if is_braking == false {
        brake_dst = true
        brake_sound = false
    }

    // ───────── PHYSIQUE ─────────
    var accel = 0.08;
var base_frc = on_ground ? 0.25 : 0.1;
var brake_frc = 0.45;
var max_speed = moveSpd;



// 🔥 MODIF EAU
if (water_full)
{
    accel *= 0.4;       // accélération plus lente
    base_frc *= 1.5;    // plus de résistance
    brake_frc *= 1.2;   // frein plus fort
    max_speed *= 0.5;   // vitesse max réduite
}
    
    
    
var crouch_jump_pressed = is_crouching
    && global.key_jump_pressed
    && (on_ground || canJump > 0);
var preserving_crouch_jump = !on_ground
    && crouch_jump_momentum_timer > 0
    && abs(crouch_jump_momentum_x) > 0.05;

if (crouch_jump_pressed && abs(xspd) > 0.05)
{
    crouch_jump_momentum_x = xspd;
    crouch_jump_momentum_timer = max(crouch_jump_momentum_timer, round(room_speed * 1));
}
else if (on_ground)
{
    crouch_jump_momentum_x = 0;
    crouch_jump_momentum_timer = 0;
}

if (is_crouching && !crouch_jump_pressed && !preserving_crouch_jump)
{
    accel *= 0.2;       // accélération plus lente
    base_frc *= 1.2;    // plus de résistance
    brake_frc *= 1;   // frein plus fort
    max_speed *= 0.3;   // vitesse max réduite
}
    
    

var frc = is_braking ? brake_frc : base_frc;

    // ───────── CROUCH JUMP MOMENTUM ─────────
    if (crouch_jump_pressed)
    {
        if (audio_is_playing(mario_walk_sfx)) audio_stop_sound(mario_walk_sfx);
        if (audio_is_playing(mario_run_sfx)) audio_stop_sound(mario_run_sfx);
        return;
    }

    // ───────── GLISSADE SUR PENTE ─────────
    var crouch_slope_contact = undefined;
    if (is_crouching && on_ground)
    {
        crouch_slope_contact = scr_slope_get_player_contact(6);
    }

    if (!is_undefined(crouch_slope_contact))
    {
        var slope_slide_dir = -sign(crouch_slope_contact.inst.slope_dir);

        if (slope_slide_dir != 0)
        {
            is_slope_sliding = true;
            var slope_slide_accel = 0.055 + abs(crouch_slope_contact.inst.slope_ratio) * 0.035;
            var slope_slide_max = 2.4;

            xspd += slope_slide_dir * slope_slide_accel;

            if (sign(xspd) == slope_slide_dir && abs(xspd) > slope_slide_max) {
                xspd = slope_slide_dir * slope_slide_max;
            }

            if (abs(xspd) > 0.1) {
                going_left = (xspd < 0);
            }
        }

        if (audio_is_playing(mario_walk_sfx)) audio_stop_sound(mario_walk_sfx);
        if (audio_is_playing(mario_run_sfx)) audio_stop_sound(mario_run_sfx);
        return;
    }

    // ───────── GLISSADE ACCROUPIE À GRANDE VITESSE ─────────
    var crouch_fast_slide = is_crouching
        && on_ground
        && !crouch_jump_pressed
        && abs(xspd) > max(max_speed + 0.2, 1.2);

    if (crouch_fast_slide)
    {
        var crouch_slide_frc = 0.08;

        if (moveDir != 0 && sign(xspd) != moveDir) {
            crouch_slide_frc = 0.14;
        }

        xspd -= sign(xspd) * crouch_slide_frc;

        if (abs(xspd) < max_speed) {
            xspd = sign(xspd) * max_speed;
        }

        if (abs(xspd) > 0.1) {
            going_left = (xspd < 0);
        }

        if (audio_is_playing(mario_walk_sfx)) audio_stop_sound(mario_walk_sfx);
        if (audio_is_playing(mario_run_sfx)) audio_stop_sound(mario_run_sfx);
        return;
    }
    
    // ───────── AIR CONTROL (référence vidéo) ─────────
    // Direction tenue: Mario vise rapidement sa vitesse cible.
    // Direction opposée: il corrige plus fort, mais sans snap instantané.
    // Direction relâchée: il garde son élan avec une friction douce.
    if (!on_ground && !water_full)
    {
        var air_accel = 0.24;
        var air_turn_accel = 0.12;
        var air_release_frc = 0.09;
        var air_backward_max = 1.5;
        var preserve_speed = abs(crouch_jump_momentum_x);

        if (moveDir != 0)
        {
            var air_target = moveDir * max_speed;

            if (preserving_crouch_jump && sign(crouch_jump_momentum_x) == moveDir) {
                air_target = moveDir * max(max_speed, preserve_speed);
            }

            var air_delta = air_target - xspd;
            var air_control = air_accel;

            if (sign(xspd) != moveDir && abs(xspd) > 0.1) {
                air_control = air_turn_accel;
                if (abs(xspd) > air_backward_max && sign(xspd) == -moveDir) {
                    xspd = sign(xspd) * air_backward_max;
                    air_delta = air_target - xspd;
                }
            }

            if (abs(air_delta) <= air_control) {
                xspd = air_target;
            } else {
                xspd += sign(air_delta) * air_control;
            }

            going_left = (moveDir == -1);
        }
        else
        {
            if (!preserving_crouch_jump && xspd > 0) {
                xspd -= air_release_frc;
                if (xspd < 0) xspd = 0;
            }
            else if (!preserving_crouch_jump && xspd < 0) {
                xspd += air_release_frc;
                if (xspd > 0) xspd = 0;
            }
        }

        if (crouch_jump_momentum_timer > 0) {
            crouch_jump_momentum_timer--;
        }

        if (audio_is_playing(mario_walk_sfx)) audio_stop_sound(mario_walk_sfx);
        if (audio_is_playing(mario_run_sfx)) audio_stop_sound(mario_run_sfx);
        return;
    }


    // ───────── MOUVEMENT ─────────
    if (moveDir != 0)
    {
        // BRAKE → freine au lieu d'accélérer direct
        if (is_braking) {
            xspd -= sign(xspd) * frc;
        }
        else {
            xspd += moveDir * accel;

            if (xspd > max_speed) xspd = max_speed;
            if (xspd < -max_speed) xspd = -max_speed;

            going_left = (moveDir == -1);
        }
    }
    else
    {
        // friction normale
        if (xspd > 0) {
            xspd -= frc;
            if (xspd < 0) xspd = 0;
        }
        else if (xspd < 0) {
            xspd += frc;
            if (xspd > 0) xspd = 0;
        }
    }

    

    // ───────── SONS ─────────
    var _move_speed_now = abs(xspd);
    mario_is_sprinting = (_move_speed_now >= _sprint_speed_threshold);

    var _at_max_sprint_speed = on_ground
    && !water_full
    && moveDir != 0
    && global.key_sprint_held
    && _move_speed_now >= max_speed - 0.06;

    if (moveSpd >= _sprint_speed_threshold)
{
    if (!sprint_sound_played)
    {
        audio_play_sound(mario_sprint_pet, 3, false);
        vib_sprint();
        sprint_sound_played = true;
    }
}
else
{
    sprint_sound_played = false;
}

    if (on_ground && moveDir != 0 && _move_speed_now > 0.08)
    {
        if (mario_is_sprinting) {
            if (audio_is_playing(mario_walk_sfx)) audio_stop_sound(mario_walk_sfx);
            if (!audio_is_playing(mario_run_sfx)) audio_play_sound(mario_run_sfx, 1, true);
        }
        else {
            if (audio_is_playing(mario_run_sfx)) audio_stop_sound(mario_run_sfx);
            if (!audio_is_playing(mario_walk_sfx)) audio_play_sound(mario_walk_sfx, 1, true);
        }
    }
    else
    {
        if (audio_is_playing(mario_walk_sfx)) audio_stop_sound(mario_walk_sfx);
        if (audio_is_playing(mario_run_sfx)) audio_stop_sound(mario_run_sfx);
    }
}
