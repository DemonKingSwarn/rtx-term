
ray :: struct {
	orig: Vector3;
	dir: Vector3;
}

at :: (r: ray, t: float) -> Vector3 {
	return r.orig + t*r.dir;
}

ray_make :: (origin: Vector3, direction: Vector3) -> ray {
	r: ray;
	r.orig = origin;
	r.dir = direction;
	return r;
}

ray_init :: (r: *ray, origin: Vector3, direction: Vector3) {
	r.orig = origin;
	r.dir = direction;
}

