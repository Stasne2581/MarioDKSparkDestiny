if (!variable_instance_exists(other, "dk_is_controlled") || !other.dk_is_controlled) exit;

if (!other.invincible) {
    other.hp -= 1;
    other.invincible = true;
    other.inv_timer = other.inv_duration;
}