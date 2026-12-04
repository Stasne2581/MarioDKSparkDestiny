if (instance_number(oSecretMaskController) > 1) {
    instance_destroy();
    exit;
}

/// Sprite du mask
mask_sprite = spr_round_mask;
mask_x = 0;
mask_y = 0;
mask_xscale = 1;
mask_yscale = 1;
mask_angle = 0;
mask_alpha = 1;
mask_follow_speed = 0.36;
mask_padding = 40;
mask_initialized = false;
mask_actor_offset_x = 0;
mask_actor_offset_y = 0;
mask_target_size = 96;
secret_active = false;
debug_draw_mask = false;
secret_draw_depth_offset = -1;

secret_layer_name = "secret_tile";
secret_layer_fallback_name = "front_tile";
secret_layer_id = -1;
secret_tile_base_visible = true;
secret_entry = noone;
secret_actor = noone;
secret_actor_left = 0;
secret_actor_top = 0;
secret_actor_right = 0;
secret_actor_bottom = 0;
secret_detect_left = 0;
secret_detect_top = 0;
secret_detect_right = 0;
secret_detect_bottom = 0;

// Le contrôleur redessine secret_tile juste devant la vraie layer.
depth = -1000000;

/// Surface pour l’overlay
secret_surface = -1;

/// Couleur et opacité de l’overlay
overlay_color = c_black;
overlay_alpha = 1;

/// Flags
surface_ready = false; // vérifie si la surface a été initialisée
