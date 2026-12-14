
main :: () {
	aspect_ratio = 16.0 / 9.0;
	image_width = 100;
	
	samples_per_pixel = 100;
	max_depth = 50;
	vfov = 20;
	look_from = .{-2, 2, 1};
	look_at = .{0, 0, -1};
	vup = .{0, 1, 0};

	defocus_angle = 10.0;
	focus_dist = 3.4;

	// world
	world: HITTABLE_LIST;

	material_ground := MATERIAL.{kind = .LAMBERTIAN, albedo = .{0.8, 0.8, 0}};
	material_center := MATERIAL.{kind = .LAMBERTIAN, albedo = .{0.1, 0.2, 0.5}};
	material_left := dielectric_make(1.50);
	material_bubble := dielectric_make(1.00 / 1.50);
	material_right := metal_make(.{0.8, 0.6, 0.2}, 1.0);

	list_add(*world, .{kind = .SPHERE, sphere = sphere_make(.{ 0.0, -100.5, -1.0}, 100.0, material_ground)});
	list_add(*world, .{kind = .SPHERE, sphere = sphere_make(.{ 0.0,    0.0, -1.2},   0.5, material_center)});
	list_add(*world, .{kind = .SPHERE, sphere = sphere_make(.{-1.0,    0.0, -1.0},   0.5, material_left)});
	list_add(*world, .{kind = .SPHERE, sphere = sphere_make(.{-1.0,    0.0, -1.0},   0.4, material_bubble)});
	list_add(*world, .{kind = .SPHERE, sphere = sphere_make(.{ 1.0,    0.0, -1.0},   0.5, material_right)});

	// camera
	initialize();
	
	print("\n\n\n");

	render(*world);
}

write_color :: (top: Vector3, bottom: Vector3) {
	print("\e[38;2;%;%;%;48;2;%;%;%m▀",
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(top.x))),
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(top.y))),
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(top.z))),
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(bottom.x))),
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(bottom.y))),
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(bottom.z))));
}


#load "ray.jai";
#load "hittable.jai";
#load "interval.jai";
#load "camera.jai";
#load "utils.jai";
#load "material.jai";

#import "Basic";
#import "Math";
