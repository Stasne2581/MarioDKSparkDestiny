/// --- oLevel_bubble Step Event ---

var lvl2 = instance_find(oLevel_bubble_2, 0);
var _level2_done = false;


if (variable_global_exists("start_menu_active") && global.start_menu_active) {
    exit;
}

if (variable_global_exists("world_map_paused") && global.world_map_paused) {
    exit;
}

if (variable_global_exists("world_map_level_entry_lock") && global.world_map_level_entry_lock > 0) {
    exit;
}

var level_index = -1;
for (var i = 0; i < array_length(global.level_names); i++) {
    if (global.level_names[i] == level_room) {
        level_index = i;
        break;
    }
}

if (level_index != -1) {
    // --- Lecture depuis le fichier de sauvegarde ---
    if (os_type == os_switch) {
        load_game_switch(global.current_save_slot);
    } else {
        load_game(global.current_save_slot);
    }

    if (variable_global_exists("level_completed") && is_array(global.level_completed) && array_length(global.level_completed) > 1) {
        _level2_done = (global.level_completed[1] == 2);
    } else if (lvl2 != noone && variable_instance_exists(lvl2, "level2done")) {
        _level2_done = lvl2.level2done;
    }

    // --- État visuel de la bulle ---
    if (global.level_completed[level_index] == 2) {
        image_index = 2; // niveau terminé
    } else if (_level2_done) {
        image_index = 1; // niveau débloqué
    } else {
        image_index = 0; // niveau verrouillé
    }
} else {
    image_index = 0; // niveau inconnu
}

// --- Collision avec le joueur pour lancer la transition ---
var _online_client = scr_online_gameplay_active() && global.online_role == "client";
if (!_online_client && _level2_done && !transition_started && scr_world_level_bubble_player_near(id, 96)) {
    if (scr_world_level_select_pressed()) {
        if (instance_exists(oWorldMapPauseMenu)) {
            global.level_entry_bubble_id = id;
            with (oWorldMapPauseMenu) {
                menu_open = true;
                menu_mode = "level_entry";
                bubble_id = other.id;
                menu_index = 0;
                menu_select_cooldown = 8;
                global.world_map_paused = true;
                global.is_paused = true;
            }
        }
    }
}

// --- Lecture de la transition ---
if (transition_started && !transition_finished) {
    transition_image += transition_speed;
    music_gain = max(0, music_gain - music_fade_speed);
    scr_game_options_apply_audio(music_gain);

    if (transition_image >= sprite_get_number(transition_sprite) - 1) {
        transition_finished = true;
        scr_game_options_apply_audio(0);
        audio_stop_all();
        global.checkpoint_active = false;
        global.coop_level_spawn_sync_room = noone;
        scr_online_sync_room_goto(target_room);
    }
}
