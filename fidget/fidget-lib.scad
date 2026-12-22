// ===========================================================================
// Fidget: twisted flower inside an ellipsoid
// Shared geometry.
//
// Variant files (fidget-v1.scad, fidget-v2.scad) include this library,
// override the few parameters that differ, then call build(part).
// Do not add a top-level render call here: this file only defines geometry.
// ===========================================================================

// --- Global settings -------------------------------------------------------
$fn = $preview ? 20 : 100;
height = 50;

// Shared flower profile (single source of truth)
petal_count    = 8;
petal_distance = 15;
petal_radius   = 4.5;
petal_width    = 2.5;

// --- Variant parameters ----------------------------------------------------
// Overridden by fidget-v1.scad / fidget-v2.scad before build() is called.
// The values below are the v1 defaults.
// These must stay variables: literal module defaults could not be overridden.
twist        = -300;
ring_radius  = 39;
tube_ratio   = 1.8;
shell_radius = 21;

// --- Flower profile option -------------------------------------------------
// Fillet algorithm of the 2D flower, overridden by the variants:
//   "branch" -> one fillet per petal+spoke: neighbouring petals never merge.
//   "flower" -> legacy single fillet, frozen: identical profile to the v1
//               shells already printed. Do not change it.
fillet_scope = "branch";

// ===========================================================================
// 2D profiles
// ===========================================================================

// One petal with its spoke, the petal axis at angle theta. Shared by both
// fillet strategies; the central core is added separately.
module floret(
    distance = petal_distance,
    radius   = petal_radius,
    width    = petal_width,
    theta    = 0
) {
    translate([sin(theta) * distance, cos(theta) * distance, 0])
        circle(radius);

    // The square is aligned with the petal axis.
    rotate((90 - theta) % 360)
        square([distance * 2, width], center = true);
}

// Flower: one circle per petal + square spokes, plus a central core.
// Kept as-is: the "flower" strategy must reproduce the printed v1 profile.
module flower(
    petals   = petal_count,
    distance = petal_distance,
    radius   = petal_radius,
    width    = petal_width
) {
    for (i = [0 : petals - 1])
        floret(distance, radius, width, theta = 360 * i / petals);

    circle(radius);
}

// Fillet of the given shape(s): inverted Minkowski, i.e. morphological
// closing with a disk of radius `erosion`. `dilation` compensates so the
// outline does not move (keep dilation == erosion).
// clip_radius only bounds the intermediate complement, not the result.
module filleted(
    dilation    = 1,
    erosion     = 1,
    clip_radius = 30
) {
    difference() {
        circle(clip_radius);

        minkowski() {
            difference() {
                circle(clip_radius);
                offset(dilation) union() children();
            }
            circle(erosion);
        }
    }
}

// Rounded flower.
//   "branch": the closing disk only sees one branch, so it can only round
//     that branch's junctions (petal/spoke/core). Applied to the whole flower
//     instead, it bridges any gap narrower than ~2 * erosion and welds
//     neighbouring petals as soon as
//         2 * distance * sin(180 / petals) - 2 * radius  <  ~2 * erosion
//     (with the defaults: from petal_radius ~ 4.85).
//   "flower": legacy closing over the whole flower, see fillet_scope.
module rounded_flower(
    clip_radius = 30,
    dilation    = 1,
    erosion     = 1,
    petals      = petal_count,
    distance    = petal_distance,
    radius      = petal_radius,
    width       = petal_width
) {
    if (fillet_scope == "branch") {
        // Explicit union: callers may wrap the result in intersection().
        union() {
            for (i = [0 : petals - 1])
                filleted(dilation, erosion, clip_radius) {
                    floret(distance, radius, width, theta = 360 * i / petals);
                    circle(radius);
                }
        }
    } else if (fillet_scope == "flower") {
        filleted(dilation, erosion, clip_radius)
            flower(petals, distance, radius, width);
    } else {
        assert(false, str("fillet_scope must be \"branch\" or \"flower\", got \"",
                          fillet_scope, "\""));
    }
}

// ===========================================================================
// 3D parts
// ===========================================================================

// Twisted extrusion of the profile, with a slight shrink/expand.
module spiral(
    shrink       = 0,
    total_height = height,
    twist,
    expand       = 0.1,
    petals       = petal_count,
    distance     = petal_distance,
    radius       = petal_radius,
    width        = petal_width
) {
    linear_extrude(height = total_height, twist = twist)
        minkowski() {
            offset(shrink)
                rounded_flower(
                    petals   = petals,
                    distance = distance,
                    radius   = radius,
                    width    = width
                );
            circle(expand);
        }
}

// Clipping ellipsoid (not a true fillet).
module fillet(
    radius       = 19,
    total_height = height,
    z_stretch    = 1.2,
    sphere_scale = 1.25
) {
    translate([0, 0, total_height / 2])
        scale([1, 1, z_stretch])
            sphere(r = radius * sphere_scale);
}

// Clipping torus.
module donut(
    total_height = height,
    ring_radius,
    tube_ratio
) {
    tube_radius = total_height / tube_ratio;

    translate([0, 0, total_height / 2])
        rotate_extrude()
            translate([ring_radius, 0, 0])
                circle(r = tube_radius);
}

// Chamfered cylindrical shell.
module outer_shell(
    chamfer      = 1.5,
    shell_radius,
    total_height = height
) {
    union() {
        cylinder(r1 = shell_radius - chamfer, r2 = shell_radius, h = chamfer);
        translate([0, 0, chamfer])
            cylinder(r = shell_radius, h = total_height - chamfer * 2);
        translate([0, 0, total_height - chamfer])
            cylinder(r1 = shell_radius, r2 = shell_radius - chamfer, h = chamfer);
    }
}

// ===========================================================================
// Assembly
// ===========================================================================

module fidget_body(spiral_shrink = -.80) {
    color("red")
        intersection() {
            fillet();
            spiral(shrink = spiral_shrink, twist = twist, radius = petal_radius);
        }
}

module fidget_shell(spiral_shrink = .10) {
    color("yellow")
        difference() {
            outer_shell(shell_radius = shell_radius);
            donut(ring_radius = ring_radius, tube_ratio = tube_ratio);
            spiral(shrink = spiral_shrink, twist = twist, radius = petal_radius);
        }
}

// Render the selected part: "all", "in" (body) or "out" (shell).
module build(which = "all") {
    if (which == "all") {
        fidget_body();
        fidget_shell();
    } else if (which == "in") {
        fidget_body();
    } else if (which == "out") {
        fidget_shell();
    } else {
        echo(str("WARNING: unknown part '", which,
                 "' (expected \"all\", \"in\" or \"out\")"));
    }
}
