/// @function scr_level_display_name(room_name)
/// @description Returns a human-readable display name for a level room.
function scr_level_display_name(_room_name) {
    var _r = string_lower(_room_name);

    // Map room names to display names
    switch (_r) {
        case "level_1_1__1": return "SUNNY BEACH";
        case "level_1_2__1": return "ROCKY SEASIDE";
        case "level_1_3__1": return "CORAL CAVERNS";
        case "level_1_4__1": return "TROPICAL JUNGLE";
        case "level_1_a1":   return "TOAD HOUSE";
        case "inter1_1":     return "WORLD 1-1";
        case "inter1_2":     return "WORLD 1-2";
        case "inter1_3":     return "WORLD 1-3";
        case "inter1_a":     return "TOAD HOUSE";
    }

    // Fallback: try to extract world-level from room name
    var _len = string_length(_r);
    var _si = 1;
    while (_si <= _len && (string_char_at(_r, _si) < "0" || string_char_at(_r, _si) > "9")) _si++;
    var _ei = _si;
    while (_ei <= _len && string_char_at(_r, _ei) >= "0" && string_char_at(_r, _ei) <= "9") _ei++;
    var _world_str = string_copy(_r, _si, _ei - _si);
    _si = _ei + 1;
    _ei = _si;
    while (_ei <= _len && string_char_at(_r, _ei) >= "0" && string_char_at(_r, _ei) <= "9") _ei++;
    var _level_str = string_copy(_r, _si, _ei - _si);

    if (string_length(_world_str) > 0 && string_length(_level_str) > 0) {
        return "WORLD " + _world_str + "-" + _level_str;
    }

    return "LEVEL";
}

/// @function scr_level_display_number(room_name)
/// @description Returns "W-L" format number for a level room.
function scr_level_display_number(_room_name) {
    var _r = string_lower(_room_name);
    var _len = string_length(_r);
    var _si = 1;
    while (_si <= _len && (string_char_at(_r, _si) < "0" || string_char_at(_r, _si) > "9")) _si++;
    var _ei = _si;
    while (_ei <= _len && string_char_at(_r, _ei) >= "0" && string_char_at(_r, _ei) <= "9") _ei++;
    var _world_str = string_copy(_r, _si, _ei - _si);
    _si = _ei + 1;
    _ei = _si;
    while (_ei <= _len && string_char_at(_r, _ei) >= "0" && string_char_at(_r, _ei) <= "9") _ei++;
    var _level_str = string_copy(_r, _si, _ei - _si);

    if (string_length(_world_str) > 0 && string_length(_level_str) > 0) {
        return _world_str + "-" + _level_str;
    }

    return "?";
}
