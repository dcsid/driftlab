import Link from "next/link";

import { AppShell } from "@/components/app-shell";
import { StatCard } from "@/components/stat-card";
import { StatusPill } from "@/components/status-pill";
import { getExperiments, getOverview } from "@/lib/api";

export default async function OverviewPage() {
  const [overview, experiments] = await Promise.all([getOverview(), getExperiments()]);

  return (
    <AppShell
      eyebrow="Overview"
      title="Experimentation at a glance"
      description="DriftLab centralizes remote config, feature flags, experiment controls, analytics ingestion, and traffic simulation for Flutter teams shipping faster."
    >
      <section className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
        <StatCard
          label="Active experiments"
          value={overview.active_experiments.toString()}
          tone="mint"
          meta="Live experiments currently served through the client config endpoint."
        />
        <StatCard
          label="Total events"
          value={overview.total_events.toString()}
          tone="ember"
          meta="Analytics events ingested from the SDK and simulation engine."
        />
        <StatCard
          label="Feature flags"
          value={overview.total_flags.toString()}
          tone="sand"
          meta="Boolean or payload-backed kill switches available to Flutter clients."
        />
        <StatCard
          label="Simulation runs"
          value={overview.total_simulations.toString()}
          tone="mint"
          meta="Synthetic traffic runs available for demoing results without live users."
        />
      </section>

      <section className="mt-6 grid gap-6 xl:grid-cols-[1.2fr_0.95fr]">
        <div className="rounded-[28px] border border-white/10 bg-panel/80 p-6 shadow-panel">
          <div className="flex items-center justify-between gap-4">
            <div>
              <p className="text-xs font-bold uppercase tracking-[0.24em] text-mint">
                Active experiments
              </p>
              <h3 className="mt-2 text-2xl font-bold text-white">Current rollout map</h3>
            </div>
            <Link
              href="/experiments"
              className="rounded-full border border-white/10 px-4 py-2 text-sm text-fog transition hover:border-mint/30 hover:text-white"
            >
              View all
            </Link>
          </div>
          <div className="mt-5 space-y-4">
            {experiments.map((experiment) => (
              <Link
                key={experiment.id}
                href={`/experiments/${experiment.id}`}
                className="block rounded-2xl border border-white/10 bg-black/10 p-4 transition hover:border-ember/25 hover:bg-white/5"
              >
                <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
                  <div>
                    <div className="text-sm font-bold uppercase tracking-[0.2em] text-mint">
                      {experiment.key}
                    </div>
                    <div className="mt-2 text-xl font-bold text-white">{experiment.name}</div>
                    <div className="mt-2 text-sm text-fog">
                      Primary metric: {experiment.primary_metric}
                    </div>
                  </div>
                  <div className="flex items-center gap-3">
                    <StatusPill value={experiment.status} />
                    <div className="rounded-full border border-white/10 px-3 py-1 text-sm text-fog">
                      {experiment.rollout_percentage}% rollout
                    </div>
                  </div>
                </div>
              </Link>
            ))}
          </div>
        </div>

        <div className="rounded-[28px] border border-white/10 bg-panel/80 p-6 shadow-panel">
          <p className="text-xs font-bold uppercase tracking-[0.24em] text-mint">
            Recent simulations
          </p>
          <h3 className="mt-2 text-2xl font-bold text-white">Synthetic activity feed</h3>
          <div className="mt-5 space-y-4">
            {overview.recent_simulations.map((simulation) => (
              <div
                key={simulation.id}
                className="rounded-2xl border border-white/10 bg-black/10 p-4"
              >
                <div className="flex items-center justify-between gap-4">
                  <div>
                    <div className="text-sm font-semibold text-white">
                      {simulation.name}
                    </div>
                    <div className="mt-1 text-xs text-fog">
                      {new Date(simulation.created_at).toLocaleString()}
                    </div>
                  </div>
                  <StatusPill value={simulation.status} />
                </div>
              </div>
            ))}
          </div>
        </div>
      </section>
    </AppShell>
  );
}
