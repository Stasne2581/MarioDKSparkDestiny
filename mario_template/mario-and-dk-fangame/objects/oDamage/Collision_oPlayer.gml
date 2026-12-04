if (!other.invincible) {
    other.hp -= 1;
    other.invincible = true;
    other.inv_timer = other.inv_duration;
}