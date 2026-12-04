//particules create
global.ps_move = part_system_create();
part_system_depth(global.ps_move, -100);
global.current_level = 0; // valeur par défaut


// Détection plateforme (manuel)
global.isSwitch = (os_type == os_switch);

// Mets true pour forcer les contrôles tactiles avec joystick/boutons.
// Sur un export Android, ils restent actifs automatiquement.
on_android = false;
global.on_android = on_android || (os_type == os_android);




// sauvegarde des nivos
persistent = true;

// Initialisation des variables globales si non encore créées
if (!variable_global_exists("level_names")) {
    global.level_names = ["level_1_1__1", "Level_1_2__1", "Room1_3"];
    global.level_completed = [false, false, false];
    global.level_stars = [0, 0, 0];
}

// Crée le slot de sauvegarde par défaut
if (!variable_global_exists("current_save_slot")) {
    global.current_save_slot = 1;
}

if (!variable_global_exists("save_slot")) {
    global.save_slot = global.current_save_slot;
}

if (global.isSwitch) {
    __save_get_switch_user_id();
}

if (variable_global_exists("current_save_slot")) {
    if (os_type == os_switch) {
        load_game_switch(global.current_save_slot);
    } else {
        load_game(global.current_save_slot);
    }
}

scr_prefetch_common_sprites();
instance_destroy();


