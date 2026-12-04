// === Liste des niveaux ===
// ⚠️ Remplace les noms par les noms exacts de tes rooms
global.level_names = [
    "level_1_1__1",
    "Level_1_2__1"
];

// === Données associées ===
if (!variable_global_exists("level_completed")) {
    global.level_completed = array_create(array_length(global.level_names), false);
    global.level_stars = array_create(array_length(global.level_names), 0);
}

// Slot de sauvegarde courant (par défaut)
if (!variable_global_exists("current_save_slot")) global.current_save_slot = 1;

// === Détection pour tester la complétion d’un niveau
if (keyboard_check_pressed(ord("T"))) {

    // Nom de la room actuelle en string
    var current_level = string(room_get_name(room));

    // Cherche l’index du niveau dans la liste
    var level_index = -1;
    for (var i = 0; i < array_length(global.level_names); i++) {
        if (global.level_names[i] == current_level) {
            level_index = i;
            break;
        }
    }

    if (level_index != -1) {
        // Marque le niveau comme terminé
        global.level_completed[level_index] = true;
        global.level_stars[level_index] = max(global.level_stars[level_index], 3); // exemple 3 étoiles

        // Sauvegarde
        if (os_type == os_switch) {
            save_game_switch(global.current_save_slot);
        } else {
            save_game(global.current_save_slot);
        }
    }
}


// oGameController Create Event
if (!global.save_loaded) {
    if (os_type == os_switch) {
        load_game_switch(global.current_save_slot);
    } else {
        load_game(global.current_save_slot);
    }
    global.save_loaded = true; // empêche de recharger la sauvegarde à chaque step
}
