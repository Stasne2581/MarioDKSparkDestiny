function scr_barrel_direction_angle(_dir) {
    var d = string_upper(string(_dir));

    switch (d) {
        case "N": return 90;
        case "S": return 270;
        case "O":
        case "W": return 180;
        case "E": return 0;
        case "NE": return 45;
        case "NO":
        case "NW": return 135;
        case "SE": return 315;
        case "SO":
        case "SW": return 225;
    }

    return 90;
}

function scr_barrel_sprite_angle(_dir) {
    return scr_barrel_direction_angle(_dir) - 90;
}

function scr_barrel_solid_overlap() {
    return place_meeting(x, y, oWall)
        || place_meeting(x, y, Brick_block)
        || place_meeting(x, y, oGeyser)
        || place_meeting(x, y, Brick_block_piece)
        || place_meeting(x, y, oQblock)
        || place_meeting(x, y, oSemiSolid);
}

function scr_barrel_push_out_floor() {
    var _push = 96;
    while (scr_barrel_solid_overlap() && _push > 0) {
        y -= 1;
        _push--;
    }
}

function scr_barrel_finish_landing() {
    if (!rolling_after_barrel) return false;

    rolling_after_barrel = false;
    roll_draw_angle = 0;

    if (object_index == oPlayer) sprite_index = mario_idle;
    else if (object_index == oDonkey_kong) sprite_index = dk_idle;

    image_index = 0;
    image_speed = 0.2;
    scr_barrel_push_out_floor();
    yspd = 0;
    wanted_yspd = 0;
    on_ground = true;
    return true;
}

function scr_barrel(){
/// Step Event - BARREL LOGIC (oPlayer & oDonkey_kong)

var jump_pressed = (variable_global_exists("key_jump_pressed") && global.key_jump_pressed)
    || keyboard_check_pressed(vk_up)
    || scr_gamepad_button_check_pressed(gp_face1);

if (!variable_instance_exists(id, "barrel_current")) barrel_current = noone;
if (!variable_instance_exists(id, "barrel_auto_timer")) barrel_auto_timer = 0;

if (barrel_cooldown > 0) {
    barrel_cooldown--;
}

if (in_barrel) {
    if (barrel_current != noone && instance_exists(barrel_current)) {
        x = barrel_current.x;
        y = barrel_current.y;
    }

    barrel__exiting_sound_played = false;
    if (barrel_sound_played == false) {
        audio_play_sound(entering_barrel, 100, false);
        barrel_sound_played = true;
    }

    if (visible) {
        visible_before_barrel = visible;
        visible = false;
    }

    var _auto_fire = false;
    if (barrel_current != noone && instance_exists(barrel_current) && barrel_current.barrel_type == 2) {
        barrel_auto_timer++;
        _auto_fire = barrel_auto_timer >= max(1, round(barrel_current.auto_fire_seconds * room_speed));
    }

    if (jump_pressed || _auto_fire) {
        var _barrel = barrel_current;
        var _angle = -90;
        var _launch_speed = max(1, barrel_jump_speed * -1);
        var _break_after = false;

        if (_barrel != noone && instance_exists(_barrel)) {
            _angle = scr_barrel_direction_angle(_barrel.barrel_direction);
            _launch_speed = max(1, _barrel.barrel_launch_speed);
            _break_after = _barrel.barrel_type == 1;
        }

        in_barrel = false;
        rolling_after_barrel = true;

        grav = gravity_normal;
        xspd = lengthdir_x(_launch_speed, _angle);
        yspd = lengthdir_y(_launch_speed, _angle);

        barrel_cooldown = barrel_exit_delay;
        canJump = 0;
        jump_timer = 0;
        barrel_auto_timer = 0;
        barrel_current = noone;

        visible = visible_before_barrel;

        if (object_index == oPlayer) {
            sprite_index = facing_left ? mario_roll_l : mario_roll;
        } else if (object_index == oDonkey_kong) {
            sprite_index = dk_rolling;
        }
        image_index = 0;
        image_speed = 1;

        barrel_sound_played = false;
        roll_draw_angle = 0;
    audio_play_sound(exiting_barrel, 100, false);
        barrel__exiting_sound_played = true;

        if (_break_after && _barrel != noone && instance_exists(_barrel)) {
            with (_barrel) instance_destroy();
        }

        exit;
    } else {
        xspd = 0;
        yspd = 0;
        grav = 0;
    }

    exit;
}

if (rolling_after_barrel) {
    var _roll_dir = going_left ? 1 : -1;
    roll_draw_angle = roll_draw_angle + 20 * _roll_dir;
    if (roll_draw_angle >= 360) roll_draw_angle -= 360;
    if (roll_draw_angle < 0) roll_draw_angle += 360;

    if (place_meeting(x, y + 1, oWall)
        || place_meeting(x, y + 1, Brick_block)
        || place_meeting(x, y + 1, oGeyser)
        || place_meeting(x, y + 1, Brick_block_piece)
        || place_meeting(x, y + 1, oQblock)
        || place_meeting(x, y + 1, oSemiSolid)
        || place_meeting(x, y + 1, oWater)) {

        scr_barrel_finish_landing();
    }

    exit;
}

var barrel = instance_place(x, y, oEnterable_barrel_arrow);
if (barrel != noone && barrel_cooldown <= 0) {
    in_barrel = true;
    barrel_current = barrel;
    barrel_auto_timer = 0;

    xspd = 0;
    yspd = 0;
    grav = 0;
    canJump = 0;

    x = barrel.x;
    y = barrel.y;

    visible_before_barrel = visible;
    visible = false;

    exit;
}
}
