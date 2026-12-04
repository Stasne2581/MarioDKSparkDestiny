varying vec2 v_vTexcoord;
varying vec4 v_vColour;

void main() {
    vec4 baseColor = texture2D(gm_BaseTexture, v_vTexcoord);
    // Remplace la couleur par du bleu, tout en gardant la transparence
    gl_FragColor = vec4(0.0, 0.4, 1.0, baseColor.a) * v_vColour;
}

