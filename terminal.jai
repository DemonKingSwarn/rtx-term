
main :: () {
	aspect_ratio := 16.0 / 9.0;
	image_width := 50;
	image_height := cast(int)(image_width / aspect_ratio);
	image_height = ifx image_height < 1 then 1 else image_height;

	// world
	world: HITTABLE_LIST;

	list_add(*world, .{kind = .SPHERE, sphere = .{center = .{0, 0, -1}, radius = 0.5}});
	list_add(*world, .{kind = .SPHERE, sphere = .{center = .{0, -100.5, -1}, radius = 100}});

	// camera
	focal_length := 1.0;
	viewport_height := 2.0;
	viewport_width := viewport_height * (cast(float) image_width / cast(float) image_height);
	camera_center := Vector3.{0, 0, 0};

	viewport_u := Vector3.{viewport_width, 0, 0};
	viewport_v := Vector3.{0, -viewport_height, 0};

	pixel_delta_u := viewport_u / cast(float)image_width;
	pixel_delta_v := viewport_v / cast(float)image_height;

	viewport_upper_left := camera_center - Vector3.{0, 0, focal_length} - 0.5 * viewport_u - 0.5 * viewport_v;
	pixel00_loc := viewport_upper_left + 0.5 * (pixel_delta_u + pixel_delta_v);

	print("\n\n\n");

	for y: 0..image_height-1 {
		for x: 0..image_width-1 {
			pixel_center := pixel00_loc + (cast(float) x * pixel_delta_u) + (cast(float) y * pixel_delta_v);
			ray_direction := pixel_center - camera_center;
			r := ray_make(camera_center, ray_direction);
			pixel_color := ray_color(*r, world);
			write_color(pixel_color);
		}
		print("\e[0m\n");
	}
}

write_color :: (color: Vector3) {
	r := color.x; 
	g := color.y; 
	b := color.z;

	rbyte := cast(int)(255.999 * r);
	gbyte := cast(int)(255.999 * g);
	bbyte := cast(int)(255.999 * b);

	print("\e[38;2;%;%;%m██", rbyte, gbyte, bbyte);
}

ray_color :: (r: *ray, world: HITTABLE_LIST) -> Vector3 {
	rec: HIT_RECORD;
	if hit_list(*world, r, 0.001, FLOAT32_INFINITY, *rec) {
		return 0.5 * (rec.normal + Vector3.{1, 1, 1});
	}

	unit_direction := unit_vector(r.dir);
	a := 0.5*(unit_direction.y + 1.0);
	return (1.0-a)*Vector3.{1.0, 1.0, 1.0} + a * Vector3.{0.5, 0.7, 1.0};
}

#load "ray.jai";
#load "hittable.jai";

#import "Basic";
#import "Math";
