#import "Random";

random_float :: () -> float {
    return cast(float)(random_get() >> 40) * cast(float)(1.0 / 16777216.0);
}

random_float :: (min: float, max: float) -> float {
    return min + (max - min) * random_float();
}

random_vec :: () -> Vector3 {
	return Vector3.{random_float(), random_float(), random_float()};
}

random_vec :: (min: float, max: float) -> Vector3 {
	return Vector3.{random_float(min, max), random_float(min, max), random_float(min, max)};
}

random_unit_vector :: inline () -> Vector3{
    while true {
        p := random_vec(-1,1);
        lensq := length_squared(p);
        if (0.0 < lensq && lensq <= 1.0) {
            return p / sqrt(lensq);
		}
    }
}

random_on_hemisphere :: inline (normal: *Vector3) -> Vector3 {
	on_unit_sphere := random_unit_vector();
	if dot(on_unit_sphere, normal) > 0.0 {
		return on_unit_sphere;
	} else {
		return -on_unit_sphere;
	}
}

near_zero :: (v: Vector3) -> bool {
    s := 0.00000001;
    return abs(v.x) < s && abs(v.y) < s && abs(v.z) < s;
}

reflect :: inline (v: Vector3, n: Vector3) -> Vector3 {
    return v - (2.0 * dot(v, n)) * n;
}

refract :: inline (uv: Vector3, n: Vector3, etai_over_etat: float) -> Vector3 {
	cos_theta := min(dot(-uv, n), 1.0);
	r_out_perp := etai_over_etat * (uv + cos_theta * n);
	r_out_parallel := -sqrt(abs(1.0 - length_squared(r_out_perp))) * n;
	return r_out_perp + r_out_parallel;
}

deg_to_rad :: (x: float) -> float {
	return x * PI / 180;
}

random_in_unit_disk :: inline () -> Vector3 {
	while true {
		p := Vector3.{random_float(-1, 1), random_float(-1,1), 0};
		if length_squared(p) < 1  {
			return p;
		}
	}
}
