function scr_enemy_turnaround(){
    if (variable_instance_exists(id, "enemy_blocked_horizontally") && enemy_blocked_horizontally) {
        image_xscale = facing * -1;
        exit;
    }

    var front_edge_x = (facing >= 0) ? (bbox_right - 2) : (bbox_left + 2);
    var outer_check_x = front_edge_x + facing * 4;
    var inner_check_x = front_edge_x - facing * 4;
    var floor_ahead_outer = scr_slope_has_support_at(outer_check_x, bbox_bottom, 8, false, true);
    var floor_ahead_inner = scr_slope_has_support_at(inner_check_x, bbox_bottom, 8, false, true);

    if (!floor_ahead_outer && !floor_ahead_inner) {
        facing *= -1;
    }

    image_xscale = facing * -1;
}
