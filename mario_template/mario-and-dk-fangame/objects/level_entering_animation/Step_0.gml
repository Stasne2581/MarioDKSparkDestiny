if (!transition_finished) {

    transition_image += transition_speed;

    // Fin de l’animation
    if (transition_image >= sprite_get_number(transition_sprite) - 1) {
        transition_finished = true;

        // Libère le joueur
        var pl = instance_find(oPlayer, 0);
        if (pl != noone) {
            pl.can_move = true;
        }
        
        // Libère le joueur
        var dk_homme = instance_find(oDonkey_kong, 0);
        if (dk_homme != noone) {
            dk_homme.can_move_dk = true;
        }

        // Détruit l’objet de transition
        instance_destroy();
    }
}
