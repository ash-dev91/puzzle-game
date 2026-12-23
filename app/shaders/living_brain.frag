#version 460 core
#include <flutter/runtime_effect.glsl>

// Light flowing through one area of the brain.
//
// Medium precision is only 16 bits on many phones. The time then moves in
// visible steps after a minute, so everything here is in high precision.
precision highp float;

uniform float uTime;   // seconds, wrapped so that every wave loops
uniform float uFlow;   // how lively this area is, 0 to 1
uniform float uPulse;  // a flash or a heartbeat, 0 to 1
uniform vec4 uColour;
uniform vec3 uTouch;   // where a finger touched, and how many seconds ago

out vec4 fragColour;

void main() {
  vec2 spot = FlutterFragCoord().xy;
  vec2 p = spot * 0.02;
  vec2 q = p + 0.8 * vec2(sin(p.y * 1.7 + uTime * 0.80),
                          cos(p.x * 1.5 - uTime * 0.70));
  vec2 r = q + 0.45 * vec2(sin(q.y * 2.3 - uTime * 0.95),
                           cos(q.x * 2.1 + uTime * 0.85));
  float wave = sin(r.x * 1.9 + uTime * 0.75)
             + sin(r.y * 2.3 - uTime * 0.65)
             + sin((r.x + r.y) * 1.4 + uTime * 0.50);
  float light = smoothstep(0.1, 2.5, wave);
  float shade = smoothstep(-0.1, -2.5, wave);

  // Soft bright bands that wander between the waves.
  float thread = 1.0 - abs(sin(r.x * 1.25 - r.y * 1.6 + uTime * 0.60));
  thread *= thread;
  thread *= thread;

  // Round like a ball, with the light from the top left.
  vec2 off = (spot - vec2(140.0, 88.0)) / vec2(262.0, 214.0);
  float ball = 1.0 - dot(off, off);

  // A ring that runs out from the finger.
  float away = distance(spot, uTouch.xy) - 230.0 * uTouch.z;
  float ring = exp(-away * away / 700.0) * exp(-2.4 * uTouch.z);

  vec3 hot = mix(uColour.rgb, vec3(1.0), 0.72);
  vec3 colour = uColour.rgb * (0.80 + 0.26 * ball);
  colour *= 1.0 - 0.30 * shade * uFlow;
  colour = mix(colour, hot, uFlow * (0.44 * light + 0.22 * thread));
  colour = mix(colour, vec3(1.0),
               clamp(0.62 * uPulse + 0.55 * ring * (0.25 + 0.75 * uFlow),
                     0.0, 0.85));
  fragColour = vec4(colour, 1.0) * uColour.a;
}
