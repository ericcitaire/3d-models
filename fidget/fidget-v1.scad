// ===========================================================================
// Fidget v1 — narrow petals, tightly twisted spiral, compact shell.
// Shared geometry: fidget-lib.scad
// ===========================================================================
include <fidget-lib.scad>

// --- Export selection ------------------------------------------------------
// "all" -> body + shell  (fidget-v1.stl)
// "in"  -> body only     (fidget-v1_in.stl)
// "out" -> shell only    (fidget-v1_out.stl)
// Override from the command line, e.g. -D 'part="in"'.
part = "all";

// --- Variations vs v2 ------------------------------------------------------
petal_radius = 4.5;   // v2: 4.8
twist        = -300;  // v2: -220
ring_radius  = 39;    // v2: 41
tube_ratio   = 1.8;   // v2: 1.75
shell_radius = 21;    // v2: 22

// v1 shells are already printed: keep the exact flower profile they were
// cut with, even though it lets the fillet run into the gaps between petals.
fillet_scope = "flower";

build(part);
