#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uProgress;
out vec4 fragColor;

void main() {
    // Координаты пикселя от 0 до 1. Ось Y направлена вниз.
    vec2 uv = FlutterFragCoord().xy / uSize;
    vec3 sky = mix(vec3(0.49, 0.34, 0.92), vec3(1.0, 0.67, 0.44), uv.y);
    vec3 sea = mix(vec3(0.12, 0.93, 0.94), vec3(0.04, 0.26, 0.80), uv.y);

    // Солнце — круг радиусом 14 пикселей.
    float distanceToSun = length((uv - vec2(0.75, 0.44)) * uSize);
    sky = mix(vec3(1.0, 0.91, 0.55), sky, smoothstep(13.0, 14.0, distanceToSun));

    // При нажатии уровень воды поднимается, а волна движется вправо.
    float level = mix(0.72, 0.28, uProgress);
    float wave = level + 0.09 * sin(uv.x * 14.0 - uProgress * 6.28);

    // Выше волны рисуем небо, ниже — воду.
    float water = smoothstep(wave - 0.01, wave + 0.01, uv.y);
    fragColor = vec4(mix(sky, sea, water), 1.0);
}
