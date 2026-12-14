HIT_RECORD :: struct {
	p : Vector3;
	normal : Vector3;
	mat: MATERIAL;
	t : float;
	front_face: bool;
}

SPHERE :: struct {
	center: Vector3;
	radius: float;
	mat: MATERIAL;
}

sphere_make :: (center: Vector3, radius: float, mat: MATERIAL) -> SPHERE {
	return SPHERE.{
		center = center,
		radius = ifx radius > 0.0 then radius else 0.0,
		mat = mat
	};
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

hit_list :: (list: *HITTABLE_LIST, r: *ray, ray_t: Interval, rec: *HIT_RECORD) -> bool {
	temp_rec: HIT_RECORD;
	hit_anything := false;
	closest_so_far := ray_t.max;

	for *list.objects {
		if hit_object(it, r, Interval.{ray_t.min, closest_so_far}, *temp_rec) {
			hit_anything = true;
			closest_so_far = temp_rec.t;
			rec.* = temp_rec;
		}
	}

	return hit_anything;
}

hit_object :: (h: *HITTABLE, r: *ray, ray_t: Interval, rec: *HIT_RECORD) -> bool {
	if h.kind == {
		case .SPHERE;
			return hit(*h.sphere, r, ray_t, rec);
	}
	return false;
}

hit :: (sphere: *SPHERE, r: *ray, ray_t: Interval, rec: *HIT_RECORD) -> bool {
	oc := sphere.center - r.orig;
	a := length_squared(r.dir);
	h := dot(r.dir, oc);
	c := length_squared(oc) - sphere.radius * sphere.radius;

	discriminant := h * h - a * c;
	if discriminant < 0 return false;

	sqrtd := sqrt(discriminant);

	root := (h - sqrtd) / a;
	if !surrounds(ray_t, root) {
		root = (h + sqrtd) / a;
		if !surrounds(ray_t, root) return false;
	}

	rec.t = root;
	rec.p = at(r, rec.t);
	outward_normal := (rec.p - sphere.center) / sphere.radius;
	set_face_normal(rec, r, outward_normal);
	rec.mat = sphere.mat;

	return true;
}

set_face_normal :: (rec: *HIT_RECORD, r: *ray, outward_normal: Vector3) {
	rec.front_face = dot(r.dir, outward_normal) < 0;
	rec.normal = ifx rec.front_face then outward_normal else -outward_normal;
}
