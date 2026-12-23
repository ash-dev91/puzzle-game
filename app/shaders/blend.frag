#version 460 core
#include <flutter/runtime_effect.glsl>

// Up to four colours that run into each other, along a line or around a point.
precision highp float;

uniform vec2 uFrom;    // the start of the line, or the middle of the circle
uniform vec2 uWay;     // from there to the end of the line or to the edge
uniform float uRound;  // 1 for a circle, 0 for a line
uniform vec4 uStops;   // where each colour is on the way, from 0 to 1
uniform vec4 uFirst;
uniform vec4 uSecond;
uniform vec4 uThird;
uniform vec4 uFourth;

out vec4 fragColour;

void main() {
  vec2 spot = FlutterFragCoord().xy - uFrom;
  float along = uRound > 0.5 ? length(spot) / length(uWay)
                             : dot(spot, uWay) / dot(uWay, uWay);
  // Two colours in one place change at once, without a division by zero.
  vec3 gaps = max(uStops.yzw - uStops.xyz, vec3(0.00001));
  vec3 parts = clamp((along - uStops.xyz) / gaps, 0.0, 1.0);
  vec4 colour = mix(uFirst, uSecond, parts.x);
  colour = mix(colour, uThird, parts.y);
  colour = mix(colour, uFourth, parts.z);
  fragColour = vec4(colour.rgb * colour.a, colour.a);
}
