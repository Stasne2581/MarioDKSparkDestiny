/// --- Room Start Event oStar_coin1 ---
if (!variable_instance_exists(id, "star_id")) star_id = 2;

if (scr_star_coin_is_collected(star_id)) {
    instance_destroy();
}
