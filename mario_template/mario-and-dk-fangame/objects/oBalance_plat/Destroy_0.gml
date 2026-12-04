if (variable_instance_exists(id, "left_platform") && instance_exists(left_platform)) {
    with (left_platform) instance_destroy();
}

if (variable_instance_exists(id, "right_platform") && instance_exists(right_platform)) {
    with (right_platform) instance_destroy();
}
