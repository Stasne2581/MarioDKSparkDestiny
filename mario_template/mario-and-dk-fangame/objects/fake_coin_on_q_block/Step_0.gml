y += vsp;
vsp += gravity;

life -= 1;
if (life <= 0) instance_destroy();
