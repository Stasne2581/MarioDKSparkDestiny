varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec4 u_shadow_color;

void main()
{
    vec4 tex = texture2D(gm_BaseTexture, v_vTexcoord);
    float alpha = tex.a * v_vColour.a * u_shadow_color.a;

    if (alpha <= 0.01) {
        discard;
    }

    gl_FragColor = vec4(u_shadow_color.rgb, alpha);
}
