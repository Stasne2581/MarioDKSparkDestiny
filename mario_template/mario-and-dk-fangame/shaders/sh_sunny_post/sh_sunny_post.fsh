varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float u_time;
uniform vec2 u_resolution;
uniform float u_intensity;
uniform float u_saturation;
uniform float u_warmth;
uniform float u_bloom;

void main()
{
    vec2 uv = v_vTexcoord;
    vec4 source = texture2D(gm_BaseTexture, uv) * v_vColour;
    vec3 color = source.rgb;

    vec2 texel = vec2(1.0) / max(u_resolution, vec2(1.0));
    vec3 bloom = vec3(0.0);
    bloom += texture2D(gm_BaseTexture, uv + texel * vec2( 1.5,  0.0)).rgb;
    bloom += texture2D(gm_BaseTexture, uv + texel * vec2(-1.5,  0.0)).rgb;
    bloom += texture2D(gm_BaseTexture, uv + texel * vec2( 0.0,  1.5)).rgb;
    bloom += texture2D(gm_BaseTexture, uv + texel * vec2( 0.0, -1.5)).rgb;
    bloom += texture2D(gm_BaseTexture, uv + texel * vec2( 2.5,  2.5)).rgb;
    bloom += texture2D(gm_BaseTexture, uv + texel * vec2(-2.5,  2.5)).rgb;
    bloom += texture2D(gm_BaseTexture, uv + texel * vec2( 2.5, -2.5)).rgb;
    bloom += texture2D(gm_BaseTexture, uv + texel * vec2(-2.5, -2.5)).rgb;
    bloom *= 0.125;

    float bloom_mask = smoothstep(0.68, 1.0, dot(bloom, vec3(0.299, 0.587, 0.114)));
    color += bloom * bloom_mask * u_bloom;

    float luma = dot(color, vec3(0.299, 0.587, 0.114));
    color = mix(vec3(luma), color, u_saturation);

    float top_warmth = smoothstep(0.95, 0.0, uv.y);
    float horizon_warmth = smoothstep(0.15, 0.78, uv.y) * (1.0 - smoothstep(0.82, 1.0, uv.y));
    vec3 orange_tint = mix(vec3(1.08, 0.74, 0.53), vec3(1.14, 0.56, 0.42), top_warmth);
    vec3 peach_light = vec3(1.0, 0.72, 0.55);
    float warm_pulse = 1.0 + sin(u_time * 0.25) * 0.006;

    color = mix(color, color * orange_tint + peach_light * 0.055 * warm_pulse, (0.18 + top_warmth * 0.14) * u_warmth);
    color += peach_light * horizon_warmth * 0.035 * u_intensity * warm_pulse;

    float contrast = 1.02 + 0.025 * u_intensity;
    color = (color - 0.5) * contrast + 0.5;
    color = pow(max(color, vec3(0.0)), vec3(0.97));

    gl_FragColor = vec4(color, source.a);
}
