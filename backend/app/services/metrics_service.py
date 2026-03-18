from collections import defaultdict
from datetime import datetime, timezone

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.analytics.statistics import conversion_rate, lift, two_proportion_p_value, wilson_interval
from app.models.event import Event
from app.models.experiment import Experiment
from app.schemas.metrics import ConfidenceInterval, ExperimentMetricsResponse, VariantMetrics


class MetricsService:
    def __init__(self, db: Session):
        self.db = db

    def compute_for_experiment(self, experiment: Experiment) -> ExperimentMetricsResponse:
        variants = [variant.key for variant in experiment.variants]
        control_variant = variants[0] if variants else "control"

        user_sets: dict[str, set[str]] = defaultdict(set)
        conversion_sets: dict[str, set[str]] = defaultdict(set)
        event_counts: dict[str, int] = defaultdict(int)

        all_events = list(self.db.scalars(select(Event)).all())
        total_events = 0

        for event in all_events:
            context = event.experiment_context_json or {}
            assignments = context.get("assignments", {}) if isinstance(context, dict) else {}
            variant_key = assignments.get(experiment.key)

            if not variant_key:
                continue

            total_events += 1
            event_counts[variant_key] += 1
            user_sets[variant_key].add(event.user_id)

            if event.event_name == experiment.primary_metric:
                conversion_sets[variant_key].add(event.user_id)

        control_users = len(user_sets[control_variant])
        control_conversions = len(conversion_sets[control_variant])
        control_rate = conversion_rate(control_conversions, control_users)

        variant_metrics: list[VariantMetrics] = []
        for variant_key in variants:
            users = len(user_sets[variant_key])
            conversions = len(conversion_sets[variant_key])
            rate = conversion_rate(conversions, users)
            low, high = wilson_interval(conversions, users)

            p_value = None
            if variant_key != control_variant:
                p_value = two_proportion_p_value(
                    control_conversions,
                    control_users,
                    conversions,
                    users,
                )

            variant_metrics.append(
                VariantMetrics(
                    variant_key=variant_key,
                    users=users,
                    events=event_counts[variant_key],
                    conversions=conversions,
                    conversion_rate=rate,
                    lift_vs_control_percent=lift(rate, control_rate)
                    if variant_key != control_variant
                    else 0.0,
                    confidence_interval=ConfidenceInterval(lower=low, upper=high),
                    p_value_vs_control=p_value,
                )
            )

        total_users = len({user_id for users in user_sets.values() for user_id in users})

        return ExperimentMetricsResponse(
            experiment_id=experiment.id,
            experiment_key=experiment.key,
            primary_metric=experiment.primary_metric,
            generated_at=datetime.now(timezone.utc),
            total_users=total_users,
            total_events=total_events,
            control_variant=control_variant,
            variants=variant_metrics,
        )
