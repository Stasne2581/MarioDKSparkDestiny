if (global.is_paused) {
    image_speed = 0;
    exit;
}

if (global.is_freeze) {
    image_speed = 0;
    exit;
}

if (!variable_global_exists("on_off_state")) global.on_off_state = true;

if (is_dead) {
    yspd += 0.3;
    if (yspd > termVel) yspd = termVel;
    y += yspd;
    image_angle += 8;
    death_timer++;
    if (death_timer > room_speed * 2) instance_destroy();
    exit;
}

var _new_gravity_dir = global.on_off_state ? 1 : -1;
if (_new_gravity_dir != gravity_dir) {
    gravity_dir = _new_gravity_dir;
    yspd = 0;
    on_ground = false;
}

var p = noone;
var _mario = instance_find(oPlayer, 0);
if (_mario != noone && (!variable_instance_exists(_mario, "mario_is_controlled") || _mario.mario_is_controlled)) p = instance_place(x, y, oPlayer);

if (p == noone) {
    var _dk = instance_find(oDonkey_kong, 0);
    if (_dk != noone && variable_instance_exists(_dk, "dk_is_controlled") && _dk.dk_is_controlled) p = instance_place(x, y, oDonkey_kong);
}

if (p != noone) {
    var _normal_stomp = gravity_dir == 1 && p.yspd > 0 && p.y < y && p.bbox_bottom <= bbox_top + 10;
    var _ceiling_stomp = gravity_dir == -1 && p.yspd < 0 && p.y > y && p.bbox_top >= bbox_bottom - 10;

    if (_normal_stomp || _ceiling_stomp) {
        p.stomp_bounce_pending = true;
        is_dead = true;
        yspd = -5;
        scr_enemy_combo_register(p);
        exit;
    } else if (!p.invincible) {
        p.hp -= 1;
        p.invincible = true;
        p.inv_timer = p.inv_duration;
    }
}

image_xscale = -facing;
image_yscale = gravity_dir;
image_speed = 0.18;
xspd = facing * move_speed;

var _step = sign(xspd);
if (_step != 0) {
    if (place_meeting(x + xspd, y, oWall) || place_meeting(x + xspd, y, Brick_block)) {
        while (!place_meeting(x + _step, y, oWall) && !place_meeting(x + _step, y, Brick_block)) {
            x += _step;
        }

        facing *= -1;
        xspd = 0;
    }
}
x += xspd;

yspd += grav * gravity_dir;
yspd = clamp(yspd, -termVel, termVel);

var _pixel = 0.5 * sign(yspd);
if (_pixel != 0) {
    var _hit_vertical = place_meeting(x, y + yspd, oWall)
        || place_meeting(x, y + yspd, Brick_block)
        || (gravity_dir == 1 && place_meeting(x, y + yspd, oSemiSolid));

    if (_hit_vertical) {
        while (!place_meeting(x, y + _pixel, oWall)
        && !place_meeting(x, y + _pixel, Brick_block)
        && !(gravity_dir == 1 && place_meeting(x, y + _pixel, oSemiSolid))) {
            y += _pixel;
        }

        yspd = 0;
        on_ground = true;
    } else {
        on_ground = false;
    }
}

y += yspd;
