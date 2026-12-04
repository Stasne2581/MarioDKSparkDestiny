if ((variable_global_exists("is_paused") && global.is_paused)
    || (variable_global_exists("is_freeze") && global.is_freeze)) exit;

if (is_dead) {
    image_alpha -= 0.08;
    if (image_alpha <= 0) instance_destroy();
    exit;
}

var _xspd = facing * move_speed;

if (place_meeting(x + _xspd, y, oWall) || place_meeting(x + _xspd, y, Brick_block)) {
    while (!place_meeting(x + sign(_xspd), y, oWall)
        && !place_meeting(x + sign(_xspd), y, Brick_block)) {
        x += sign(_xspd);
    }
    facing *= -1;
    eye_dir *= -1;
}

x += facing * move_speed;
roll_angle -= facing * roll_speed;

eye_left_angle += eye_speed * eye_dir;
eye_right_angle += (360 - eye_speed) * eye_dir;
