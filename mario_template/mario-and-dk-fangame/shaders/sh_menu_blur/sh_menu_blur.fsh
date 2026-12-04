varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec2 u_resolution;
uniform float u_blur_size;

void main()
{
    vec2 texel = vec2(1.0) / max(u_resolution, vec2(1.0));
    vec4 result = vec4(0.0);

    float total = 0.0;
    for (float x = -4.0; x <= 4.0; x += 1.0) {
        for (float y = -4.0; y <= 4.0; y += 1.0) {
            float weight = exp(-(x*x + y*y) / (2.0 * u_blur_size * u_blur_size));
            vec2 offset = vec2(x, y) * texel;
            result += texture2D(gm_BaseTexture, v_vTexcoord + offset) * weight * v_vColour;
            total += weight;
        }
    }

    gl_FragColor = result / total;
}
