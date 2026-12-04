moverDir = 0;
moveSpd = 1.5;
coop_player_slot = scr_multiplayer_active() ? scr_coop_actor_input_slot("mario") : 1;

xspd = 0;
yspd = 0;
jumpsound = false
facing = 1;
on_ground_z = true;
global.height_player_z = 499;
global.collisions_layer = 0;
floor_to_player_z = 200;
floor_height_step_margin = 2;
floor_height_step_ready = false;
// collision layer (hauteur du sol)
ground_z = global.height_player_z;
// --- Z SYSTEM ---
z = global.height_player_z;          // hauteur actuelle
zspd = 0;       // vitesse verticale
zgrav = 0.2;    // gravité
zjump = 4;      // force saut


jump_move_t = 0;
jump_move_duration = 30;
jump_move_spd = 0;
jump_target_offset = 20;

jump_cooldown = 0;

is_jumping = false;
jump_timer = 0;
jump_duration = 160;

jump_start_x = 0;
jump_start_y = 0;
jump_start_z = 0;

jump_target_x = 0;
jump_target_y = 0;
jump_target_z = 0;

jump_height = 10; // hauteur de l’arc

var _world_jump_bind = variable_global_exists("bind_world_jump") ? global.bind_world_jump : ord("Z");
if (_world_jump_bind >= 1000) {
    world_jump_wait_release = scr_gamepad_button_check(_world_jump_bind - 1000);
} else {
    world_jump_wait_release = keyboard_check(_world_jump_bind);
}

if (!world_jump_wait_release) {
    world_jump_wait_release = scr_gamepad_button_check(gp_face1);
}

last_safe_x = x;
last_safe_y = y;
last_safe_z = z;

global.key_jump_pressed = false;
global.key_jump_held = false;
global.key_jump_released = false;
global.key_select = false;
global.world_map_paused = false;
global.is_paused = false;
scr_game_options_apply_audio(1);

global.world_map_shadows_enabled = true;
shadow_y_off_x = -4;
shadow_y_off_y = -89;

if (!instance_exists(oPostProcess)) {
    var _pp = instance_create_depth(0, 0, -1000000, oPostProcess);
    _pp.shader_mode = 3;
}

var _controls_obj = asset_get_index("oControls");
if (_controls_obj != -1 && !instance_exists(_controls_obj)) {
    instance_create_depth(0, 0, -1000000, _controls_obj);
}


var _pause_menu_obj = asset_get_index("oWorldMapPauseMenu");
if (_pause_menu_obj != -1 && !instance_exists(_pause_menu_obj)) {
    instance_create_depth(0, 0, -1000000, _pause_menu_obj);
}

if ((!variable_global_exists("start_menu_active") || !global.start_menu_active)
    && (!variable_global_exists("start_menu_completed") || global.start_menu_completed)) {
    scr_worldmap_music_ensure();
}

var _dk_world_obj = asset_get_index("oDonkey_kong_world");
if (_dk_world_obj != -1
    && (scr_multiplayer_active() || !variable_global_exists("noDK") || !global.noDK)
    && !instance_exists(_dk_world_obj)) {
    instance_create_layer(x, y, layer, _dk_world_obj);
}


// 1. Définir le format (doit correspondre à l'export de l'add-on)
vertex_format_begin();
vertex_format_add_position_3d();
vertex_format_add_normal();
vertex_format_add_color();
vertex_format_add_texcoord();
var _format = vertex_format_end();

// 2. Charger le fichier binaire de Blender
var _buffer = buffer_load("Untitled.buf");
model_blender = vertex_create_buffer_from_buffer(_buffer, _format);
buffer_delete(_buffer); // Libère la mémoire du buffer temporaire
