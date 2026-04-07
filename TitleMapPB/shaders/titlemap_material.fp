void main()
{
    vec4 color = texture(InputTexture, TexCoord);
    vec3 base = color.rgb;

    float lum = dot(base, vec3(0.2126, 0.7152, 0.0722));

    vec3 shadowTint = vec3(0.94, 0.93, 0.95);
    vec3 midTint    = vec3(1.03, 0.98, 0.94);
    vec3 hotTint    = vec3(1.12, 0.78, 0.48);

    vec3 tint = mix(shadowTint, midTint, smoothstep(0.08, 0.55, lum));
    tint = mix(tint, hotTint, smoothstep(0.60, 1.00, lum) * 0.35);

    base *= tint;

    base = pow(max(base, vec3(0.0)), vec3(0.96));

    float hotMask = smoothstep(0.45, 0.95, base.r) * (1.0 - smoothstep(0.55, 0.95, base.b));
    base += vec3(0.06, 0.025, 0.0) * hotMask * 0.35;

    FragColor = vec4(clamp(base, 0.0, 1.0), color.a);
}
