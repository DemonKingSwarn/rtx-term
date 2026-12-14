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
