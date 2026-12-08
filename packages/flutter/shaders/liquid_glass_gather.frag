#include <flutter/runtime_effect.glsl>

precision highp float;

// Page gather + ripple shader (from bilalgursen/liquid-glass glass-gather.ts)
uniform vec2 u_size;
uniform sampler2D u_texture;

uniform vec4 u_point;   // xy: focus point (phys px), z: span (phys px), w: reach (phys px)
uniform vec4 u_motion;  // x: gather (0..2), y: haze (0..1), z: front (phys px), w: width (phys px)
uniform vec4 u_ripple;  // x: ring (0..1), y: scale, z: dpr, w: split (phys px)
uniform vec4 u_wave;    // x: hazePx, y: crestPx, z: troughPx, w: wakePx (phys px)
uniform vec4 u_lean;    // x: pull (0.16), y: falloff (0.45), z: unused, w: unused
uniform vec4 u_keep;    // xy: keep center (phys px), zw: keep half size (phys px, 0 = none)

out vec4 fragColor;

vec4 pageAt(vec2 p) {
  vec2 uv = clamp(p / max(u_size, vec2(1.0)), vec2(0.0005), vec2(0.9995));
#ifdef IMPELLER_TARGET_OPENGLES
#ifndef IMPELLER_OPENGLES_UNFLIPPED_DEPRECATED
  uv.y = 1.0 - uv.y;
#endif
#endif
  return texture(u_texture, uv);
}

float gatherNoise(vec2 p) {
  return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

vec4 softSample(vec2 p, float r, vec2 fragPx) {
  if (r < 0.4 * u_ripple.z) return pageAt(p);
  vec4 acc = pageAt(p);
  float spin = 6.2831853 * gatherNoise(fragPx);
  for (int i = 1; i < 10; i++) {
    float fi = float(i);
    float a = fi * 2.39996 + spin;
    acc += pageAt(p + vec2(cos(a), sin(a)) * sqrt(fi / 10.0) * r);
  }
  return acc / 10.0;
}

void main() {
  vec2 px = FlutterFragCoord().xy;
  vec2 d = px - u_point.xy;
  float dist = length(d);
  vec2 dir = dist > 0.001 ? d / dist : vec2(0.0);
  float within = 1.0 - smoothstep(0.6 * u_point.w, u_point.w, dist);

  float near = exp(-dist / max(u_lean.y * u_point.z, 1.0));
  vec2 move = d * u_motion.x * u_lean.x * near;
  float blur = u_motion.y * u_wave.x * u_ripple.y * near * near *
               smoothstep(48.0 * u_ripple.z, 48.0 * u_ripple.z + 0.22 * u_point.z, dist);

  float u = (dist - u_motion.z) / max(u_motion.w, 1.0);
  float crest = exp(-u * u);
  float trough = exp(-pow((u + 2.6) / 1.4, 2.0));
  move -= dir * (crest * u_wave.y - trough * u_wave.z) * u_ripple.x * u_ripple.y;
  blur += u_wave.w * u_ripple.y * u_ripple.x * exp(-pow((u * 0.5 + 0.2) / 0.9, 2.0));

  move *= within;
  blur *= within;

  float shown = smoothstep(0.2 * u_ripple.z, 1.2 * u_ripple.z, length(move) + blur);
  if (u_keep.z > 0.0) {
    float r = min(u_keep.z, u_keep.w);
    vec2 q = abs(px - u_keep.xy) - u_keep.zw + r;
    shown *= smoothstep(-0.5 * u_ripple.z, 0.5 * u_ripple.z, length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r);
  }

  vec4 orig = pageAt(px);
  if (shown <= 0.001) {
    fragColor = orig;
    return;
  }

  vec2 sp = px + move;
  vec4 col = softSample(sp, blur, px);

  float split = crest * u_ripple.x * u_ripple.w * u_ripple.y * within;
  if (split > 0.3 * u_ripple.z) {
    col.r = pageAt(sp + dir * split).r;
    col.b = pageAt(sp - dir * split).b;
  }

  fragColor = mix(orig, col, shown);
}
