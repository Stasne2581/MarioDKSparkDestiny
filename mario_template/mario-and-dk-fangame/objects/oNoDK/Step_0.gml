var _level1_finished = false;

if (scr_multiplayer_active()) {
    global.noDK = false;
    instance_destroy();
    exit;
}

if (variable_global_exists("level_completed")
    && is_array(global.level_completed)
    && array_length(global.level_completed) > 0) {
    _level1_finished = (global.level_completed[0] == 2);
}

if (variable_global_exists("level1done") && global.level1done == 2) {
    _level1_finished = true;
}

if (_level1_finished) {
    global.noDK = false;
    instance_destroy();
    exit;
}

global.noDK = true;
