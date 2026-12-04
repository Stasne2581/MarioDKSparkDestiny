function scr_secret_passage_mask(){
/// scr_secret_passage_mask(player_x, player_y)
var px = argument0;
var py = argument1;

// Vérifie si le joueur est dans un passage secret
if (place_meeting(px, py, oSecretPassage)) {
    in_secret_passage = true;
} else {
    in_secret_passage = false;
}

// Récupère l’ID de la tile layer secret_tile
var front_tile_id = layer_exists("secret_tile") ? layer_get_id("secret_tile") : layer_get_id("front_tile");

// Si la layer existe
if (front_tile_id != -1) {

    // Récupère le tilemap associé
    var tmap = layer_tilemap_get_id(front_tile_id);

    if (tmap != -1) {

        if (in_secret_passage) {

            // Crée la surface si nécessaire
            if (!surface_exists(secret_surface)) secret_surface = surface_create(room_width, room_height);

            // Dessine le tilemap sur la surface
            surface_set_target(secret_surface);
            draw_clear_alpha(c_black, 0);
            draw_tilemap(tmap, 0, 0);
            surface_reset_target();

            // Applique le masque centré sur le joueur
            draw_set_blend_mode(bm_subtract);
            draw_sprite(mask_sprite, 0, px, py);
            draw_set_blend_mode(bm_normal);

            // Dessine la surface finale
            draw_surface(secret_surface, 0, 0);

        } else {
            // Si pas dans passage secret, dessine normalement
            draw_tilemap(tmap, 0, 0);

            // Libère la surface si elle existe
            if (surface_exists(secret_surface)) {
                surface_free(secret_surface);
                secret_surface = -1;
            }
        }
    }
}



}
