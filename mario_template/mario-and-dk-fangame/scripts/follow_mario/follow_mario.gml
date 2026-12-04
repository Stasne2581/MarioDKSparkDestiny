function follow_mario()
{
    if (scr_multiplayer_active()) return;

    var donkey = instance_find(oDonkey_kong, 0);
    if (donkey == noone) exit;

    // ─────────────────────────
    // POSITION
    // ─────────────────────────
    var _dk_launch_busy = (
        (variable_instance_exists(id, "dk_launch_aiming") && dk_launch_aiming)
        || (variable_instance_exists(id, "dk_launched_by_dk") && dk_launched_by_dk)
    );

    if (_dk_launch_busy) {
        visible = true;
        return;
    }

    if (!mario_is_controlled)
    {
        // Centrer Mario sur Donkey
        x = donkey.x;

        // Placer Mario DIRECTEMENT sur Donkey
        y = donkey.y;

        // Depth derrière Donkey
        depth = donkey.depth + 1;
        visible = true;
    }
    else
    {
        visible = true;

        // Depth normale quand contrôlé
        depth = donkey.depth - 1;
    }

    // ─────────────────────────
    // Clamp profondeur (sécurité layer)
    // ─────────────────────────
    var mario_layer_depth = layer_get_depth(layer);
    var max_front_depth = mario_layer_depth - 1;

    depth = max(depth, max_front_depth);
}
