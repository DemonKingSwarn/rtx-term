
main :: () {
	aspect_ratio = 16.0 / 9.0;
	image_width = 100;
	image_height = cast(int)(image_width / aspect_ratio);
	image_height = ifx image_height < 1 then 1 else image_height;
	samples_per_pixel = 100;
	max_depth = 50;

	// world
	world: HITTABLE_LIST;

	list_add(*world, .{kind = .SPHERE, sphere = .{center = .{0, 0, -1}, radius = 0.5}});
	list_add(*world, .{kind = .SPHERE, sphere = .{center = .{0, -100.5, -1}, radius = 100}});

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

#import "Basic";
#import "Math";
