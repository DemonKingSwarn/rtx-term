
MATERIAL_KIND :: enum {
    LAMBERTIAN;
    METAL;
	DIELECTRIC;
}

MATERIAL :: struct {
    kind: MATERIAL_KIND = .LAMBERTIAN;
    albedo: Vector3;
	fuzz: float;
	refraction_index: float;
}

metal_make :: (albedo: Vector3, fuzz: float) -> MATERIAL {
    return MATERIAL.{
        kind = .METAL,
        albedo = albedo,
        fuzz = ifx fuzz < 1.0 then fuzz else 1.0
    };
}

dielectric_make :: (refraction_index: float) -> MATERIAL {
    return MATERIAL.{
        kind = .DIELECTRIC,
        refraction_index = refraction_index
    };
}

scatter :: (
    material: *MATERIAL,
    r_in: *ray,
    rec: *HIT_RECORD,
    attenuation: *Vector3,
    scattered: *ray
) -> bool {
    scatter_direction: Vector3;

    if material.kind == .METAL {
        reflected := reflect(r_in.dir, rec.normal);
		reflected = unit_vector(reflected) + (material.fuzz * random_unit_vector());
		scatter_direction = reflected;
    } else if material.kind == .DIELECTRIC {
		ri := ifx rec.front_face
			then 1.0 / material.refraction_index
			else material.refraction_index;

		unit_direction := unit_vector(r_in.dir);
		cos_theta := min(dot(-unit_direction, rec.normal), 1.0);
		sin_theta := sqrt(1.0 - cos_theta*cos_theta);

		cannot_refract := ri * sin_theta > 1.0;
		direction : Vector3;

		if cannot_refract || reflectance(cos_theta, ri) > random_float() {
			direction = reflect(unit_direction, rec.normal);
		} else {
			direction = refract(unit_direction, rec.normal, ri);
		}

		scattered.* = ray_make(rec.p, direction);
		attenuation.* = Vector3.{1.0, 1.0, 1.0};
		return true;
	} else {
        scatter_direction = rec.normal + random_unit_vector();

        if near_zero(scatter_direction) {
            scatter_direction = rec.normal;
        }
    }

    scattered.* = ray_make(rec.p, scatter_direction);
    attenuation.* = material.albedo;
    return (dot(scattered.dir, rec.normal) > 0);
}

reflectance :: (cosine: float, refraction_index: float) -> float {
	r0 := (1 - refraction_index) / (1 + refraction_index);
	r0 = r0 * r0;
	return r0 + (1 - r0) * pow((1 - cosine), 5);
}
