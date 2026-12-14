INF ::  0h7F800000;

Interval :: struct {
    min: float = INF;
    max: float = -INF;
}

EMPTY_INTERVAL    :: Interval.{INF, -INF};
UNIVERSE_INTERVAL :: Interval.{-INF, INF};

size :: (i: Interval) -> float {
    return i.max - i.min;
}

contains :: (i: Interval, x: float) -> bool {
    return i.min <= x && x <= i.max;
}

surrounds :: (i: Interval, x: float) -> bool {
    return i.min < x && x < i.max;
}

clamp :: (i: Interval, x: float) -> float {
    if x < i.min return i.min;
    if x > i.max return i.max;
    return x;
}

