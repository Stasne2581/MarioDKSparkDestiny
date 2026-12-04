// ─────────────────────────
// 1️⃣ DESSIN DU ROCKET
// ─────────────────────────
draw_sprite_ext(
    sprite_index,
    image_index,
    x,
    y,
    image_xscale,
    image_yscale,
    image_angle,
    image_blend,
    image_alpha
);

// ─────────────────────────
// 2️⃣ DESSIN DE MARIO ET DK
// ─────────────────────────
if (global.inRocket) {

    // Offsets que tu avais ajoutés (appliqués comme base)
    var mario_offset_x = -25;
    var mario_offset_y = -10;

    var dk_offset_x = -35;     // tu avais dk_rx non modifié, donc on met 0
    var dk_offset_y = 0;

    // Applique la rotation du rocket sur ces offsets
    var mario_rx = lengthdir_x(mario_offset_x, image_angle) - lengthdir_y(mario_offset_y, image_angle);
    var mario_ry = lengthdir_y(mario_offset_x, image_angle) + lengthdir_x(mario_offset_y, image_angle);

    var dk_rx = lengthdir_x(dk_offset_x, image_angle) - lengthdir_y(dk_offset_y, image_angle);
    var dk_ry = lengthdir_y(dk_offset_x, image_angle) + lengthdir_x(dk_offset_y, image_angle);

    // Dessin des sprites avec rotation +90°
    draw_sprite_ext(
        mario_idle,
        0,
        x + mario_rx,
        y + mario_ry,
        1,
        1,
        image_angle + 90,
        c_white,
        1
    );

    draw_sprite_ext(
        dk_idle,
        0,
        x + dk_rx,
        y + dk_ry,
        1,
        1,
        image_angle + 90,
        c_white,
        1
    );
}
