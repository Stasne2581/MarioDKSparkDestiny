var _pause_frames = max(0, round(room_speed * platform_pause_seconds));
var _speed = abs(platform_move_speed);
var _has_movement = (_speed > 0) && (platform_z_start != z_height_end);

if (_has_movement) {
    if (platform_z_pause_timer > 0) {
        platform_z_pause_timer--;
    } else {
        var _target = (platform_z_direction > 0) ? z_height_end : platform_z_start;
        var _dist = _target - platform_z_current;
        var _move = min(abs(_dist), _speed) * sign(_dist);

        platform_z_current += _move;

        if (abs(_target - platform_z_current) <= 0.001) {
            platform_z_current = _target;
            platform_z_direction *= -1;
            platform_z_pause_timer = _pause_frames;
        }
    }
} else {
    platform_z_current = platform_z_start;
}

z_height = platform_z_current;
height_ground_z = platform_z_current + platform_z_offset + platform_collision_z_offset;
z = height_ground_z;
image_alpha = platform_alpha;
