// --- Transition ---
transition_sprite = transition_after_level_round;
transition_image = 0;
transition_speed = 0.3;
transition_finished = false;

// --- Bloquer le joueur ---
var pl = instance_find(oPlayer, 0);
if (pl != noone) {
    pl.can_move = false;
}

if (!global.noDK) {
        var dk_homme = instance_find(oDonkey_kong, 0);
        if (dk_homme != noone) {
            dk_homme.can_move_dk = false;
        }
    }