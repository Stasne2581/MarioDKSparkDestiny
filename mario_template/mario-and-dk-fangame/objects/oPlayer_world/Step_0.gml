scr_online_ensure_actor_instances();

if (scr_online_apply_remote_actor_state(id, "mario")) {
    exit;
}

if (variable_global_exists("floor_limit_transition_active") && global.floor_limit_transition_active) {
    xspd = 0;
    yspd = 0;
    global.height_player_z = z;
    exit;
}

if (variable_global_exists("start_menu_active") && global.start_menu_active) {
    xspd = 0;
    yspd = 0;
    global.height_player_z = z;
    exit;
}

if (variable_global_exists("start_menu_release_lock") && global.start_menu_release_lock > 0) {
    global.start_menu_release_lock--;
    xspd = 0;
    yspd = 0;
    global.height_player_z = z;
    exit;
}

if (variable_global_exists("world_map_paused") && global.world_map_paused) {
    xspd = 0;
    yspd = 0;
    global.height_player_z = z;
    exit;
}

if (variable_global_exists("level_entry_menu_active") && global.level_entry_menu_active) {
    xspd = 0;
    yspd = 0;
    global.height_player_z = z;
    exit;
}

if (scr_dialogue_is_active()) {
    xspd = 0;
    yspd = 0;
    global.height_player_z = z;
    sprite_index = (facing == 1) ? mario_idle_world : mario_idle_l_world;
    image_speed = 0;
    exit;
}

// Map view toggle
if (scr_bind_map_pressed()
    && (!variable_global_exists("start_menu_active") || !global.start_menu_active)
    && (!variable_global_exists("world_map_paused") || !global.world_map_paused)
    && (!variable_global_exists("level_entry_menu_active") || !global.level_entry_menu_active)) {
    global.map_view_active = !global.map_view_active;
}

// Freeze during map view
if (variable_global_exists("map_view_active") && global.map_view_active) {
    xspd = 0;
    yspd = 0;
    global.height_player_z = z;
    sprite_index = (facing == 1) ? mario_idle_world : mario_idle_l_world;
    image_speed = 0;
    exit;
}

// 1️⃣ Inputs
if (scr_multiplayer_active()) {
    coop_player_slot = scr_coop_actor_input_slot("mario");
    scr_multiplayer_apply_player_input(coop_player_slot, "mario");
}

movements_and_inputs();

// 2️⃣ Déplacement futur
var nx = x + xspd;
var ny = y + yspd;

// 3️⃣ Collision en fonction de la couche
var layer_obj = oWall;

if (global.collisions_layer == 0) {
    layer_obj = oWall;
    
} else if (global.collisions_layer == 1) {
    layer_obj = oWall_event_world1;
} else if (global.collisions_layer == 2) {
    layer_obj = oWall_2;
}

// --- Déplacement horizontal
if (!place_meeting(nx, y, layer_obj)
    && !scr_world_floor_blocks_player_at(id, nx, y)
    && !scr_world_qblock_blocks_player_at(id, nx, y)) {
    x = nx; // pas de collision → bouge sur X
} else {
    xspd = 0;
}

// --- Déplacement vertical
if (!place_meeting(x, ny, layer_obj)
    && !scr_world_floor_blocks_player_at(id, x, ny)
    && !scr_world_qblock_blocks_player_at(id, x, ny)) {
    y = ny; // pas de collision → bouge sur Y
} else {
    yspd = 0;
}

scr_world_player_unstuck_from_wall(96, 2);

// 5️⃣ Hauteur / saut
mario_jump();
scr_world_qblock_try_hit_from_actor(id);
mario_animations();
scr_online_send_actor_state("mario", id);
