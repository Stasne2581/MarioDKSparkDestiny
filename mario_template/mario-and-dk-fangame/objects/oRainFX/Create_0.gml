if (!variable_global_exists("rain_instance_count")) global.rain_instance_count = 0;
if (!variable_global_exists("rain_bg_room")) global.rain_bg_room = -1;

if (global.rain_bg_room != room) {
    global.rain_bg_room = room;
    global.rain_instance_count = 0;
}

var _is_bg = (global.rain_instance_count >= 1);
global.rain_instance_count++;

if (_is_bg) {
    drop_count = 120;
    speed_min = 3;
    speed_max = 8;
    wind = 1.0;
    drop_x = array_create(drop_count);
    drop_y = array_create(drop_count);
    drop_speed = array_create(drop_count);
    drop_wind = array_create(drop_count);
    rain_inited = false;
    bg_mode = true;
} else {
    drop_count = clamp(round(drop_count), 40, 500);
    speed_min = max(1, speed_min);
    speed_max = clamp(speed_max, speed_min, 30);

    drop_x = array_create(drop_count);
    drop_y = array_create(drop_count);
    drop_speed = array_create(drop_count);
    drop_wind = array_create(drop_count);

    splash_x = array_create(128);
    splash_y = array_create(128);
    splash_vx = array_create(128);
    splash_vy = array_create(128);
    splash_life = array_create(128);
    splash_active = array_create(128);
    splash_spawn_y = array_create(128);
    splash_bounced = array_create(128);
    splash_count = 0;

    rain_inited = false;
    bg_mode = false;
    depth = -100000;

    instance_create_depth(x, y, -90000, oRainFX);
}
