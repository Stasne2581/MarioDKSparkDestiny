// Mouvement
xspd = -1; // Commence vers la gauche
yspd = 0;
grav = 0.275;
termVel = 8;
facing = -1;
on_ground = false;
collected = false;

// Même animation souple que le champignon normal.
mushroom_anim_timer = irandom(59);
mushroom_anim_cycle = 72;
mushroom_anim_squash = 0;
mushroom_anim_stretch = 0;
mushroom_anim_lean = 0;
mushroom_anim_bob = 0;
