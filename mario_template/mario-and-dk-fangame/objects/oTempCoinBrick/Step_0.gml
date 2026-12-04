if (!variable_global_exists("temp_switch_timer") || global.temp_switch_timer <= 0) {
    instance_destroy();
    exit;
}

is_hit = false;
anim_timer = 0;
