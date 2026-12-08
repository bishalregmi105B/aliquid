#include <flutter/runtime_effect.glsl>

precision highp float;

// Distortion Wave Sweep shader (ported from Distortion Waves / glass-wave-renderer.ts & glass-sweep.ts)
uniform vec2 u_size;
uniform sampler2D u_texture;

uniform vec4 u_frontPos;    // xy: front origin (phys px), z: spine (phys px), w: radius (phys px)
uniform vec4 u_frontShape;  // x: squash, y: time, z: swell (phys px), w: angle (rad)
uniform vec4 u_frontFlags;  // x: isRound (>0.5), y: amplitude (phys px), z: lensWidth (phys px), w: aberration
uniform vec4 u_band;        // x: blurPx, y: leadPx, z: tailPx, w: strength
uniform vec4 u_rim;         // x: rimWidth, y: rimSoftness, z: uneven, w: dpr
uniform vec4 u_pal0;        // palette color 0 (deep)
uniform vec4 u_pal1;        // palette color 1 (vivid)
uniform vec4 u_pal2;        // palette color 2 (light)
uniform vec4 u_pal3;        // palette color 3 (pale)
uniform vec4 u_aheadBehind; // x: aheadMix, y: behindMix, z: progress (0..1), w: dusk

out vec4 fragColor;

const float PI = 3.14159265;

vec4 sampleAt(vec2 px) {
  vec2 uv = clamp(px / max(u_size, vec2(1.0)), vec2(0.0005), vec2(0.9995));
#ifdef IMPELLER_TARGET_OPENGLES
#ifndef IMPELLER_OPENGLES_UNFLIPPED_DEPRECATED
  uv.y = 1.0 - uv.y;
#endif
#endif
  return texture(u_texture, uv);
}

float waveNoise(vec2 p) {
  return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

vec3 blurAt(vec2 px, float sigma, vec2 fragPx) {
  if (sigma < 0.4 * u_rim.w) return sampleAt(px).rgb;
  vec3 acc = vec3(0.0);
  float wsum = 0.0;
  float spin = 6.2831853 * waveNoise(fragPx);
  for (int i = 0; i < 10; i++) {
    float f = float(i) + 0.5;
    float r = sqrt(f / 10.0) * 2.2 * sigma;
    float a = f * 2.39996323 + spin;
    float w = exp(-0.5 * r * r / max(sigma * sigma, 1e-4));
    acc += sampleAt(px + vec2(cos(a), sin(a)) * r).rgb * w;
    wsum += w;
  }
  return acc / max(wsum, 1e-4);
}

vec3 paletteSample(float t) {
  float x = clamp(t, 0.0, 1.0) * 3.0;
  if (x < 1.0) return mix(u_pal0.rgb, u_pal1.rgb, x);
  if (x < 2.0) return mix(u_pal1.rgb, u_pal2.rgb, x - 1.0);
  return mix(u_pal2.rgb, u_pal3.rgb, x - 2.0);
}

void main() {
  vec2 px = FlutterFragCoord().xy;
  vec2 raw = px - u_frontPos.xy;
  float cs = cos(u_frontShape.w);
  float sn = sin(u_frontShape.w);
  vec2 q = vec2(cs * raw.x + sn * raw.y, -sn * raw.x + cs * raw.y);

  float spine = u_frontPos.z;
  float radius = u_frontPos.w;
  float squash = max(u_frontShape.x, 1e-3);
  float time = u_frontShape.y;
  float swell = u_frontShape.z;

  float mx = q.x * squash;
  vec2 v = vec2(max(abs(mx) - spine, 0.0), q.y);
  float l = max(length(v), 1e-3);
  vec2 grad = vec2(v.x * sign(q.x) * squash, v.y) / l;
  float g = max(length(grad), 1e-3);

  float bend;
  if (u_frontFlags.x > 0.5) {
    float a = atan(q.y, q.x);
    bend = 0.62 * sin(2.0 * a + time * 1.1) + 0.38 * sin(3.0 * a - time * 1.5 + 1.7);
  } else {
    float s = mx * 0.0058 / max(u_rim.w, 1.0);
    bend = 0.62 * sin(s + time * 1.1) + 0.38 * sin(s * 2.1 - time * 1.5 + 1.7);
  }

  vec2 nLocal = grad / g;
  float d = (l - radius) / g + swell * bend;
  vec2 n = vec2(cs * nLocal.x - sn * nLocal.y, sn * nLocal.x + cs * nLocal.y);

  // Lens distortion across the wave front
  float lensW = max(u_frontFlags.z, 1.0);
  float bandMask = exp(-(d * d) / (lensW * lensW));
  float disp = u_frontFlags.y * bandMask;
  vec2 sp = px - n * disp;

  // Progressive blur
  float blurAmt = u_band.x * bandMask;
  vec3 col = blurAt(sp, blurAmt, px);

  // Chromatic aberration at the crest
  float ab = u_frontFlags.w * bandMask * 6.0 * u_rim.w;
  if (ab > 0.25 * u_rim.w) {
    col.r = sampleAt(sp + n * ab).r;
    col.b = sampleAt(sp - n * ab).b;
  }

  // Wave color band: pale hairline at front -> vivid wake -> deep tail
  float leadW = max(u_band.y, 1.0);
  float tailW = max(u_band.z, 1.0);
  float wakeT = d < 0.0 ? clamp(1.0 + d / tailW, 0.0, 1.0) : clamp(1.0 - d / leadW, 0.0, 1.0);
  float unevenMod = 1.0 + u_rim.z * 0.25 * bend;
  float bandAlpha = clamp((d < 0.0 ? exp(-(d * d) / (tailW * tailW * 0.45 * unevenMod)) : exp(-(d * d) / (leadW * leadW * 0.3))) * u_band.w, 0.0, 1.0);
  float rimLine = exp(-pow(d / max(u_rim.x, 1.0), 2.0)) * 0.85 * u_band.w;

  vec3 waveCol = paletteSample(wakeT);
  col = mix(col, waveCol, bandAlpha * 0.72);
  col = mix(col, u_pal3.rgb, rimLine * 0.65);

  // Optional subtle dusk darkening while gathering
  if (u_aheadBehind.w > 0.0) {
    col *= (1.0 - u_aheadBehind.w * (1.0 - bandMask));
  }

  fragColor = vec4(clamp(col, 0.0, 1.0), sampleAt(px).a);
}
