// ─────────────── MOVEMENT ───────────────
moveDir = 0;
moveSpd = 0.5;
xspd = 0;
yspd = 0;
maxSpd = 10;
acceleration = 0.01;
walk_speed = 5;
can_move = true
landing_timer = 0;
global.is_freeze = false
gp_vib = false
global.vib_dg = false

// ─────────────── JUMPING ───────────────
canJump = 0;               // >0 si Mario peut sauter
grav = 0.0005;
gravity_normal = 0.30;
gravity_water = 0.035;
water_surface_jump_spd = -5.4;
water_swim_stroke_spd = -1.8;
water_swim_max_up_spd = -2.8;
water_swim_hold_force = 0.12;
water_swim_hold_max_up_spd = -1.25;
swim_anim_speed = 0.28;
swim_anim_playing = false;
termVel = 8;
jspd = -7;
jump_timer = 0;
max_jump_frames = room_speed * 1; // durée max du saut prolongé
jumpKeyPressed = false;
stomp_bounce_pending = false;

// ─────────────── PLAYER STATE ───────────────
hp = 3;
hpmax = 3;
invincible = false;
inv_duration = 180;       // 3 secondes
inv_timer = 0;
damage_timer = 0;
hp_old = hp;
is_taking_damage = false;
mario_is_controlled = true;
coop_player_slot = scr_multiplayer_active() ? scr_coop_actor_input_slot("mario") : 1;
coop_squash_timer = 0;
coop_squash_duration = 14;
player_control = true;
global.player_hp = hp;
global.player_hpmax = hpmax;
global.player_dead = false;
global.player_hurt_freeze_timer = 0;
global.player_hurt_freeze_frames = max(1, round(room_speed * 0.7));
global.player_death_pending = false;
global.player_death_timer = 0;
global.player_death_life_lost = false;
global.player_death_transition_delay = 0;
global.player_death_restart_delay = max(1, round(room_speed * 5));
global.player_death_transition_active = false;
global.player_death_transition_image = 0;
global.player_death_transition_speed = 0.45;
global.life_bar_shake_timer = 0;
global.life_bar_shake_power = 0;
global.player_damage_backdrop_alpha = 0.35;

// ─────────────── ANIMATION ───────────────
jump_state = "idle";      // idle, jump_start, jump_hold, fall, land
going_left = false;
anim_going_left = going_left;
last_going_left = false;
last_sprite = noone;
is_crouching = false;
crouch_anim_playing = false;
is_slope_sliding = false;
is_crouch_sliding = false;
slope_slide_anim_timer = 0;
slope_support_timer = 0;
crouch_jump_momentum_x = 0;
crouch_jump_momentum_timer = 0;
jump_freeze_timer = 0;
jump_freeze_done = false;
geyser_support_timer = 0;
global.vibration_timer = 0


// ─────────────── WALL JUMP ───────────────
wall_jump_hspd = 3;
wall_jump_jspd = -4.5;
wall_jump_return_block_timer = 0;
wall_jump_return_dir = 0;
is_wall_sliding = false;
wall_jump_timer = 0;
wall_jump_cooldown = 0;
walljump_freeze_timer = 0;
walljump_freeze_done = false;
wall_jump_anim_timer = 0;


// ─────────────── DASH / SKID ───────────────
skid_timer = 0;
skid_duration = room_speed * 2; // 2 secondes
is_skidding = false;
skid_saved_speed = 0;
skid_dir = 0;
skid_decel = 0.0005; // vitesse de freinage (plus petit = plus glissant)
skid_targetDir = 0;
mario_is_sprinting = false;
skid_decel = 0.25;   // freinage (augmente = skid plus court)
state_skid = false
skid_saved_speed = 0;
skid_dir = 0;


