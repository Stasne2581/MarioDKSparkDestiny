function scr_life_and_coins(){
/// scr_life_and_coins()

// --- Conversion des pièces en vie ---
if (coins >= 100) {
    life += 1;
    coins = 0;
}

if (life <= -1 && (!variable_global_exists("player_dead") || !global.player_dead)) {
    game_restart();
}

}
