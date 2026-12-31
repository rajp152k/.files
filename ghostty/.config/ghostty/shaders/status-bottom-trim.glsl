// Trim two framebuffer pixels when the bottom edge has the light tmux bar.
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    fragColor = texture(iChannel0, uv);

    if (fragCoord.y >= 2.0) return;

    // Sample away from the session badge and the centered window list.
    vec3 edge = texture(iChannel0, vec2(0.25, 0.5 / iResolution.y)).rgb;
    const vec3 bar = vec3(29.0, 32.0, 33.0) / 255.0;
    const vec3 paper = vec3(249.0, 245.0, 215.0) / 255.0;
    if (distance(edge, bar) < 0.02) fragColor.rgb = paper;
}
