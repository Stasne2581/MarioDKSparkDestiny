if (global.is_paused) {
    image_speed = 0; // gèle l'animation
    exit;            // stoppe tout le reste du Step
}

if (global.is_freeze) {
    xspd = 0
    yspd = 0
    image_speed = 0;
    exit;
}

if (!variable_instance_exists(id, "palma_lunge_charge_time")) palma_lunge_charge_time = 18;
if (!variable_instance_exists(id, "palma_lunge_wait_time")) palma_lunge_wait_time = room_speed;
if (!variable_instance_exists(id, "palma_lunge_speed")) palma_lunge_speed = 2.15;
if (!variable_instance_exists(id, "palma_lunge_jump")) palma_lunge_jump = -2.65;
if (!variable_instance_exists(id, "palma_lunge_sight_x")) palma_lunge_sight_x = 72;
if (!variable_instance_exists(id, "palma_lunge_sight_y")) palma_lunge_sight_y = 30;
if (!variable_instance_exists(id, "palma_lunge_slide_friction")) palma_lunge_slide_friction = 0.055;
if (!variable_instance_exists(id, "palma_fall_slide_speed")) palma_fall_slide_speed = 0.55;
if (!variable_instance_exists(id, "palma_lunge_progress")) palma_lunge_progress = 0;
if (!variable_instance_exists(id, "palma_lunge_start_angle")) palma_lunge_start_angle = 0;
if (!variable_instance_exists(id, "palma_lunge_target_angle")) palma_lunge_target_angle = 0;
if (!variable_instance_exists(id, "palma_lunge_landed")) palma_lunge_landed = false;
if (!variable_instance_exists(id, "palma_land_squash_timer")) palma_land_squash_timer = 0;
if (!variable_instance_exists(id, "palma_draw_angle")) palma_draw_angle = 0;
if (!variable_instance_exists(id, "palma_draw_xscale")) palma_draw_xscale = 1;
if (!variable_instance_exists(id, "palma_draw_yscale")) palma_draw_yscale = 1;

image_angle = 0;


// --- Toggle contrôle ---
var switchKey = keyboard_check_pressed(ord("C"));

if global.noDK = false {
    if (switchKey) controlled_oPlayer = !controlled_oPlayer;
}

// --- Collision avec le joueur ---
var p = noone;
var _mario = instance_find(oPlayer, 0);
if (_mario != noone && (!variable_instance_exists(_mario, "mario_is_controlled") || _mario.mario_is_controlled)) {
    p = instance_place(x, y, oPlayer);
}

if (p == noone) {
    var _dk = instance_find(oDonkey_kong, 0);
    if (_dk != noone && variable_instance_exists(_dk, "dk_is_controlled") && _dk.dk_is_controlled) {
        p = instance_place(x, y, oDonkey_kong);
    }
}

if (p != noone) {
    if (collision_rectangle(p.x - 4, p.y + p.sprite_height / 2, p.x + 4, p.y + p.sprite_height / 2 + 2, id, true, false)) {
        if (!is_dead && hp == 1) {
            is_dead = true;
            
            if (variable_instance_exists(p, "stomp_bounce_pending")) {
                p.stomp_bounce_pending = true;
            } else {
                p.yspd = -4;
            }
            xspd = 0;
            yspd = 0;

            if (!hit_sfx_played) {
                scr_enemy_combo_register(p);
                hit_sfx_played = true;
            }
        } else if (hp == 2) {
            hp = 1;
        }
    } else if (!p.invincible) {
        p.hp -= 1;
        p.invincible = true;
        p.inv_timer = p.inv_duration;
    }
    
    //if p.hp = 0 { 
               // life -= 1; 
               // global.life = life;  // on met à jour la variable globale
                //save_game(global.current_save_slot); // optionnel : sauvegarde automatique
            //}
}

// --- Si mort ---
if (is_dead) {
    sprite_index = spr_palma_dead;
    image_speed = 0.01;
    alarm[0] = 60;
    xspd = 0;
    yspd += grav;
    palma_draw_angle = lerp(palma_draw_angle, 0, 0.18);
    palma_draw_xscale = lerp(palma_draw_xscale, 1, 0.18);
    palma_draw_yscale = lerp(palma_draw_yscale, 1, 0.18);
    if (yspd > termVel) yspd = termVel;
    if (!place_meeting(x, y + yspd, oWall) && !place_meeting(x, y + yspd, Brick_block)) {
        y += yspd;
    }
    return;
}

// --- Plongeon ---
if (state == 2) {
    mask_index = spr_mask_palma_lunge;
    image_speed = 0;

    yspd += grav;
    if (yspd > termVel) yspd = termVel;
    scr_enemy_palmaleap_collision();

    palma_lunge_progress += 1;

    if ((facing == 1 && xspd < 0) || (facing == -1 && xspd > 0)) xspd = 0;

    var _dive_t = clamp(palma_lunge_progress / 18, 0, 1);
    _dive_t = 1 - power(1 - _dive_t, 3);

    if (on_ground) {
        sprite_index = spr_palma_lunge;
        image_index = 0;

        if (!palma_lunge_landed) {
            palma_lunge_landed = true;
            palma_land_squash_timer = 8;
            lungewait = palma_lunge_wait_time;
            palma_draw_angle = 0;
        }

        yspd = 0;
        xspd -= sign(xspd) * palma_lunge_slide_friction;
        if (abs(xspd) <= palma_lunge_slide_friction) xspd = 0;

        palma_draw_angle = lerp(palma_draw_angle, 0, 0.45);
        palma_draw_xscale = lerp(palma_draw_xscale, 1.08, 0.24);
        palma_draw_yscale = lerp(palma_draw_yscale, 0.94, 0.24);
    } else {
        sprite_index = spr_palma_jump_l;
        image_index = clamp(floor(_dive_t * (image_number - 1)), 0, image_number - 1);

        palma_draw_angle = lerp(palma_lunge_start_angle, palma_lunge_target_angle, _dive_t);
        palma_draw_xscale = lerp(palma_draw_xscale, 1.06, 0.20);
        palma_draw_yscale = lerp(palma_draw_yscale, 0.96, 0.20);
    }

    if (lungewait <= 0 && on_ground) {
        state = 0;
        hp = stored_hp;
        lungewait = palma_lunge_wait_time;
        palma_lunge_progress = 0;
        palma_lunge_landed = false;
        palma_draw_angle = 0;
        xspd = 0;
    } else if (lungewait > 0 && on_ground) {
        lungewait -= 1;
    }
}