// ─────────────── SPRINT / MOVE SOUNDS ───────────────
sprint_sound_played = false;
move_sfx = -1;
move_sfx_sound = -1;
sprint_full_charge_timer = 0;
sprint_full_charge_frames = max(1, round(room_speed * 3));
sprint_pre_max_speed = 2.72;
sprint_full_max_speed = 3;
sprint_full_speed_ready = false;
sprint_full_speed_snap_done = false;
sprint_full_charge_dir = 0;

// ─────────────── MAX SPEED TRAIL ───────────────
speed_trail_enabled = true;
speed_trail_frames = [];
speed_trail_timer = 0;
speed_trail_min_speed = 2.7;
speed_trail_spawn_interval = 5;
speed_trail_life = 20;
speed_trail_max_frames = 6;
speed_trail_alpha = 0.42;
speed_trail_colour = make_color_rgb(255, 150, 150);

// ─────────────── COIN / LIFE ───────────────
coins = global.coins
life = global.life;

var _level_run_index = get_level_index();
if (_level_run_index >= 0) {
    global.current_level = _level_run_index;

    var _new_level_run = !variable_global_exists("level_run_room")
        || global.level_run_room != room
        || (variable_global_exists("level_run_finished") && global.level_run_finished);

    if (_new_level_run) {
        global.level_run_room = room;
        global.level_run_level_index = _level_run_index;
        global.level_run_coin_start = global.coins;
        global.level_run_deaths = 0;
        global.level_run_finished = false;
    }
}



// ─────────────── AIR ATTACK ───────────────
is_air_attacking = false;
air_attack_type = ""; // "ground_pound", "dive" ou "water_dive"
ground_pound_timer = 0;
dive_move_remaining = 0;
dive_speed = 8;
is_diving = false;
is_ground_pounding = false;
ground_pound_delay = room_speed * 0.5;
ground_pound_spin_ratio = 0.2;
ground_pound_spin_min_frames = max(20, round(room_speed * 0.3));
water_ground_pound_spin_ratio = 0.45;
water_ground_pound_spin_min_frames = max(32, round(room_speed * 0.55));
dive_initialized = false
dive_available = true;
dive_draw_angle = 0;
dive_target_angle = 0;
roll_draw_angle = 0;
dive_ground_slide = false;
dive_ground_slide_timer = 0;
dive_ground_slide_min_speed = 0.25;
dive_ground_slide_friction = 0.12;
slide_boost_jump = false;
dive_wall_jump_chain = false;
dive_wall_jump_used = false;
dive_wall_slide_no_jump = false;
ground_pound_boost_active = false;
ground_pound_boost_timer = 0;
ground_pound_idle_duration = room_speed * 0.6;
ground_pound_boost_spd = -4;
ground_pound_draw_angle = 0;
ground_pound_resume_yspd = 0;
ground_pound_slow_yspd = 0;
ground_pound_recover_timer = 0;
ground_pound_recover_duration = 30;
ground_pound_resume_after_pause = false;
water_dive_hspd = 5;
water_dive_yspd = 0;
water_dive_duration = max(1, round(room_speed * 0.35));
water_dive_timer = 0;
water_dive_cooldown = 0;
water_dive_cooldown_duration = max(1, round(room_speed * 0.15));
water_ground_pound_grav = 0.28;
water_ground_pound_termvel = 4.5;

if (!variable_global_exists("audio_listener_ready")) global.audio_listener_ready = false;
if (!global.audio_listener_ready)
{
    audio_falloff_set_model(audio_falloff_linear_distance_clamped);
    audio_listener_orientation(0, 0, 1, 0, -1, 0);
    global.audio_listener_ready = true;
}

// ─────────────── BARREL ───────────────
in_barrel = false;
barrel_jump_speed = -12;
barrel_lock = 5;
barrel_cooldown = 0;
barrel_exit_delay = 6;
visible_before_barrel = true;
rolling_after_barrel = false;
barrel_sound_played = false;
barrel_exiting_sound_played = false;

// ─────────────── HELD OBJECTS ───────────────
held_shell = noone;

