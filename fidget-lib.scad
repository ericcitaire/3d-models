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

// ===========================================================================
// 2D profiles
// ===========================================================================

// Flower: one circle per petal + square spokes, plus a central core.
module flower(
    petals   = petal_count,
    distance = petal_distance,
    radius   = petal_radius,
    width    = petal_width
) {
    for (i = [0 : petals - 1]) {
        theta       = 360 * i / petals;
        petal_angle = (90 - theta) % 360;

        translate([sin(theta) * distance, cos(theta) * distance, 0])
            circle(radius);

        // The square is aligned with the petal axis.
        rotate(petal_angle)
            square([distance * 2, width], center = true);
    }

    circle(radius);
}

// Rounded flower: morphological closing (dilation then erosion).
// clip_radius is just a clipping disk, not the flower radius.
module rounded_flower(
    clip_radius = 30,
    dilation    = 1,
    erosion     = 1,
    petals      = petal_count,
    distance    = petal_distance,
    radius      = petal_radius,
    width       = petal_width
) {
    difference() {
        circle(clip_radius);

        minkowski() {
            difference() {
                circle(clip_radius);
                offset(dilation)
                    flower(petals, distance, radius, width);
            }
            circle(erosion);
        }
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

module fidget_body(spiral_shrink = -0.75) {
    color("red")
        intersection() {
            fillet();
            spiral(shrink = spiral_shrink, twist = twist, radius = petal_radius);
        }
}

module fidget_shell() {
    color("yellow")
        difference() {
            outer_shell(shell_radius = shell_radius);
            donut(ring_radius = ring_radius, tube_ratio = tube_ratio);
            spiral(twist = twist, radius = petal_radius);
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
