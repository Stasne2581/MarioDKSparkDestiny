// oDonkey_kong - Create

// follow delay (frames)
delay_frames = 15; // 30 frames = 1s si room_speed = 30; ajuste si besoin

// physique / movement (valeurs proches de oPlayer)
moveSpd = 2;
maxSpd = 4;
grav = 0.275;
termVel = 8;
jspd = -7;

xspd = 0;
yspd = 0;
on_ground = false;

facing_left = false;

// nommage/sprites (remplace par tes sprites si nécessaire)
spr_idle = dk_idle;    // <- change si nécessaire
spr_walk = dk_walk;
spr_run  = dk_run;

// sécurité
_follow_enabled = true;

dk_is_controlled = false
coop_player_slot = scr_multiplayer_active() ? scr_coop_actor_input_slot("dk") : 2;
coop_squash_timer = 0;
coop_squash_duration = 14;

hp = 3;                    // Points de vie
invincible = false;
inv_duration = 180; // 3 secondes (60 FPS)
inv_timer = 0;
hpmax = 3

// Animation
jump_state = "idle"; // idle, jump_start, jump_hold, fall, land

going_left = false;


wall_jump_hspd = 5;      // Exemple de vitesse horizontale pour le wall jump
wall_jump_jspd = -5;     // Exemple de vitesse verticale pour le wall jump
is_wall_sliding = false;
wall_jump_cooldown = 0;
wall_jump_cooldown = 0;



coins = 0
life = 0

is_ground_pounding = false;
is_dive_attacking = false;
ground_pound_timer = 0;

dive_move_remaining = 0;  // pixels restant à parcourir pendant le dive
dive_speed = 2;           // vitesse de déplacement par frame
is_diving = false;        // état Dive actif ou non

is_ground_pounding = false;
ground_pound_timer = 0;
ground_pound_delay = room_speed * 0.5; // 0.5 secondes

is_diving = false;
dive_move_remaining = 0;
dive_speed = 4;

down_key_pressed = false;
shoulder_r_pressed = false;// pour détecter le 1er appui

is_skidding = false;
skid_friction = 2; // plus petit = glisse plus longtemps

in_water = false;
is_leaf_powered = false;
leaf_flying = false;
leaf_flight_timer = 0;

gravity_normal = 0.25;
gravity_water = 0.05;
damage_timer = 0; // Compteur pour le délai d'immobilité
hp_old = hp;
is_taking_damage = false;
if (variable_global_exists("player_hp")) {
    hp = global.player_hp;
    hp_old = hp;
}
is_crouching = false;   // Le joueur est en position basse
crouch_anim_playing = false; // L’animation d’entrée est en cours

// Par défaut pas de téléportation
if (!variable_global_exists("tp_target")) {
    global.tp_target = "";
}

pipe_state = "none"; // "none", "anim_in", "anim_out"
pipe_target = "";

last_sprite = noone;
move_sfx = -1;        // identifiant du canal en cours
move_sfx_sound = -1;  // garde en mémoire quel son est joué

sprint_sound_played = false;

player_control = true;        // Mario est contrôlé au départ
action_buffer = [];           // Pour stocker les actions de Mario
buffer_size = 30;             // Nombre de frames de retard pour DK
facing_left = false;          // Direction initiale

// --- Air Attack ---
is_air_attacking = false;    // true si Ground Pound ou Dive actif
air_attack_type = "";        // "ground_pound" ou "dive"
ground_pound_timer = 0;      // temps de suspension avant la chute
dive_move_remaining = 0;     // distance horizontale restante du Dive
dive_speed = 8;              // vitesse horizontale du Dive
down_key_pressed = false;    // pour détecter le premier appui

// Variables pour Wall Jump
wall_jump_cooldown = 0;   // cooldown pour éviter double wall jump
wall_jump_timer = 0;      // timer pour maintenir propulsion horizontale
hp_old = hp;
sprint_sound_played = false;
is_skidding = false;
jump_state = "idle";

