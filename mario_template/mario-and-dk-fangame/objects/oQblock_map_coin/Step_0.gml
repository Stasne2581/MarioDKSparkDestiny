z += zspd;
zspd += zgrav;

rot += rot_speed;

life -= 1;
if (life <= fade_start) {
    alpha = max(0, life / fade_start);
}

if (life <= 0) {
    instance_destroy();
}
