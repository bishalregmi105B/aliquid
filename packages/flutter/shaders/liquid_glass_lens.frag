#include <flutter/runtime_effect.glsl>

precision highp float;

// Flutter ImageFilter.shader auto-bound uniforms (indices 0, 1 and sampler 0)
uniform vec2 u_size;
uniform sampler2D u_texture;

// Geometry & transform (design units, except center in physical px)
uniform vec4 u_geom;         // xy: center (phys px), zw: half size (design units)
uniform vec4 u_scale;        // x: unit (phys px / design unit), y: dpr, z: bevel, w: band
uniform vec4 u_corners;      // top-left, top-right, bottom-right, bottom-left radii (design units)
uniform vec4 u_stretch;      // x: stretchX, y: stretchY, z: bodyX (design units), w: shiftX (design units)

// Droplets: single droplet + up to 4 chain droplets along horizontal axis
uniform vec4 u_drop;         // x: drop.x, y: drop.r, z: drop.k, w: dropCount (0..4)
uniform vec4 u_dropsX;       // x0..x3 (design units)
uniform vec4 u_dropsR;       // r0..r3 (design units)

// Melted second box (popups / menus / search results)
uniform vec4 u_blob;         // x, y, hx, hy (design units)
uniform vec4 u_blobOpt;      // x: r, y: k, z: neckX, w: neckW
uniform vec4 u_blobMat;      // x: frostCover, y: frostBlur, z: bendCurve, w: edgeBand
uniform vec4 u_blobLook;     // rgb: blob frost color, w: ownMaterialFlag (>0.5)

// Refraction & Frost optics
uniform vec4 u_opticsA;      // x: refract, y: mag, z: disp, w: frost
uniform vec4 u_opticsB;      // x: frostBlur, y: frostMix, z: frostEdge, w: saturation
uniform vec4 u_opticsC;      // x: bendCurve, y: edgeBand, z: radial, w: bezelShine
uniform vec4 u_bezel;        // x: depth, y: bend, z: zoom, w: split

// Lighting & Colors
uniform vec4 u_lightA;       // x: rim, y: rimWidth, z: fresnel, w: inner
uniform vec4 u_lightB;       // x: topRefl, y: topBase, z: caustic, w: strength
uniform vec4 u_lightDir;     // x: dirX, y: dirY, z: lightMix, w: textured (1 = clear, 0 = tinted)
uniform vec4 u_color;        // rgb: tint/fill color, w: edgeClear
uniform vec4 u_surface;      // rgb: page surface color, w: shadowAmount
uniform vec4 u_border;       // rgb: rim line color, w: borderAlpha
uniform vec4 u_outline;      // rgb: edge outline color, w: outlineAlpha
uniform vec4 u_lineShadow;   // x: borderWidth, y: outlineWidth, z: shadowSoft, w: shadowOffset
uniform vec4 u_glow;         // x, y, r, amount (design units)
uniform vec4 u_pointerLight; // x, y, r, strength (design units)
uniform vec4 u_frostCenter;  // rgb: frost center color, w: glowBlob
uniform vec4 u_frostEdgeCol; // rgb: frost edge color, w: haloAmount (positive=body, negative=blob)

// Cohesion: nearest melting neighbor box
uniform vec4 u_near0;        // dx, dy, hx, hy (design units from center)
uniform vec4 u_near0Opt;     // x: radius, y: bridgeK, z: nearFlag (>0.5), w: shadowFlush

out vec4 fragColor;

const float PI = 3.14159265;

vec2 flipUv(vec2 uv) {
#ifdef IMPELLER_TARGET_OPENGLES
#ifndef IMPELLER_OPENGLES_UNFLIPPED_DEPRECATED
  uv.y = 1.0 - uv.y;
#endif
#endif
  return uv;
}

vec2 toUv(vec2 d) {
  vec2 q = d * u_scale.x;
  vec2 uv = clamp(q / max(u_size, vec2(1.0)), vec2(0.0005), vec2(0.9995));
  return flipUv(uv);
}

vec3 backdrop(vec2 st) {
  return texture(u_texture, st).rgb;
}

