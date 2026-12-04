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


if (!global.is_paused) {
    image_speed = 2;
}

var switchKey = keyboard_check_pressed(ord("C"));

if global.noDK = false {
    if (switchKey) controlled_oPlayer = !controlled_oPlayer;
}

// --- COMPORTEMENT APRÈS MORT ---
if (is_dead) {
    depth = 401
    // gravité
    yspd += 0.3;
    if (yspd > 8) yspd = 8;

    // mouvement vertical manuel
    y += yspd;

    // rotation fluide
    var target_angle = 20;
    image_angle = lerp(image_angle, target_angle, 0.15);

    if (abs(image_angle - target_angle) < 0.5) {
        image_angle = target_angle;
    }

    exit;
}


var p = noone;
var _mario = instance_find(oPlayer, 0);
if (_mario != noone && (!variable_instance_exists(_mario, "mario_is_controlled") || _mario.mario_is_controlled)) {
    p = instance_place(x, y - yspd, oPlayer);
}

if (p == noone) {
    var _dk = instance_find(oDonkey_kong, 0);
    if (_dk != noone && variable_instance_exists(_dk, "dk_is_controlled") && _dk.dk_is_controlled) {
        p = instance_place(x, y - yspd, oDonkey_kong);
    }
}

if (p != noone) {

    var player_feet = p.bbox_bottom;
    var goomba_top  = bbox_top;

    if (p.yspd > 0 && p.y < y && player_feet <= goomba_top + 6) {
        image_speed = 0;
        sprite_index = spr_goomba_dead;
        yspd = -5; // impulse vers le haut
        is_dead = true;
        
        alarm[0] = 180;

        p.stomp_bounce_pending = true;
        

        if (!hit_sfx_played) {
            scr_enemy_combo_register(p);
            time_dispawn = room_speed * 2;
            hit_sfx_played = true;
        }
    }
    else if (!p.invincible) {
        p.hp -= 1;
        p.invincible = true;
        p.inv_timer = p.inv_duration;
    }
}





// ─────────────
// GOOMBA VIVANT
// ─────────────
xspd = facing * 0.5;
yspd += grav;
if (yspd > termVel) yspd = termVel;
    





scr_enemy_collision();
scr_enemy_turnaround();
