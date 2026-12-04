if (global.is_paused) {
    image_speed = 0;
    exit;
}

if (global.is_freeze) {
    image_speed = 0;
    exit;
}

if (is_dead) {
    yspd += 0.3;
    if (yspd > termVel) yspd = termVel;
    y += yspd;
    image_angle += 8;
    death_timer++;
    if (death_timer > room_speed * 2) instance_destroy();
    exit;
}

if (shield_hit_by_dk) {
    shield_hit_by_dk = false;

    if (shield_active) {
        shield_active = false;
        sprite_index = spr_shield_enemy_broken;
        image_speed = 0.25;
        audio_play_sound(enemy_hit_sfx, 1, false);
    } else {
        is_dead = true;
        yspd = -5;
        var _shield_hit_actor = variable_instance_exists(id, "shield_hit_actor") ? shield_hit_actor : noone;
        scr_enemy_combo_register(_shield_hit_actor);
        exit;
    }
}

var p = noone;
var _mario = instance_find(oPlayer, 0);
if (_mario != noone && (!variable_instance_exists(_mario, "mario_is_controlled") || _mario.mario_is_controlled)) p = instance_place(x, y, oPlayer);

if (p == noone) {
    var _dk = instance_find(oDonkey_kong, 0);
    if (_dk != noone && variable_instance_exists(_dk, "dk_is_controlled") && _dk.dk_is_controlled) p = instance_place(x, y, oDonkey_kong);
}

if (p != noone) {
    var _prev_bottom = p.bbox_bottom - max(0, p.yspd);
    var _stomp = p.yspd > 0 && p.y < y && (_prev_bottom <= bbox_top + 10 || p.bbox_bottom <= bbox_top + 10);

    if (_stomp) {
        p.stomp_bounce_pending = true;

        if (!shield_active) {
            is_dead = true;
            yspd = -5;
            scr_enemy_combo_register(p);
            exit;
        } else if (!hit_sfx_played) {
            audio_play_sound(koopa_bounce, 1, false);
            hit_sfx_played = true;
        }
    } else if (!p.invincible) {
        p.hp -= 1;
        p.invincible = true;
        p.inv_timer = p.inv_duration;
    }
} else {
    hit_sfx_played = false;
}

sprite_index = shield_active ? spr_shield_enemy : spr_shield_enemy_broken;
image_speed = shield_active ? 0.15 : 0.25;
image_xscale = -facing;
xspd = facing * move_speed;
yspd += grav;
if (yspd > termVel) yspd = termVel;

scr_enemy_collision();
scr_enemy_turnaround();
