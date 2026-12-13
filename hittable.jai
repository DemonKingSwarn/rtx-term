HIT_RECORD :: struct {
	p : Vector3;
	normal : Vector3;
	t : float;
	front_face: bool;
}

SPHERE :: struct {
	center: Vector3;
	radius: float;
}

HITTABLE_KIND :: enum {
	SPHERE;
}

HITTABLE :: struct {
	kind: HITTABLE_KIND;
	sphere: SPHERE;
}

HITTABLE_LIST :: struct {
	objects: [..] HITTABLE;
}

list_clear :: (list: *HITTABLE_LIST) {
	list.objects.count = 0;
}

list_add :: (list: *HITTABLE_LIST, object: HITTABLE) {
	array_add(*list.objects, object);
}

hit_list :: (list: *HITTABLE_LIST, r: *ray, ray_tmin: float, ray_tmax: float, rec: *HIT_RECORD) -> bool {
	temp_rec: HIT_RECORD;
	hit_anything := false;
	closest_so_far := ray_tmax;

	for *list.objects {
		if hit_object(it, r, ray_tmin, closest_so_far, *temp_rec) {
			hit_anything = true;
			closest_so_far = temp_rec.t;
			rec.* = temp_rec;
		}
	}

	return hit_anything;
}

hit_object :: (h: *HITTABLE, r: *ray, ray_tmin: float, ray_tmax: float, rec: *HIT_RECORD) -> bool {
	if h.kind == {
		case .SPHERE;
			return hit(*h.sphere, r, ray_tmin, ray_tmax, rec);
	}
	return false;
}

hit :: (sphere: *SPHERE, r: *ray, ray_tmin: float, ray_tmax: float, rec: *HIT_RECORD) -> bool {
	oc := sphere.center - r.orig;
	a := length_squared(r.dir);
	h := dot(r.dir, oc);
	c := length_squared(oc) - sphere.radius * sphere.radius;

	discriminant := h * h - a * c;
	if discriminant < 0 return false;

	sqrtd := sqrt(discriminant);

	root := (h - sqrtd) / a;
	if root <= ray_tmin || ray_tmax <= root {
		root = (h + sqrtd) / a;
		if root <= ray_tmin || ray_tmax <= root return false;
	}

	rec.t = root;
	rec.p = at(r, rec.t);
	outward_normal := (rec.p - sphere.center) / sphere.radius;
	set_face_normal(rec, r, outward_normal);

	return true;
}

set_face_normal :: (rec: *HIT_RECORD, r: *ray, outward_normal: Vector3) {
	rec.front_face = dot(r.dir, outward_normal) < 0;
	rec.normal = ifx rec.front_face then outward_normal else -outward_normal;
}
