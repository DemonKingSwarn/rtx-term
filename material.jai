
MATERIAL_KIND :: enum {
    LAMBERTIAN;
    METAL;
}

MATERIAL :: struct {
    kind: MATERIAL_KIND = .LAMBERTIAN;
    albedo: Vector3;
	fuzz: float;
}

metal_make :: (albedo: Vector3, fuzz: float) -> MATERIAL {
    return MATERIAL.{
        kind = .METAL,
        albedo = albedo,
        fuzz = ifx fuzz < 1.0 then fuzz else 1.0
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
