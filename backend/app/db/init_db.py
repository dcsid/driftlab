from sqlalchemy.orm import Session

from app.models.experiment import Experiment, ExperimentStatus
from app.models.feature_flag import FeatureFlag
from app.models.variant import ExperimentVariant


def seed_baseline_data(db: Session) -> None:
    if db.query(FeatureFlag).count() == 0:
        db.add_all(
            [
                FeatureFlag(
                    key="premium_paywall_enabled",
                    name="Premium Paywall",
                    description="Kill switch for premium paywall rendering",
                    enabled=True,
                ),
                FeatureFlag(
                    key="new_timer_enabled",
                    name="New Timer UI",
                    description="Enable redesigned focus timer module",
                    enabled=False,
                ),
            ]
        )

    if db.query(Experiment).count() == 0:
        onboarding = Experiment(
            key="onboarding_flow",
            name="Onboarding Flow Experiment",
            description="Short vs guided onboarding",
            status=ExperimentStatus.ACTIVE,
            rollout_percentage=100,
            primary_metric="onboarding_completed",
        )
        onboarding.variants = [
            ExperimentVariant(
                key="A",
                name="Short 2-step",
                weight=1,
                config_payload_json={"steps": 2, "style": "minimal"},
            ),
            ExperimentVariant(
                key="B",
                name="Guided multi-step",
                weight=1,
                config_payload_json={"steps": 5, "style": "guided"},
            ),
        ]

        home_cta = Experiment(
            key="home_cta_copy",
            name="Home CTA Copy",
            description="Start Today vs Build My Plan",
            status=ExperimentStatus.ACTIVE,
            rollout_percentage=100,
            primary_metric="task_created",
        )
        home_cta.variants = [
            ExperimentVariant(key="A", name="Start Today", weight=1, config_payload_json={"cta": "Start Today"}),
            ExperimentVariant(key="B", name="Build My Plan", weight=1, config_payload_json={"cta": "Build My Plan"}),
        ]

        premium_prompt = Experiment(
            key="premium_prompt_visibility",
            name="Premium Prompt Visibility",
            description="Hide prompt vs show soft upsell card",
            status=ExperimentStatus.ACTIVE,
            rollout_percentage=100,
            primary_metric="premium_prompt_clicked",
        )
        premium_prompt.variants = [
            ExperimentVariant(key="A", name="Hidden", weight=1, config_payload_json={"show_upsell": False}),
            ExperimentVariant(key="B", name="Visible", weight=1, config_payload_json={"show_upsell": True}),
        ]

        db.add_all([onboarding, home_cta, premium_prompt])

    db.commit()
