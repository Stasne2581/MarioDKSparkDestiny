xspd = 0;
yspd = 0;
grav = 0.275;
termVel = 8;
hp = 2;
stored_hp = 2;

is_dead = false;
death_timer = 0;

hit_sfx_played = false;

state = 0;
controlled_oPlayer = true;
lungetimer = 18;
lungewait = room_speed;
image_index = 0.4;
facing = -1; // ou 1 selon le sens initial
scr_enemy_turnaround();
x += facing * 1; // vitesse de déplacement (ex: 1 pixel/frame)

on_ground = false;
palma_lunge_charge_time = 18;
palma_lunge_wait_time = room_speed;
palma_lunge_speed = 2.15;
palma_lunge_jump = -2.65;
palma_lunge_sight_x = 72;
palma_lunge_sight_y = 30;
palma_lunge_slide_friction = 0.055;
palma_fall_slide_speed = 0.55;
palma_lunge_progress = 0;
palma_lunge_start_angle = 0;
palma_lunge_target_angle = 0;
palma_lunge_landed = false;
palma_land_squash_timer = 0;
palma_draw_angle = 0;
palma_draw_xscale = 1;
palma_draw_yscale = 1;
