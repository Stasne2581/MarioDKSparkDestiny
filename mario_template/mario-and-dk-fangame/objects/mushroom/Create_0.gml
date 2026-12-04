// create
xspd = -1; // Commence vers la gauche
yspd = 0;
grav = 0.275;
termVel = 8;
facing = -1;
collected = false; // pour savoir si le champi a été ramassé et jouer le son une fois
on_ground = false;

// Animation marche: squash au contact, stretch léger à la remontée, balancement de la tête.
mushroom_anim_timer = irandom(59);
mushroom_anim_cycle = 72;
mushroom_anim_squash = 0;
mushroom_anim_stretch = 0;
mushroom_anim_lean = 0;
mushroom_anim_bob = 0;
