aspect_ratio : float = 1.0;
image_width : int = 100;
image_height : int;
samples_per_pixel : int = 10;
max_depth : int = 10;
vfov : float = 90;
defocus_angle : float = 0;
focus_dist : float = 10;

look_from : Vector3 = Vector3.{0, 0, 0};
look_at : Vector3 = Vector3.{0, 0, -1};
vup : Vector3 = Vector3.{0, 1, 0};

initialize :: () {
	image_height = cast(int)(image_width / aspect_ratio);
	image_height = ifx image_height < 1 then 1 else image_height;

	theta := deg_to_rad(vfov);
	h := tan(theta / 2);
	viewport_height = 2 * h * focus_dist;
	viewport_width = viewport_height * (cast(float) image_width / cast(float) image_height);
	center = look_from;

	pixel_samples_scale = 1.0 / samples_per_pixel;

	w = unit_vector(look_from - look_at);
	u = unit_vector(cross(vup, w));
	v = cross(w, u);

	viewport_u := viewport_width * u;
	viewport_v := viewport_height * -v;

	pixel_delta_u = viewport_u / cast(float)image_width;
	pixel_delta_v = viewport_v / cast(float)image_height;

	viewport_upper_left := center - (focus_dist * w) - viewport_u/2 - viewport_v/2;
	pixel00_loc = viewport_upper_left + 0.5 * (pixel_delta_u + pixel_delta_v);

	defocus_radius := focus_dist * tan(deg_to_rad(defocus_angle / 2));
	defocus_disk_u = u * defocus_radius;
	defocus_disk_v = v * defocus_radius;
}

render :: (world: *HITTABLE_LIST) {
	y := 0;
	while y < image_height {
		for x: 0..image_width-1 {
			top := pixel_color_at(x, y,  world);
			bottom := top;

			if y + 1 < image_height {
				bottom = pixel_color_at(x, y + 1,  world);
			}

			write_color(top, bottom);
		}
		print("\e[0m\n");
		y += 2;
	}
}

linear_to_gamma :: (linear_component: float) -> float {
	if linear_component > 0 {
		return sqrt(linear_component);
	}

	return 0;
}

#scope_file

ray_color :: (r: *ray, depth: int, world: HITTABLE_LIST) -> Vector3 {
	if depth <= 0 {
		return Vector3.{0, 0, 0};
	}

	rec: HIT_RECORD;
	if hit_list(*world, r, Interval.{0.001, INF}, *rec) {
		scattered: ray;
		attenuation: Vector3;

		if scatter(*rec.mat, r, *rec, *attenuation, *scattered) {
			bounced := ray_color(*scattered, depth - 1, world);
			return Vector3.{
				attenuation.x * bounced.x,
				attenuation.y * bounced.y,
				attenuation.z * bounced.z
			};
		}

		return Vector3.{0, 0, 0};
	}

	unit_direction := unit_vector(r.dir);
	a := 0.5*(unit_direction.y + 1.0);
	return (1.0-a)*Vector3.{1.0, 1.0, 1.0} + a * Vector3.{0.5, 0.7, 1.0};
}

pixel_color_at :: (x: int, y: int, world: *HITTABLE_LIST) -> Vector3 {
    pixel_center := pixel00_loc
        + cast(float)(x) * pixel_delta_u
        + cast(float)(y) * pixel_delta_v;

    pixel_color := Vector3.{0, 0, 0};
    for 1..samples_per_pixel {
        offset_x := random_float(-0.5, 0.5);
        offset_y := random_float(-0.5, 0.5);
        sample_point := pixel_center
            + offset_x * pixel_delta_u
            + offset_y * pixel_delta_v;

        r := ray_make(center, sample_point - center);
        pixel_color += ray_color(*r, max_depth, world);
    }

    return (1.0 / cast(float)(samples_per_pixel)) * pixel_color;
}

get_ray :: (i: int, j: int) -> ray {
	offset := sample_square();
	pixel_sample := pixel00_loc + ((i + offset.x) * pixel_delta_u) + ((j + offset.y) * pixel_delta_v);
	ray_origin := ifx defocus_angle <= 0 then center else defocus_disk_sample();
	ray_direction := pixel_sample - ray_origin;

	return ray_make(ray_origin, ray_direction);
}

sample_square :: () -> Vector3 {
	return Vector3.{random_float() - 0.5, random_float() - 0.5, 0};
}



defocus_disk_sample :: () -> Vector3 {
	p := random_in_unit_disk();
	return center + p.x * defocus_disk_u + p.y * defocus_disk_v;
}

focal_length : float;
viewport_width : float;
viewport_height : float;
pixel_samples_scale : float;

defocus_disk_u : Vector3;
defocus_disk_v : Vector3;
center : Vector3;
pixel_delta_u : Vector3;
pixel_delta_v : Vector3;
pixel00_loc : Vector3;
u, v, w : Vector3;

