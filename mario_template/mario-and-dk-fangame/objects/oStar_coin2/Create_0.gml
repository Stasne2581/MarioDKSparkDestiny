// --- ID de cette étoile (0,1 ou 2)
if (!variable_instance_exists(id, "star_id")) star_id = 1;

// --- Vérifie si cette étoile a déjà été collectée
if (scr_star_coin_is_collected(star_id)) {
    instance_destroy(); // déjà prise, ne pas afficher
}
