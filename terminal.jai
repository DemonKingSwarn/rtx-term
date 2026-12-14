
main :: () {
	aspect_ratio = 16.0 / 9.0;
	image_width = 100;
	
	samples_per_pixel = 500;
	max_depth = 50;
	vfov = 20;
	look_from = .{13, 2, 3};
	look_at = .{0, 0, 0};
	vup = .{0, 1, 0};

	defocus_angle = 0.6;
	focus_dist = 10.0;

	// world
	world: HITTABLE_LIST;

	material_ground := MATERIAL.{kind = .LAMBERTIAN, albedo = .{0.5, 0.5, 0.5}};
	list_add(*world, .{kind = .SPHERE, sphere = sphere_make(.{ 0.0, -1000, -1.0}, 1000, material_ground)});

	for a: -11..11 {
		for b: -11..11 {
			choose_mat := random_float();
			center := Vector3.{a + 0.9*random_float(), 0.2, b + 0.9*random_float()};

			if length(center - Vector3.{4, 0.2, 0}) > 0.9 {
				sphere_material: MATERIAL;

				if choose_mat < 0.8 {
					albedo := random_vec();
					sphere_material = .{kind = .LAMBERTIAN, albedo = albedo};
					list_add(*world, .{kind = .SPHERE, sphere = sphere_make(center, 0.2, sphere_material)});
				} else if choose_mat < 0.95 {
					albedo := random_vec(0.5, 1.0);
					fuzz := random_float(0, 0.5);
					sphere_material = metal_make(albedo, fuzz);
					list_add(*world, .{kind = .SPHERE, sphere = sphere_make(center, 0.2, sphere_material)});
				} else {
					sphere_material = dielectric_make(1.5);
					list_add(*world, .{kind = .SPHERE, sphere = sphere_make(center, 0.2, sphere_material)});
				}
			}
		}
	}

	material1 := dielectric_make(1.5);
	list_add(*world, .{
		kind = .SPHERE,
		sphere = sphere_make(.{0, 1, 0}, 1.0, material1)
	});

	material2 := MATERIAL.{kind = .LAMBERTIAN, albedo = .{0.4, 0.2, 0.1}};
	list_add(*world, .{
		kind = .SPHERE,
		sphere = sphere_make(.{-4, 1, 0}, 1.0, material2)
	});

	material3 := metal_make(.{0.7, 0.6, 0.5}, 0.0);
	list_add(*world, .{
		kind = .SPHERE,
		sphere = sphere_make(.{4, 1, 0}, 1.0, material3)
	});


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