// Donkey Kong - Create Event
// --- Variables de roulade ---
is_rolling = false;
roll_timer = 0;
roll_speed = 0; // vitesse temporaire de roulade
roll_friction = 0.25; // plus la valeur est grande, plus il ralentit vite

coyote_timer = 0;

mario_is_controlled = true

last_going_left = false;

walk_speed = 3; // ou la vitesse que tu veux

jumpKeyPressed = false;
sprintKeyPressed = false;
moveDir = 0;

jump_timer = 0;               // compteur pour saut prolongé
max_jump_frames = room_speed * 0.25; // durée max du saut prolongé (ex: 0.25 sec)

in_barrel = false;
barrel_jump_speed = -12; // force de propulsion (ajuste)
barrel_lock = 5;
barrel_cooldown = 0;
barrel_exit_delay = 6; // frames
visible_before_barrel = true; // pour stocker l’état initial
rolling_after_barrel = false;
barrel_sound_played = false;
barrel_exiting_sound_played = false;

tp_falling = false;
tp_target_y = 0;

mario_bros = noone;

can_move_dk = true
canJump = true
// Rework DK movement / actions
moveSpd = 2.5;
walk_speed = moveSpd;
maxSpd = moveSpd;
gravity_normal = 0.25;
gravity_water = 0.035;
grav = gravity_normal;
water_surface_jump_spd = -5.4;
water_swim_stroke_spd = -1.8;
water_swim_max_up_spd = -2.8;
water_swim_hold_force = 0.12;
water_swim_hold_max_up_spd = -1.25;
water_surface = false;
water_full = false;
was_in_water = false;
is_climbing = false;
climb_x = 0;
climb_y = 0;
wanted_xspd = 0;
wanted_yspd = 0;
wall_jump_active = false;
wall_jump_dir = 0;
wall_jump_hspd = 5;
wall_jump_jspd = -2.5;
ground_pound_landing = false;
ground_pound_landing_timer = 0;
ground_pound_idle_duration = room_speed * 0.6;
ground_pound_boost_spd = -4;
ground_pound_resume_yspd = 0;
ground_pound_slow_yspd = 0;
ground_pound_recover_timer = 0;
ground_pound_resume_after_pause = false;
dive_initialized = false;
dive_available = true;
water_dive_timer = 0;
air_attack_type = "";
is_air_attacking = false;
is_diving = false;
stomp_bounce_pending = false;

is_punching = false;
dk_punch_timer = 0;
dk_punch_cooldown = 0;
dk_punch_hit_done = false;
dk_punch_type = "front";
dk_punch_hit_frame = 0;

is_rolling = false;
roll_timer = 0;
roll_speed = 0;
roll_dir = 1;
roll_peak_speed = moveSpd * 1.85;
roll_coyote_duration = max(1, round(room_speed * 0.7));
roll_coyote_timer = 0;
roll_jump_used = false;

dk_launch_aiming = false;
dk_launch_angle = 0;
dk_launch_angle_dir = 1;
dk_launch_power = 5.8;
dk_launch_locked_left = going_left;
dk_launch_slow_factor = 0.35;
dk_launch_waiting_mario = false;
dk_launch_wait_timer = 0;
dk_waiting_for_mario_land = false;
dk_wait_x = x;
dk_wait_y = y;
dk_hanging = false;
dk_hang_zone = noone;
dk_hang_move_speed = 1.5;
dk_hang_no_grav_timer = 0;
dk_hang_cooldown = 0;
dk_hang_trans_cooldown = 0;
dk_hang_t = 0.5;

if (scr_multiplayer_active()) {
    hp = hpmax;
    hp_old = hp;
    image_alpha = 1;
    image_angle = 0;
    visible = true;
    coop_state = "alive";
    coop_state_timer = 0;
    coop_life_lost = false;
    invincible = false;
    inv_timer = 0;
}
