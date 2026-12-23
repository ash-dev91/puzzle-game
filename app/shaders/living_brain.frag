#version 460 core
#include <flutter/runtime_effect.glsl>

// Soft light drifting through one area of the brain.
precision mediump float;

uniform float uTime;   // seconds, wrapped so that every wave loops
uniform float uFlow;   // how lively this area is, 0 to 1
uniform float uPulse;  // the crowned area's heartbeat, 0 to 1
uniform vec4 uColour;

out vec4 fragColour;

void main() {
  vec2 p = FlutterFragCoord().xy * 0.02;
  vec2 q = p + 0.9 * vec2(sin(p.y * 1.7 + uTime * 0.45),
                          cos(p.x * 1.5 - uTime * 0.40));
  float wave = sin(q.x * 1.9 + uTime * 0.35)
             + sin(q.y * 2.3 - uTime * 0.30)
             + sin((q.x + q.y) * 1.4 + uTime * 0.25);
  float light = smoothstep(0.1, 2.4, wave) * uFlow;
  float shade = smoothstep(-0.1, -2.4, wave) * uFlow;
  vec3 colour = mix(uColour.rgb, vec3(1.0), light * 0.42 + uPulse * 0.16);
  colour *= 1.0 - shade * 0.22;
  fragColour = vec4(colour, 1.0) * uColour.a;
}
