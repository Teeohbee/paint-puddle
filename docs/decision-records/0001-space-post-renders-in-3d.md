# 1. Space Post renders in 3D on a plane

Date: 2026-12-21

## Status

Accepted

## Context

Space Post's planets and Bop come from Bop the Comet's 3D body builder. The prototype first baked them into 2D
textures and drew everything else in code. A spike rendered the same simulation as a Node3D scene instead, with
flight on the XZ plane and a tilted perspective camera, so both views could be compared on identical flight.

## Decision

Space Post renders in 3D. Flight stays 2D on the plane; the HUD stays on a CanvasLayer.

Bop's body builder is copied into Space Post, not shared with Bop the Comet.

## Consequences

- Bop's lean, squash and tail, and the planets' faces, are real 3D, and orbits read with depth.
- Frame time is higher: 13.9 ms GPU against 4.0 ms for 2D on an M4 at 1080p. The Steam Machine renders 3D at the
  TV's resolution, so a 4K TV needs a lower 3D render scale.
- Fixes to the body builder in either game are copied across by hand until it is worth sharing.
