var _cam = view_camera[0];
if (_cam < 0) exit;

var _cvx = camera_get_view_x(_cam);
var _cvy = camera_get_view_y(_cam);
var _cvw = camera_get_view_width(_cam);
var _cvh = camera_get_view_height(_cam);

rain_left = _cvx - spawn_margin;
rain_top = _cvy - spawn_margin;
rain_width = _cvw + spawn_margin * 2;
rain_height = _cvh + spawn_margin * 2;

if (!rain_inited) {
    rain_inited = true;
    for (var i = 0; i < drop_count; i++) {
        drop_x[i] = rain_left + random(rain_width);
        drop_y[i] = rain_top + random(rain_height);
        drop_speed[i] = speed_min + random(speed_max - speed_min);
        drop_wind[i] = -(0.3 + random(wind));
    }
}

var _bottom = rain_top + rain_height;

for (var i = 0; i < drop_count; i++) {
    var _px = drop_x[i];
    var _py = drop_y[i];
    drop_x[i] += drop_wind[i];
    drop_y[i] += drop_speed[i];

    if (!bg_mode && (collision_line(_px, _py, drop_x[i], drop_y[i], oWall, false, true) != noone
        || collision_line(_px, _py, drop_x[i], drop_y[i], oSlope, false, true) != noone
        || collision_line(_px, _py, drop_x[i], drop_y[i], oSlope_l, false, true) != noone
        || collision_line(_px, _py, drop_x[i], drop_y[i], oSlope_r, false, true) != noone))
    {
        var _num = 2 + irandom(1);
        for (var p = 0; p < _num; p++) {
            if (splash_count >= 128) break;
            splash_x[splash_count] = drop_x[i];
            splash_y[splash_count] = drop_y[i];
            splash_spawn_y[splash_count] = drop_y[i];
            splash_vx[splash_count] = choose(-1, 1) * irandom_range(1, 3);
            splash_vy[splash_count] = -(irandom_range(1, 4));
            splash_life[splash_count] = 0;
            splash_active[splash_count] = true;
            splash_bounced[splash_count] = 0;
            splash_count++;
        }
        drop_x[i] = rain_left + random(rain_width);
        drop_y[i] = rain_top - random(rain_height) * 0.2;
        continue;
    }

    if (drop_y[i] > _bottom || drop_x[i] < rain_left) {
        drop_x[i] = rain_left + random(rain_width);
        drop_y[i] = rain_top - random(rain_height) * 0.2;
    }
}

if (!bg_mode) {
    for (var i = 0; i < splash_count; i++) {
        if (!splash_active[i]) continue;
        splash_x[i] += splash_vx[i];
        splash_vy[i] += 0.4;
        splash_y[i] += splash_vy[i];
        splash_life[i]++;

        if (splash_vy[i] > 0 && splash_y[i] >= splash_spawn_y[i] && splash_bounced[i] < 1) {
            splash_y[i] = splash_spawn_y[i];
            splash_vy[i] = -(abs(splash_vy[i]) * 0.35);
            splash_vx[i] *= 0.5;
            splash_bounced[i]++;
        }

        if (splash_life[i] > 30 || splash_bounced[i] >= 1 && splash_vy[i] > 0) {
            splash_active[i] = false;
        }
    }
}
