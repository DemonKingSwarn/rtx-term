write_color :: (top: Vector3, bottom: Vector3) {
	print("\e[38;2;%;%;%;48;2;%;%;%m▀",
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(top.x))),
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(top.y))),
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(top.z))),
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(bottom.x))),
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(bottom.y))),
		  cast(int)(256 * clamp(Interval.{0.0, 0.999}, linear_to_gamma(bottom.z))));
}

linear_to_gamma :: (linear_component: float) -> float {
	if linear_component > 0 {
		return sqrt(linear_component);
	}

	return 0;
}
