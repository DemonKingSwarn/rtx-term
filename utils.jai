#import "Random";

random_float :: () -> float {
    return cast(float)(random_get() >> 40) * cast(float)(1.0 / 16777216.0);
}

random_float :: (min: float, max: float) -> float {
    return min + (max - min) * random_float();
}

