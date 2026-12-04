varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float u_time;
uniform vec2 u_resolution;
uniform float u_intensity;

void main()
{
    vec2 uv = v_vTexcoord;
    vec4 source = texture2D(gm_BaseTexture, uv) * v_vColour;
    vec3 color = source.rgb;

    vec2 texel = vec2(1.0) / max(u_resolution, vec2(1.0));

    float luma = dot(color, vec3(0.299, 0.587, 0.114));

    float horizon_grad = smoothstep(0.0, 0.65, 1.0 - uv.y);

    vec3 warm_high = vec3(1.12, 0.82, 0.60);
    vec3 warm_mid  = vec3(1.08, 0.75, 0.55);
    vec3 cool_shadow = vec3(0.70, 0.60, 0.75);

    vec3 tint = mix(cool_shadow, warm_mid, luma);

    float pulse = 1.0 + sin(u_time * 0.3) * 0.005;
    color = mix(color, color * tint, (0.15 + horizon_grad * 0.12) * u_intensity * pulse);

    color.r += horizon_grad * 0.07 * u_intensity * pulse;
    color.g += horizon_grad * 0.02 * u_intensity;
    color.b -= horizon_grad * 0.02 * u_intensity;

    vec2 vig_uv = uv - 0.5;
    float vignette = 1.0 - dot(vig_uv, vig_uv) * 0.4;
    color *= mix(1.0, vignette, 0.18 * u_intensity);

    float contrast = 1.0 + 0.04 * u_intensity;
    color = (color - 0.5) * contrast + 0.5;

    gl_FragColor = vec4(clamp(color, 0.0, 1.0), source.a);
}
