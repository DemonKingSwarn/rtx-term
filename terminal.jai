
main :: () {
	aspect_ratio := 16.0 / 9.0;
	image_width := 100;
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

	y := 0;
	while y < image_height {
		for x: 0..image_width-1 {
			top := pixel_color_at(x, y, pixel00_loc, pixel_delta_u, pixel_delta_v, camera_center, world);
			bottom := top;

			if y + 1 < image_height {
				bottom = pixel_color_at(x, y + 1, pixel00_loc, pixel_delta_u, pixel_delta_v, camera_center, world);
			}

			write_color(top, bottom);
		}
		print("\e[0m\n");
		y += 2;
	}
}

write_color :: (top: Vector3, bottom: Vector3) {
	print("\e[38;2;%;%;%;48;2;%;%;%m▀",
		cast(int)(255.999 * top.x),    cast(int)(255.999 * top.y),    cast(int)(255.999 * top.z),
		cast(int)(255.999 * bottom.x), cast(int)(255.999 * bottom.y), cast(int)(255.999 * bottom.z));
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

pixel_color_at :: (x: int, y: int, pixel00_loc: Vector3, pixel_delta_u: Vector3, pixel_delta_v: Vector3, camera_center: Vector3, world: HITTABLE_LIST) -> Vector3 {
	pixel_center := pixel00_loc + (cast(float) x * pixel_delta_u) + (cast(float) y * pixel_delta_v);
	ray_direction := pixel_center - camera_center;
	r := ray_make(camera_center, ray_direction);
	return ray_color(*r, world);
}

#load "ray.jai";
#load "hittable.jai";

#import "Basic";
#import "Math";
