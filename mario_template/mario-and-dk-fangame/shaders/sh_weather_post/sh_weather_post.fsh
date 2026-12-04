varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float u_time;
uniform vec2 u_resolution;
uniform float u_intensity;
uniform float u_cloud_strength;
uniform float u_vignette_strength;
uniform float u_saturation;
uniform float u_brightness;

float weather_hash(vec2 p)
{
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float weather_noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);

    float a = weather_hash(i);
    float b = weather_hash(i + vec2(1.0, 0.0));
    float c = weather_hash(i + vec2(0.0, 1.0));
    float d = weather_hash(i + vec2(1.0, 1.0));

    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float weather_fbm(vec2 p)
{
    float value = 0.0;
    float amplitude = 0.5;

    for (int i = 0; i < 4; i++)
    {
        value += weather_noise(p) * amplitude;
        p *= 2.03;
        amplitude *= 0.5;
    }

    return value;
}

void main()
{
    vec4 source = texture2D(gm_BaseTexture, v_vTexcoord) * v_vColour;
    vec2 uv = v_vTexcoord;
    vec3 color = source.rgb;

    float luma = dot(color, vec3(0.299, 0.587, 0.114));
    color = mix(vec3(luma), color, u_saturation);

    vec3 storm_tint = vec3(0.77, 0.82, 0.88);
    color = mix(color, color * storm_tint + vec3(0.020, 0.024, 0.030), 0.27 * u_intensity);

    vec2 cloud_uv = vec2(uv.x * 2.65 + u_time * 0.018, uv.y * 1.55 - u_time * 0.006);
    float clouds = weather_fbm(cloud_uv);
    clouds = smoothstep(0.36, 0.88, clouds);

    float high_mist = smoothstep(1.05, 0.08, uv.y);
    float low_mist = smoothstep(0.55, 1.0, uv.y);
    vec3 mist_color = vec3(0.67, 0.73, 0.80);
    color = mix(color, mist_color, clouds * high_mist * u_cloud_strength * 0.18);
    color = mix(color, mist_color, low_mist * u_cloud_strength * 0.055);

    float wet_shadow = smoothstep(0.25, 1.0, uv.y) * u_intensity;
    color *= 1.0 - wet_shadow * 0.045;

    vec2 centered = uv * 2.0 - 1.0;
    centered.x *= u_resolution.x / max(u_resolution.y, 1.0);
    float vignette = smoothstep(1.70, 0.25, dot(centered, centered));
    color *= mix(1.0 - u_vignette_strength * 0.30, 1.0, vignette);

    color *= u_brightness;
    color = pow(max(color, vec3(0.0)), vec3(0.96));

    gl_FragColor = vec4(color, source.a);
}
