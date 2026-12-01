$fn = $preview ? 20 : 100;
height = 50;

module flower() {
    n = 8;
    s = 15;
    r = 4.5;
    w = 2.5;
    for (i = [0 : n - 1]) {
        translate([sin(360 * i / n) * s, cos(360 * i / n) * s, 0 ])
        circle(r);
        rotate(360 * i / n) square([s * 2, w], center = true);
    }
    circle(r);
}

module rounded_flower() {
    difference() {
        circle(30);
        minkowski() {
            difference() {
                circle(30);
                offset(1) flower();
            }
            circle(1);
        }
    }
}


module spiral(o = 0) {
    n = 8;
    s = 15;
    w = 1;
    linear_extrude(height = height, twist = -300)
    minkowski() {
        offset(o) rounded_flower();
        circle(.1);
    }
}

module fillet() {
    r = 20;
    h = height;
    translate([0, 0, h / 2]) scale([1, 1, 1.2]) sphere(r = r * 1.25);
}


module donut() {
    h = height;
    r = h / 1.75;
    translate([0, 0, h / 2])
    rotate_extrude() {
    translate([39, 0, 0])
        circle(r = r);
    }
}

color("red") intersection() {
    fillet();
    spiral(-.7);
}
/*
color("yellow") difference() {
    c = 1.5;
    r = 21;
    union() {
        cylinder(r1 = r - c, r2 = r, h = c);
        translate([0, 0, c]) cylinder(r = r, h = height - c * 2);
        translate([0, 0, height - c]) cylinder(r1 = r, r2 = r - c, h = c);
    }
    donut();
    spiral();
}
*/