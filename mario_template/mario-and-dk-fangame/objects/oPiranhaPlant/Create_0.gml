sprite_index = piranha_plant_bite;
image_speed = 0.4;

if (!variable_instance_exists(id, "pipe_direction")) pipe_direction = "down";
if (!variable_instance_exists(id, "pipe_owner")) pipe_owner = noone;

var _pipe_dir = scr_pipe_dir(pipe_direction);
emerge_x = _pipe_dir.x;
emerge_y = _pipe_dir.y;

if (pipe_owner != noone && instance_exists(pipe_owner)) {
    var _p = pipe_owner;
    switch (string_lower(string(pipe_direction))) {
        case "down":
            home_y = _p.bbox_bottom;
            target_y = _p.bbox_top;
            home_x = x;
            target_x = x;
            break;
        case "up":
            home_y = _p.bbox_top;
            target_y = _p.bbox_bottom;
            home_x = x;
            target_x = x;
            break;
        case "left":
            home_x = _p.bbox_left;
            target_x = _p.bbox_right;
            home_y = y;
            target_y = y;
            break;
        case "right":
            home_x = _p.bbox_right;
            target_x = _p.bbox_left;
            home_y = y;
            target_y = y;
            break;
    }
} else {
    home_x = x;
    home_y = y;
    target_x = x;
    target_y = y;
}

move_speed = 1.2;

state = "hidden";
x = home_x;
y = home_y;
wait_timer = max(1, round(3 * room_speed));
is_dead = false;
hp = 1;

switch (string_lower(string(pipe_direction))) {
    case "up":
        image_angle = 180;
        break;
    case "left":
        image_angle = 90;
        break;
    case "right":
        image_angle = -90;
        break;
    default:
        image_angle = 0;
        break;
}
