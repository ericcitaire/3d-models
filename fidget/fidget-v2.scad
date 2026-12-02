// ===========================================================================
// Fidget v2 — rounder petals, less twisted spiral, wider shell.
// Shared geometry: fidget-lib.scad
// ===========================================================================
include <fidget-lib.scad>

// --- Export selection ------------------------------------------------------
// "all" -> body + shell  (fidget-v2.stl)
// "in"  -> body only     (fidget-v2_in.stl)
// "out" -> shell only    (fidget-v2_out.stl)
// Override from the command line, e.g. -D 'part="in"'.
part = "all";

// --- Variations vs v1 ------------------------------------------------------
petal_radius = 4.8;   // v1: 4.5
twist        = -220;  // v1: -300
ring_radius  = 41;    // v1: 39
tube_ratio   = 1.75;  // v1: 1.80
shell_radius = 22;    // v1: 21

// v2 has no printed parts to stay compatible with: use the profile that does
// not weld neighbouring petals (petal_radius 4.8 is already past the limit of
// the legacy profile).
fillet_scope = "branch";

build(part);
