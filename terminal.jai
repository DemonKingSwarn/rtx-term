
main :: () {
	aspect_ratio := 16.0 / 9.0;
	image_width := 50;
	image_height := cast(int)(image_width / aspect_ratio);
	image_height = ifx image_height < 1 then 1 else image_height;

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
			pixel_color := ray_color(*r);
			//pixel_color := Vector3.{cast(float)x / cast(float)(WIDTH - 1), cast(float)y / cast(float)(HEIGHT - 1), 0.0};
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

hit_sphere :: (center: Vector3, radius: float, r: *ray) -> float {
	oc := center - r.orig;
	a := dot(r.dir, r.dir);
	b := -2.0 * dot(r.dir, oc);
	c := dot(oc, oc) - radius * radius;
	discriminant := b * b - 4 * a * c;

	if  discriminant < 0 {
		return -1.0;
	} else {
		return (-b - sqrt(discriminant) ) / (2.0 * a);
	}
}

ray_color :: (r: *ray) -> Vector3 {
	t := hit_sphere(Vector3.{0, 0, -1}, 0.5, r);
	if t > 0.0 {
		N := unit_vector(at(r, t) - Vector3.{0, 0, -1});
		return 0.5 * Vector3.{N.x + 1, N.y + 1, N.z + 1};
	}

	unit_direction := unit_vector(r.dir);
	a := 0.5*(unit_direction.y + 1.0);
	return (1.0-a)*Vector3.{1.0, 1.0, 1.0} + a * Vector3.{0.5, 0.7, 1.0};
}

#load "ray.jai";

#import "Basic";
#import "Math";
