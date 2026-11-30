$fn = $preview ? 20 : 100;
height = 50;

module flower() {
    n = 8;
    s = 15;
    r = 3.6;
    w = 0.1;
    for (i = [0 : n - 1]) {
        translate([sin(360 * i / n) * s, cos(360 * i / n) * s, 0 ])
        circle(r);
        rotate(360 * i / n) square([s * 2, w], center = true);
    }
}

module rounded_flower() {
    difference() {
        circle(30);
        minkowski() {
            difference() {
                circle(30);
                offset(2) flower();
            }
            circle(.5);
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
    r = 18.5;
    h = height;
    f = 13;
    translate([0, 0, h / 2]) scale([1, 1, 1]) sphere(r = r * 1.4, h = f);
}


module donut() {
    h = height;
    r = h / 2;
    translate([0, 0, r])
    rotate_extrude() {
    translate([36, 0, 0])
        circle(r = r);
    }
}
/*
color("red") intersection() {
    fillet();
    spiral(-.7);
}
*/
color("yellow") difference() {
    c = 1.2;
    union() {
        cylinder(r1 = 25 - c, r2 = 25, h = c);
        translate([0, 0, c]) cylinder(r = 25, h = height - c * 2);
        translate([0, 0, height - c]) cylinder(r1 = 25, r2 = 25 - c, h = c);
    }
    donut();
    spiral();
}
