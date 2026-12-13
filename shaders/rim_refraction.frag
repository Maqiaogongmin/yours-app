#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uRadius;
uniform float uRim;
uniform float uStrength;
uniform sampler2D uTexture;

out vec4 fragColor;

float sdRoundRect(vec2 p, vec2 halfSize, float r) {
  vec2 q = abs(p) - halfSize + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 safeSize = max(uSize, vec2(1.0));
  vec2 p = frag - safeSize * 0.5;
  float r = min(uRadius, min(safeSize.x, safeSize.y) * 0.5);
  float d = sdRoundRect(p, safeSize * 0.5, r);
  vec2 offset = vec2(0.0);
  if (d < 0.0 && -d < uRim && uRim > 0.0) {
    float t = 1.0 + d / uRim;
    vec2 e = vec2(1.0, 0.0);
    vec2 grad = vec2(
      sdRoundRect(p + e.xy, safeSize * 0.5, r) - sdRoundRect(p - e.xy, safeSize * 0.5, r),
      sdRoundRect(p + e.yx, safeSize * 0.5, r) - sdRoundRect(p - e.yx, safeSize * 0.5, r)
    );
    float len = length(grad);
    vec2 n = len > 0.0001 ? grad / len : vec2(0.0);
    offset = n * uStrength * t * t;
  }
  vec2 uv = clamp((frag + offset) / safeSize, vec2(0.001), vec2(0.999));
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  fragColor = texture(uTexture, uv);
}
