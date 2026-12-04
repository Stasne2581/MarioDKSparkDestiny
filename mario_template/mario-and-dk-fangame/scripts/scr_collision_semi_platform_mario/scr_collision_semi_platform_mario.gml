function scr_player_get_semisolid_support(_probe_offset)
{
    if (_probe_offset < 0) return noone;

    var current_bottom = bbox_bottom;
    var next_bottom = current_bottom + _probe_offset;
    var sweep_top = bbox_top;
    var sweep_bottom = bbox_bottom + _probe_offset;
    var best_platform = noone;
    var best_top = 1000000000;
    var platform_list = ds_list_create();
    var platform_count = collision_rectangle_list(
        bbox_left,
        sweep_top,
        bbox_right,
        sweep_bottom,
        oSemiSolid,
        false,
        true,
        platform_list,
        false
    );

    for (var i = 0; i < platform_count; i++) {
        var platform = platform_list[| i];
        if (platform == noone) continue;
        if (platform.object_index == oBalance_plat_collision && scr_balance_plat_has_floor_between(id, platform)) continue;

        var platform_top = platform.bbox_top;

        if (current_bottom > platform_top + 2) continue;
        if (next_bottom < platform_top) continue;

        if (platform_top < best_top) {
            best_top = platform_top;
            best_platform = platform;
        }
    }

    ds_list_destroy(platform_list);
    return best_platform;
}

function scr_player_is_on_semisolid(_probe_offset)
{
    return scr_player_get_semisolid_support(_probe_offset) != noone;
}

function scr_collision_semi_platform_mario()
{
    if (yspd < 0) return false;

    var platform = scr_player_get_semisolid_support(max(1, yspd));
    if (platform == noone) return false;

    y = platform.bbox_top - (bbox_bottom - y);
    yspd = 0;
    wanted_yspd = 0;
    on_ground = true;
    canJump = max(canJump, 2);
    jump_state = "idle";

    return true;
}