// --- Préparation au lunge ---
else if (state == 1) {
    mask_index = spr_mask_palma;
    sprite_index = spr_palma_jump_l;
    image_speed = 0.18;
    xspd = 0;
    yspd += grav;
    if (yspd > termVel) yspd = termVel;
    scr_enemy_collision();

    if (lungetimer > 0) {
        lungetimer -= 1;
        var _charge = 1 - clamp(lungetimer / max(1, palma_lunge_charge_time), 0, 1);
        palma_draw_angle = lerp(palma_draw_angle, -facing * 8, 0.16);
        palma_draw_xscale = lerp(palma_draw_xscale, 1 + 0.10 * _charge, 0.18);
        palma_draw_yscale = lerp(palma_draw_yscale, 1 - 0.16 * _charge, 0.18);
    } else {
        xspd = palma_lunge_speed * facing;
        yspd = palma_lunge_jump;
        state = 2;
        lungetimer = palma_lunge_charge_time;
        lungewait = palma_lunge_wait_time;
        palma_lunge_progress = 0;
        palma_lunge_landed = false;
        palma_lunge_start_angle = 0;
        palma_lunge_target_angle = 90 * facing;
        palma_draw_xscale = 1.06;
        palma_draw_yscale = 0.94;
        palma_draw_angle = palma_lunge_start_angle;

        if (hp == 2) {
            hp = 1;
            stored_hp = 2;
        } else {
            hp = 1;
            stored_hp = 1;
        }
    }
}

// --- Mouvement normal ---
else {
    mask_index = spr_mask_palma;
    palma_lunge_progress = 0;

    if (palma_land_squash_timer > 0) {
        palma_land_squash_timer -= 1;
        palma_draw_xscale = lerp(palma_draw_xscale, 1.10, 0.18);
        palma_draw_yscale = lerp(palma_draw_yscale, 0.92, 0.18);
    } else {
        palma_draw_xscale = lerp(palma_draw_xscale, 1, 0.20);
        palma_draw_yscale = lerp(palma_draw_yscale, 1, 0.20);
    }
    palma_draw_angle = lerp(palma_draw_angle, 0, 0.20);

    // Gravité
    yspd += grav;
    if (yspd > termVel) yspd = termVel;

    // Déplacement horizontal réduit. S'il tombe malgré l'anti-rebord, il glisse un peu.
    xspd = on_ground ? facing * 0.25 : facing * palma_fall_slide_speed;

    scr_enemy_collision();
    if (on_ground) {
        scr_enemy_turnaround();
    }

    // --- Animation ---
    
if (!on_ground) {
    // Personnage en l'air → saut
    sprite_index = spr_palma_jump_l;
    image_speed = 0.4;
} 
else if (xspd != 0) {
    // Personnage au sol et en mouvement → marche
    sprite_index = spr_palma_walk_l;
    image_speed = 0.3;
} 
else {
    // Idle
    sprite_index = spr_palma;
    image_speed = 0;
    image_index = 0;
}

// --- Inversion du sprite selon la direction ---
image_xscale = facing * -1;


    // --- Détection de proximité pour lunge ---
    if (on_ground) {
        var _lunge_target = noone;
        var _best_dist = palma_lunge_sight_x + 1;
        var _palma_mid_y = (bbox_top + bbox_bottom) * 0.5;
        var _candidate = instance_find(oPlayer, 0);

        if (_candidate != noone) {
            var _dx = (_candidate.x - x) * facing;
            var _dy = abs(((_candidate.bbox_top + _candidate.bbox_bottom) * 0.5) - _palma_mid_y);

            if (_dx > 0 && _dx <= palma_lunge_sight_x && _dy <= palma_lunge_sight_y && _dx < _best_dist) {
                _lunge_target = _candidate;
                _best_dist = _dx;
            }
        }

        _candidate = instance_find(oDonkey_kong, 0);
        if (_candidate != noone) {
            var _dx_dk = (_candidate.x - x) * facing;
            var _dy_dk = abs(((_candidate.bbox_top + _candidate.bbox_bottom) * 0.5) - _palma_mid_y);

            if (_dx_dk > 0 && _dx_dk <= palma_lunge_sight_x && _dy_dk <= palma_lunge_sight_y && _dx_dk < _best_dist) {
                _lunge_target = _candidate;
                _best_dist = _dx_dk;
            }
        }

        if (_lunge_target != noone) {
            state = 1;
            lungetimer = palma_lunge_charge_time;
            palma_draw_angle = 0;
            palma_draw_xscale = 1;
            palma_draw_yscale = 1;
        }
    }
}
