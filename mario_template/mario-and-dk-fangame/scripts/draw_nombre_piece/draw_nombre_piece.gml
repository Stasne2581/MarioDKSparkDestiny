/// @function draw_nombre_piece(nombre, x, y, scale)
/// @description Affiche un nombre avec des chiffres stylisés.
/// @param nombre
/// @param x
/// @param y
/// @param scale

function draw_nombre_piece(nombre, x, y, scale)
{
    if (nombre < 0) nombre = 0;
    var str = string(nombre);

    var xpos = x;
    var ypos = y;

    for (var i = 1; i <= string_length(str); i++) {
        var char = string_char_at(str, i);
        var ch = ord(char) - ord("0");

        draw_sprite_ext(
            chiffrevrai,
            ch,
            xpos, ypos,
            scale, scale,
            0,
            c_white,
            1
        );

        xpos += sprite_get_width(chiffrevrai) * scale;
    }
}
