is_hit = false;
anim_timer = 0;
y_start = y;
hit_from_ground_pound = false;
got_hit = false;
block_hit_active = false;
block_action_done = false;
block_hits = 0;
block_breaking = false;
block_spawned = false;
champi_spawned = false;
vine_instance = noone;
image_speed = 0;

if (!variable_instance_exists(id, "block_type"))    block_type    = 0;
if (!variable_instance_exists(id, "multi_coin_hits")) multi_coin_hits = 5;
if (!variable_instance_exists(id, "is_brick"))      is_brick      = false;
if (!variable_instance_exists(id, "coin"))          coin          = false;
if (!variable_instance_exists(id, "is_qblock"))     is_qblock     = false;
if (!variable_instance_exists(id, "has_mushroom")) {
    has_mushroom = variable_instance_exists(id, "mushroom") ? mushroom : false;
}
if (!variable_instance_exists(id, "has_leaf")) {
    has_leaf = variable_instance_exists(id, "leaf") ? leaf : false;
}

// Si les nouvelles cases sont utilisées, elles remplacent block_type
if (is_brick || is_qblock) {
    if (is_brick) {
        block_type = coin ? 9 : 0;
    } else {
        if (has_mushroom)    block_type = 5;
        else if (has_leaf)   block_type = 8;
        else if (coin)       block_type = (multi_coin_hits > 1) ? 2 : 1;
        else                 block_type = 3;
    }
}
// Forcer reset des états runtime (ne doivent jamais venir de la room)
got_hit = false;
block_hit_active = false;
block_hits = 0;
is_hit = false;

scr_level_block_apply_idle_sprite(id);
