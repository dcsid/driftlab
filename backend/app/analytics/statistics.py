from __future__ import annotations

import math


def conversion_rate(conversions: int, users: int) -> float:
    if users <= 0:
        return 0.0
    return conversions / users


def lift(variant_rate: float, control_rate: float) -> float | None:
    if control_rate <= 0:
        return None
    return ((variant_rate - control_rate) / control_rate) * 100.0


def wilson_interval(successes: int, trials: int, z: float = 1.96) -> tuple[float, float]:
    if trials <= 0:
        return (0.0, 0.0)

    p = successes / trials
    denominator = 1 + (z**2 / trials)
    center = p + z**2 / (2 * trials)
    margin = z * math.sqrt((p * (1 - p) / trials) + (z**2 / (4 * trials**2)))

    low = max(0.0, (center - margin) / denominator)
    high = min(1.0, (center + margin) / denominator)
    return (low, high)


def two_proportion_p_value(conv_a: int, users_a: int, conv_b: int, users_b: int) -> float | None:
    if users_a <= 0 or users_b <= 0:
        return None

    p_a = conv_a / users_a
    p_b = conv_b / users_b
    pooled = (conv_a + conv_b) / (users_a + users_b)
    denominator = math.sqrt(pooled * (1 - pooled) * ((1 / users_a) + (1 / users_b)))
    if denominator == 0:
        return None

    z = (p_b - p_a) / denominator
    p_value = math.erfc(abs(z) / math.sqrt(2))
    return p_value
