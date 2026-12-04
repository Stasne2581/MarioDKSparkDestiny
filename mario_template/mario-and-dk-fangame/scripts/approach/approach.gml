function approach(val, target, amount) {
    if (val < target) return min(val + amount, target);
    if (val > target) return max(val - amount, target);
    return target;
}
