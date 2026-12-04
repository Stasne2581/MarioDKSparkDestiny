z += zspd;
zspd += zgrav;

image_angle += rot_speed;

life -= 1;
if (life <= fade_start) {
    image_alpha = max(0, life / fade_start);
}

if (life <= 0) {
    instance_destroy();
}
