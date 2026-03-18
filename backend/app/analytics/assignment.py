from __future__ import annotations

import hashlib
from typing import Iterable


BUCKET_SIZE = 10_000


def _bucket_for(seed: str) -> int:
    digest = hashlib.sha256(seed.encode("utf-8")).hexdigest()
    return int(digest[:12], 16) % BUCKET_SIZE


def in_rollout(user_id: str, experiment_key: str, rollout_percentage: float) -> bool:
    bucket = _bucket_for(f"{user_id}:{experiment_key}:rollout")
    return bucket < int(max(0.0, min(100.0, rollout_percentage)) * 100)


def choose_weighted_variant(
    user_id: str,
    experiment_key: str,
    variants: Iterable[tuple[str, float]],
) -> str | None:
    variant_list = [(key, max(weight, 0.0)) for key, weight in variants]
    if not variant_list:
        return None

    total_weight = sum(weight for _, weight in variant_list)
    if total_weight <= 0:
        return variant_list[0][0]

    bucket = _bucket_for(f"{user_id}:{experiment_key}:variant") / BUCKET_SIZE
    threshold = bucket * total_weight

    cumulative = 0.0
    for key, weight in variant_list:
        cumulative += weight
        if threshold <= cumulative:
            return key

    return variant_list[-1][0]


def deterministic_assignment(
    user_id: str,
    experiment_key: str,
    rollout_percentage: float,
    variants: Iterable[tuple[str, float]],
) -> str | None:
    if not in_rollout(user_id, experiment_key, rollout_percentage):
        return None
    return choose_weighted_variant(user_id, experiment_key, variants)