// ─────────────── HAMMER ───────────────
is_hammer_attacking = false;
hammer_timer = 0;
hammer_cooldown = 0;
hammer_freeze_timer = 0;
hammer_freezing = false;
hammer_freeze_timer2 = 0;
hammer_freezing2 = false;

// ─────────────── OTHER STATES ───────────────
down_key_pressed = false;
shoulder_r_pressed = false;
in_water = false;
is_leaf_powered = false;
leaf_flying = false;
leaf_flight_timer = 0;
coyote_timer = 0;
hit_from_ground_pound = false;

// ─────────────── TELEPORT / SECRET PASSAGE ───────────────
in_secret_passage = false;
mask_sprite = spr_round_mask;
mask_radius = sprite_width / 2;
secret_surface = -1;
going_left_follow = false;
tp_falling = false;
tp_target_y = 0;
dk_kong = noone;

// ─────────────── CHECKPOINT ───────────────
if (!variable_global_exists("checkpoint_active")) global.checkpoint_active = false;
if (!variable_global_exists("checkpoint_room")) global.checkpoint_room = noone;

var _checkpoint_ok = global.checkpoint_active
    && global.checkpoint_room == room
    && variable_global_exists("checkpoint_x")
    && variable_global_exists("checkpoint_y")
    && is_real(global.checkpoint_x)
    && is_real(global.checkpoint_y)
    && global.checkpoint_x >= -64
    && global.checkpoint_x <= room_width + 64
    && global.checkpoint_y >= -64
    && global.checkpoint_y <= room_height + 64;

if (_checkpoint_ok) {
    x = global.checkpoint_x;
    y = global.checkpoint_y - 16;

    if (variable_global_exists("checkpoint_coins")) global.coins = global.checkpoint_coins;
    if (variable_global_exists("checkpoint_coinss")) global.coinss = global.checkpoint_coinss;
    if (variable_global_exists("checkpoint_have_hammer")) global.have_hammer = global.checkpoint_have_hammer;
    if (variable_global_exists("checkpoint_leaf_powered")) is_leaf_powered = global.checkpoint_leaf_powered;
} else {
    x = xstart;
    y = ystart;
}

// ─────────────── TELEPORT / PIPE ───────────────
pipe_state = "none"; // "none", "anim_in", "anim_out"
pipe_target = "";

// ─────────────── INPUT BUFFER ───────────────
action_buffer = [];
buffer_size = 30;
facing_left = false;

// ─────────────── MISC ───────────────
delay_frames = 30;
global.showhitbox = false;

can_move = true;
canpasmove = false;



visible = true;
oPlayer.visible = visible;
global.oPlayeractive = true
if (scr_multiplayer_active()) {
    global.noDK = false;
    global.coop_level_spawn_sync_room = noone;
    coop_state = "alive";
    coop_state_timer = 0;
    coop_life_lost = false;
    hp = hpmax;
    hp_old = hp;
    image_alpha = 1;
    image_angle = 0;
    invincible = false;
    inv_timer = 0;
} else {
    global.noDK = instance_exists(oNoDK);
}
global.have_hammer = true
is_climbing = false;
climb_x = 0;
climb_y = 0;
climb_moving = false;
ground_pound_landing = false;
ground_pound_landing_timer = 0;
global.in_groundpound = false
global.jumpspd = -7


var slope_contact = scr_slope_get_player_contact(4);
var climb_card_floor_contact = scr_climb_card_minigame_floor_contact(id, 2);

global.on_ground = place_meeting(x, y + 1, oWall)
             || place_meeting(x, y + 1, Brick_block)
             || place_meeting(x, y + 1, oGeyser)
             || place_meeting(x, y + 1, Brick_block_piece)
             || place_meeting(x, y + 1, oQblock)
             || scr_player_is_on_semisolid(1)
            || !is_undefined(slope_contact)
            || !is_undefined(climb_card_floor_contact);

on_ground = global.on_ground;



// CREATE EVENT de oPlayer
wall_jump_active = false;

brake_sound = true
brake_dst = false

fall_dst = false;
