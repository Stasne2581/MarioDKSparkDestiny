function legacy_save_game_json(){
/// save_game
// Sauvegarde les données du slot courant (global.current_save_slot)

// --- Initialisation des globals si nécessaire ---
if (!variable_global_exists("level_names")) global.level_names = ["Room1_1","Room1_2","Room1_3"];
if (!variable_global_exists("level_completed")) global.level_completed = [false,false,false];
if (!variable_global_exists("level_stars")) global.level_stars = [0,0,0];
if (!variable_global_exists("current_save_slot")) global.current_save_slot = 1;

// --- Créer la struct pour les niveaux ---
var levels_struct = {}; // ⚡ struct, PAS ds_map

// --- Ajouter les niveaux ---
for (var i = 0; i < array_length(global.level_names); i++)
{
    var level_name = global.level_names[i];
    levels_struct[? level_name] = {
        "completed": global.level_completed[i],
        "stars": global.level_stars[i]
    };
}

// --- Struct principale pour la sauvegarde ---
var save_struct = { "levels": levels_struct };

// --- Convertir en JSON ---
var json = json_encode(save_struct);

// --- Écrire dans le fichier ---
var file_name = "save_" + string(global.current_save_slot) + ".json";

if (os_type == os_switch) {
    __save_write_switch(file_name, json);
} else {
    __save_write(file_name, json);
}

// --- Message debug ---
show_debug_message("Sauvegarde réussie : " + file_name);








}
