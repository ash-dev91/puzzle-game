#version 460 core
#include <flutter/runtime_effect.glsl>

// Three colours that run into each other, along a line or around a point.
precision highp float;

uniform vec2 uFrom;    // the start of the line, or the middle of the circle
uniform vec2 uTo;      // the end of the line, or a point on the circle
uniform float uRound;  // 1 for a circle, 0 for a line
uniform vec3 uStops;   // where each colour is on the way, from 0 to 1
uniform vec4 uFirst;
uniform vec4 uSecond;
uniform vec4 uThird;

out vec4 fragColour;

void main() {
  vec2 way = uTo - uFrom;
  vec2 spot = FlutterFragCoord().xy - uFrom;
  float along = uRound > 0.5 ? length(spot) / length(way)
                             : dot(spot, way) / dot(way, way);
  vec2 parts = clamp((along - uStops.xy) / (uStops.yz - uStops.xy), 0.0, 1.0);
  vec4 colour = mix(mix(uFirst, uSecond, parts.x), uThird, parts.y);
  fragColour = vec4(colour.rgb * colour.a, colour.a);
}