float blurNoise(vec2 p) {
  return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

// Golden-angle Vogel disk blur on live backdrop (9 interleaved taps for 120Hz mobile GPUs)
vec3 frosted(vec2 p, float sigma, vec2 fragPx) {
  if (sigma <= 0.05) return backdrop(toUv(p));
  vec3 sum = vec3(0.0);
  float total = 0.0;
  float spin = 6.2831853 * blurNoise(fragPx);
  float invVar = -0.5 / max(sigma * sigma, 1e-4);
  for (int i = 0; i < 9; i++) {
    float f = float(i) + 0.5;
    float r = sqrt(f / 9.0) * 2.25 * sigma;
    float a = f * 2.39996323 + spin;
    float w = exp(r * r * invVar);
    sum += backdrop(toUv(p + r * vec2(cos(a), sin(a)))) * w;
    total += w;
  }
  return sum / max(total, 1e-4);
}

// Single-pass 9-tap frosted chromatic dispersion (8x fewer texture fetches than 3x blur)
vec3 frostedSplit(vec2 p, vec2 spread, float sigma, vec2 fragPx) {
  if (sigma <= 0.05) {
    return vec3(
      backdrop(toUv(p + spread * 0.7778)).r,
      backdrop(toUv(p)).g,
      backdrop(toUv(p - spread * 0.7778)).b
    );
  }
  vec3 sum = vec3(0.0);
  float total = 0.0;
  float spin = 6.2831853 * blurNoise(fragPx);
  float invVar = -0.5 / max(sigma * sigma, 1e-4);
  vec2 sp = spread * 0.7778;
  for (int i = 0; i < 9; i++) {
    float f = float(i) + 0.5;
    float r = sqrt(f / 9.0) * 2.25 * sigma;
    float a = f * 2.39996323 + spin;
    vec2 ofs = r * vec2(cos(a), sin(a));
    float w = exp(r * r * invVar);
    vec2 bp = p + ofs;
    sum.r += backdrop(toUv(bp + sp)).r * w;
    sum.g += backdrop(toUv(bp)).g * w;
    sum.b += backdrop(toUv(bp - sp)).b * w;
    total += w;
  }
  return sum / max(total, 1e-4);
}

vec3 bent(vec2 p, vec2 bend, float split) {
  if (abs(split) < 1e-4) return backdrop(toUv(p + bend));
  return vec3(
    backdrop(toUv(p + bend * (1.0 + split))).r,
    backdrop(toUv(p + bend)).g,
    backdrop(toUv(p + bend * (1.0 - split))).b
  );
}

float roundRect(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float bodyRect(vec2 p, vec4 r) {
  float rad = p.x < 0.0 ? (p.y < 0.0 ? r.x : r.w) : (p.y < 0.0 ? r.y : r.z);
  return roundRect(p, u_geom.zw, rad);
}

float melt(float a, float b, float k) {
  float kk = max(k, 1e-3);
  float h = clamp(0.5 + 0.5 * (a - b) / kk, 0.0, 1.0);
  return mix(a, b, h) - kk * h * (1.0 - h);
}

float bodyShape(vec2 p) {
  float body = bodyRect(p - vec2(u_stretch.z, 0.0), u_corners);
  if (u_drop.y > 0.0) {
    float d = length(p - vec2(u_drop.x, 0.0)) - u_drop.y;
    body = melt(d, body, u_drop.z);
  }
  if (u_drop.w > 0.5) {
    float x[4] = float[4](u_dropsX.x, u_dropsX.y, u_dropsX.z, u_dropsX.w);
    float r[4] = float[4](u_dropsR.x, u_dropsR.y, u_dropsR.z, u_dropsR.w);
    for (int i = 0; i < 4; i++) {
      if (float(i) >= u_drop.w) break;
      if (r[i] > 0.0) {
        body = melt(length(p - vec2(x[i], 0.0)) - r[i], body, u_drop.z);
      }
    }
  }
  return body;
}

float blobSoft(vec2 p) {
  float k = u_blobOpt.y;
  if (u_blobOpt.w > 0.0) {
    float n = (p.x - u_blobOpt.z) / u_blobOpt.w;
    k *= exp(0.2 - sqrt(n * n + 0.04));
  }
  return max(k, 1e-3);
}

float selfShape(vec2 p) {
  float s = bodyShape(p);
  if (u_blobOpt.y <= 0.0) return s;
  return melt(roundRect(p - u_blob.xy, u_blob.zw, u_blobOpt.x), s, blobSoft(p));
}

float shape(vec2 p) {
  float s = selfShape(p);
  if (u_near0Opt.z > 0.5) {
    float d = roundRect(p - u_near0.xy, u_near0.zw, u_near0Opt.x);
    s = melt(d, s, max(u_near0Opt.y, 1e-3));
  }
  return s;
}

float caster(vec2 p) {
  return (u_blobOpt.y > 0.0 && u_blobLook.w > 0.5) ? bodyShape(p) : shape(p);
}

float field(vec2 p) {
  float bandR = max(u_corners.x, u_stretch.w);
  vec4 fc = max(u_corners, vec4(bandR));
  float f = bodyRect(p - vec2(u_stretch.z, 0.0), fc);
  if (u_blobOpt.y > 0.0) {
    f = melt(roundRect(p - u_blob.xy, u_blob.zw, u_blobOpt.x), f, blobSoft(p));
  }
  if (u_near0Opt.z > 0.5) {
    float d = roundRect(p - u_near0.xy, u_near0.zw, max(u_near0Opt.x, bandR));
    f = melt(d, f, max(u_near0Opt.y, 1e-3));
  }
  return f;
}

float dim1(float k) { return pow(clamp(k, 0.0, 1.0), 1.0 / 2.2); }
vec3 dim3(vec3 k) { return pow(clamp(k, 0.0, 1.0), vec3(1.0 / 2.2)); }

float heightFromDist(float d, float bevel) {
  float t = pow(clamp(-d / max(bevel, 1.0), 0.0, 1.0), 1.0 / 1.4);
  return sqrt(max(1.0 - (1.0 - t) * (1.0 - t), 0.0));
}

float radialRatio(float d) {
  float span = max(min(u_geom.z, u_geom.w) * u_opticsC.y / 0.35, 1e-3);
  return clamp(1.0 - abs(d) / span, 0.0, 1.0);
}

vec2 radialBend(vec2 q, float d, float cssPx) {
  vec2 c = q - vec2(u_stretch.z, 0.0);
  float k = pow(radialRatio(d), u_opticsC.x) * smoothstep(1.5 * cssPx, -0.5 * cssPx, d);
  return -c / max(length(c), 1e-4) * k * u_opticsC.z;
}

void main() {
  vec2 fragPx = FlutterFragCoord().xy;
  float unit = max(u_scale.x, 1e-4);
  float devicePx = 1.0 / unit;
  float cssPx = u_scale.y / unit;
  vec2 center = u_geom.xy / unit;
  vec2 local = (fragPx / unit - center) / max(u_stretch.xy, vec2(1e-3));

  float dist = shape(local);
  float bevel = max(u_scale.z, 1.0);
  float refract = u_opticsA.x;
  float shadowAmount = u_surface.w * u_lightB.w;
  float shadowSoft = max(u_lineShadow.z, 1.0);
  float shadowOffset = u_lineShadow.w;

  float ny = local.y / max(u_geom.w, 1e-3);
  float nx = (local.x - u_stretch.z) / max(u_geom.z, 1e-3);
  float ly = local.y;

  // Drop shadow
  float vFade = smoothstep(-0.1, 0.9, ny) * 0.92 + 0.08;
  float outside = mix(smoothstep(-4.0, 14.0, dist), 1.0, u_near0Opt.w);
  float nearSh = 1.0 - smoothstep(-6.0, shadowSoft, caster(local - vec2(0.0, shadowOffset)));
  float farSh = 1.0 - smoothstep(-10.0, shadowSoft * 1.5, caster(local - vec2(0.0, shadowOffset * 1.6)));
  float sh = clamp((nearSh + farSh) * shadowAmount * vFade * outside, 0.0, 0.85);
  vec4 outsideCol = vec4(0.0, 0.0, 0.0, 1.0 - dim1(1.0 - sh));

  // Glow & halo
  float glowAt = 0.0;
  if (u_glow.w > 0.0) {
    vec2 gd = (local - u_glow.xy) / max(u_glow.z, 1.0);
    glowAt = u_glow.w * exp(-dot(gd, gd));
    if (abs(u_frostEdgeCol.w) > 1e-4) {
      float haloAmt = abs(u_frostEdgeCol.w);
      float edgeDist = u_frostEdgeCol.w < 0.0
        ? roundRect(local - u_blob.xy, u_blob.zw, u_blobOpt.x)
        : bodyRect(local - vec2(u_stretch.z, 0.0), u_corners);
      float halo = glowAt * haloAmt * exp(-max(edgeDist, 0.0) / 28.0);
      float pageL = max(dot(u_surface.rgb, vec3(0.2126, 0.7152, 0.0722)), 1e-4);
      float pageMax = max(max(u_surface.r, u_surface.g), u_surface.b);
      float cover = clamp((pow(pageL, 1.0 / (1.0 + halo)) / pageL - 1.0) * pageMax / max(1.0 - pageMax, 1e-3), 0.0, 1.0);
      outsideCol = vec4(u_surface.rgb / max(pageMax, 1e-3) * cover, cover + outsideCol.a * (1.0 - cover));
    }
  }

  float aa = max(devicePx * 1.15, 1e-4);
  float mask = 1.0 - smoothstep(-aa, aa, dist);
  if (mask <= 0.0) {
    vec2 bgUv = flipUv(clamp(fragPx / max(u_size, vec2(1.0)), vec2(0.0005), vec2(0.9995)));
    vec4 bg = texture(u_texture, bgUv);
    fragColor = vec4(mix(bg.rgb, outsideCol.rgb, outsideCol.a), max(bg.a, outsideCol.a));
    return;
  }

  float lit = 1.0;
  if (u_blobOpt.y > 0.0) {
    lit = 1.0 - smoothstep(-2.0, 8.0, bodyRect(local - vec2(u_stretch.z, 0.0), u_corners));
  }
  float own = (1.0 - lit) * u_blobLook.w;
  float frostCover = mix(u_opticsA.w, u_blobMat.x, own);
  float frostBlur = mix(u_opticsB.x, u_blobMat.y, own);
  float bendCurve = mix(u_opticsC.x, u_blobMat.z, own);
  float edgeBand = mix(u_opticsC.y, u_blobMat.w, own);

  float e = 1.25;
  float distX = shape(local + vec2(e, 0.0));
  float distY = shape(local + vec2(0.0, e));
  float h = heightFromDist(dist, bevel);
  vec2 grad = vec2(heightFromDist(distX, bevel) - h, heightFromDist(distY, bevel) - h) / e;
  vec3 normal = normalize(vec3(-grad * 42.0, 1.0));
  float depth = clamp(1.0 - h, 0.0, 1.0);
  float edge = 1.0 - smoothstep(0.0, bevel * edgeBand, -dist);
  vec2 dir = normalize(vec2(distX - dist, distY - dist) + 1e-6);

  vec2 lensOrigin = center + vec2(u_stretch.w, 0.0);
  bool textured = u_lightDir.w > 0.5;
  vec3 glass;

  if (textured && u_bezel.x > 0.0) {
    float fd = field(local);
    vec2 way = normalize(vec2(field(local + vec2(e, 0.0)) - fd, field(local + vec2(0.0, e)) - fd) + 1e-6);
    float x = clamp(-dist / u_bezel.x, 0.0, 1.0);
    float pull = u_bezel.y * (1.0 - sqrt(max((2.0 - x) * x, 0.0)));
    vec2 middle = lensOrigin + vec2(u_stretch.z, 0.0);
    vec2 basePt = middle + (local - vec2(u_stretch.z, 0.0)) / max(u_bezel.z, 1e-3) - way * pull;
    vec2 spread = way * pull * u_bezel.w;
    bool split = dot(spread, spread) * unit * unit >= 0.04;
    if (frostBlur > 0.0) {
      glass = split
        ? frostedSplit(basePt, spread, frostBlur, fragPx)
        : frosted(basePt, frostBlur, fragPx);
    } else if (split) {
      vec3 a = backdrop(toUv(basePt + spread));
      vec3 b = backdrop(toUv(basePt + spread * 0.6667));
      vec3 c = backdrop(toUv(basePt + spread * 0.3333));
      vec3 d = backdrop(toUv(basePt));
      vec3 f = backdrop(toUv(basePt - spread * 0.3333));
      vec3 g = backdrop(toUv(basePt - spread * 0.6667));
      vec3 k = backdrop(toUv(basePt - spread));
      glass = vec3(
        (a.r + b.r * 0.6667 + c.r * 0.3333) * 0.5,
        (b.g * 0.3333 + c.g * 0.6667 + d.g + f.g * 0.6667 + g.g * 0.3333) / 3.0,
        (f.b * 0.3333 + g.b * 0.6667 + k.b) * 0.5
      );
    } else {
      glass = backdrop(toUv(basePt));
    }
    if (u_opticsB.w != 1.0) {
      glass = max(mix(vec3(dot(glass, vec3(0.2126, 0.7152, 0.0722))), glass, u_opticsB.w), 0.0);
    }
  } else if (textured && u_opticsC.z > 0.0) {
    float ratio = radialRatio(dist);
    vec2 rb = radialBend(local, dist, cssPx);
    if (frostBlur > 0.0) {
      vec3 frost = frosted(lensOrigin + local + rb, frostBlur * mix(1.0, u_opticsB.z, pow(ratio, 1.3)), fragPx);
      glass = u_opticsB.y < 1.0 ? mix(bent(lensOrigin + local, rb, u_opticsA.z * 0.35), frost, u_opticsB.y) : frost;
    } else {
      glass = bent(lensOrigin + local, rb, u_opticsA.z * 0.35);
    }
    if (u_opticsB.w != 1.0) {
      glass = max(mix(vec3(dot(glass, vec3(0.2126, 0.7152, 0.0722))), glass, u_opticsB.w), 0.0);
    }
  } else if (textured) {
    float bendEdge = edge;
    vec2 bendDir = dir;
    if (u_stretch.w > 0.0) {
      float fd = field(local);
      bendDir = normalize(vec2(field(local + vec2(e, 0.0)) - fd, field(local + vec2(0.0, e)) - fd) + 1e-6);
      bendEdge = 1.0 - smoothstep(0.0, u_stretch.w, -fd);
    }
    vec2 magnified = local / (u_opticsA.y * h + 1.0);
    vec2 bend = -bendDir * refract * pow(bendEdge, bendCurve);
    float split = u_opticsA.z * 0.35 * (1.0 - own);
    vec2 at = lensOrigin + magnified;
    if (frostBlur > 0.0) {
      vec3 frost = frosted(at + bend, frostBlur * mix(1.0, u_opticsB.z, pow(bendEdge, 1.3)), fragPx);
      glass = u_opticsB.y < 1.0 ? mix(bent(at, bend, split), frost, u_opticsB.y) : frost;
    } else {
      glass = bent(at, bend, split);
    }
    if (u_opticsB.w != 1.0) {
      glass = max(mix(vec3(dot(glass, vec3(0.2126, 0.7152, 0.0722))), glass, u_opticsB.w), 0.0);
    }
  } else {
    glass = mix(u_surface.rgb, u_color.rgb, 1.0 - edge * u_color.w);
  }

  // Top reflection
  float top = ((1.0 - smoothstep(-0.05, 0.75, ny)) * (1.0 - nx * 0.12) * u_lightB.x * 0.6 + u_lightB.y) * lit;
  vec3 topDim = dim3(1.0 - vec3(1.0, 1.0, 0.72) * top);
  glass *= topDim;

  // Frosted resting tint mix
  if (textured) {
    vec3 tintCol = mix(u_color.rgb, u_blobLook.rgb, own);
    vec3 restFrost = mix(u_frostCenter.rgb, u_frostEdgeCol.rgb, pow(depth, 1.6));
    vec3 tintTarget = u_color.w > 0.5 ? restFrost : tintCol;
    glass = mix(glass, tintTarget, frostCover);
  }

  // Inner shading
  float up = clamp(-dir.y, 0.0, 1.0);
  float right = clamp(dir.x, 0.0, 1.0);
  float left = clamp(-dir.x, 0.0, 1.0);
  float down = clamp(dir.y, 0.0, 1.0);
  float inner = u_lightA.w * lit;
  float innerBand = smoothstep(bevel * -0.19, bevel * -0.024, dist);
  glass *= dim1(1.0 - innerBand * (up + left * 0.6 + right * 0.3 + down * 0.15) * inner * 2.2);
  float deepBand = smoothstep(bevel * -0.73, bevel * -0.13, dist);
  glass *= dim1(1.0 - deepBand * left * inner * 2.0);
  float hx = (dist + bevel * 0.45) / (bevel * 0.26);
  float ring = exp(-hx * hx);
  glass *= dim1(1.0 - ring * (right * 0.9 + up * 0.5 + left * 0.4 + down * 0.3) * inner * 1.5);

  // Rim light + Fresnel
  float fresnel = pow(clamp(1.0 - normal.z, 0.0, 1.0), 6.0);
  float rimW = max(devicePx * 1.1, 1.0) * u_lightA.y;
  float rimLine = 1.0 - smoothstep(0.0, rimW * 1.6, abs(dist + rimW * 1.8));
  float fall = exp(-(ly / 30.0) * (ly / 30.0));
  float studio = right * right * fall * 0.9 + down * down * 0.2 + left * left * 0.55;
  float lightCos = dot(dir, u_lightDir.xy);
  float facing = clamp(lightCos, 0.0, 1.0);
  float away = clamp(-lightCos, 0.0, 1.0);
  float aimed = facing * facing * 0.9 + away * away * 0.55;
  float lean = u_lightDir.z * 0.4;
  float rimDir = mix(studio, aimed, lean);
  float front = mix(right, facing, lean);
  float back = mix(left, away, lean);
  vec3 rimCol = mix(vec3(1.0), vec3(0.92, 0.96, 1.05), down * 0.6);
  rimCol = mix(rimCol, vec3(0.6, 0.72, 0.88), back * 0.55);
  glass += rimCol * (rimLine * rimDir * u_lightA.x + fresnel * front * u_lightA.z * step(0.001, u_lightA.x)) * lit;

  // Press glow (GLOW)
  if (glowAt > 0.0) {
    float glassL = max(dot(glass, vec3(0.2126, 0.7152, 0.0722)), 1e-4);
    float glowHere = glowAt * mix(u_frostCenter.w, 1.0, lit);
    glass *= pow(glassL, 1.0 / (1.0 + glowHere)) / glassL;
  }

  // Pointer light (LIGHT)
  if (u_pointerLight.w > 0.0) {
    float white = u_pointerLight.w * max(1.0 - length(local - u_pointerLight.xy) / max(u_pointerLight.z, 1e-3), 0.0);
    if (white > 0.0) glass = mix(glass, vec3(1.0), min(white, 1.0));
  }

  // Caustic
  glass += vec3(1.0, 0.92, 0.86) * smoothstep(0.72, 0.98, depth) * down * u_lightB.z * lit;

  // Border + edge outline + bezel shine
  if (u_border.w > 0.0 && u_lineShadow.x > 0.0) {
    glass = mix(glass, u_border.rgb, smoothstep(-u_lineShadow.x - aa, -u_lineShadow.x + aa, dist) * u_border.w);
  }
  if (u_outline.w > 0.0 && u_lineShadow.y > 0.0) {
    glass = mix(glass, u_outline.rgb, smoothstep(-u_lineShadow.y - aa, -u_lineShadow.y + aa, dist) * u_outline.w);
  }
  if (u_opticsC.w > 0.0) {
    float toLight = abs(dir.x + dir.y);
    float along = max(-dist, 0.0) / (1.22 * cssPx * sqrt(max(1.0, toLight)));
    if (along < 1.0) {
      glass = mix(glass, vec3(1.0), u_opticsC.w * pow(min(1.0, toLight), 1.5) * (1.0 - pow(along, 1.5)));
    }
  }

  vec2 bgUv = flipUv(clamp(fragPx / max(u_size, vec2(1.0)), vec2(0.0005), vec2(0.9995)));
  vec4 bg = texture(u_texture, bgUv);
  vec4 outBase = vec4(mix(bg.rgb, outsideCol.rgb, outsideCol.a), max(bg.a, outsideCol.a));
  fragColor = mix(outBase, vec4(clamp(glass, 0.0, 1.0), 1.0), mask);
}
