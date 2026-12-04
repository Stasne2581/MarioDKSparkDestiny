// Chargement des vies depuis la sauvegarde
if (!variable_global_exists("current_save_slot")) global.current_save_slot = 1;
if (!variable_global_exists("life")) global.life = 5; // valeur par défaut
if (!variable_global_exists("coins")) global.coins = 0;
if (!variable_global_exists("coinss")) global.coinss = 0;


var save_filename = "save_" + string(global.current_save_slot) + ".sav";
var json = "";

if (os_type == os_switch) {
    json = __save_read_switch(save_filename);
} else {
    json = __save_read(save_filename);
}

if (json != "") {
    var save = json_parse(json);

    if (is_struct(save) && variable_struct_exists(save, "player")) {
        global.life = save.player.life;
        global.coins = save.player.coins;
        global.coinss = save.player.coinss;
    }
}

// Pour que les autres données (niveaux, étoiles) restent dans la sauvegarde
// On suppose qu'elles sont déjà chargées ailleurs si besoin
coins_prev = global.coins;
coins_shake_timer = 0;
coins_shake_power = 0;


// Timer pour le message 1UP
oneup_timer = 0;       // compteur de frames pour le message
oneup_duration = room_speed * 2; // durée du message en frames (2 secondes)
show_oneup = false;    // booléen pour savoir si le message doit s'afficher
