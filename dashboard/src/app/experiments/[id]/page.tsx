import { notFound } from "next/navigation";

import { AppShell } from "@/components/app-shell";
import { MetricsChart } from "@/components/metrics-chart";
import { StatusPill } from "@/components/status-pill";
import { getExperiment, getExperimentMetrics } from "@/lib/api";

export default async function ExperimentDetailPage({
  params
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;

  try {
    const [experiment, metrics] = await Promise.all([
      getExperiment(id),
      getExperimentMetrics(id)
    ]);

    return (
      <AppShell
        eyebrow="Experiment detail"
        title={experiment.name}
        description={experiment.description || "Remote experiment definition and live metrics."}
      >
        <section className="grid gap-6 xl:grid-cols-[1.1fr_0.95fr]">
          <div className="space-y-6">
            <div className="rounded-[28px] border border-white/10 bg-panel/80 p-6 shadow-panel">
              <div className="flex flex-wrap items-center gap-3">
                <StatusPill value={experiment.status} />
                <div className="rounded-full border border-white/10 px-4 py-2 text-sm text-fog">
                  {experiment.rollout_percentage}% rollout
                </div>
                <div className="rounded-full border border-white/10 px-4 py-2 text-sm text-fog">
                  Primary metric: {experiment.primary_metric}
                </div>
              </div>
              <div className="mt-6 grid gap-4 md:grid-cols-2">
                {experiment.variants.map((variant) => (
                  <div
                    key={variant.id}
                    className="rounded-2xl border border-white/10 bg-black/10 p-4"
                  >
                    <div className="text-sm font-bold uppercase tracking-[0.2em] text-mint">
                      Variant {variant.key}
                    </div>
                    <div className="mt-2 text-lg font-bold text-white">{variant.name}</div>
                    <div className="mt-2 text-sm text-fog">Weight: {variant.weight}</div>
                    {variant.config_payload_json ? (
                      <pre className="mt-4 overflow-x-auto text-xs text-fog">
                        {JSON.stringify(variant.config_payload_json, null, 2)}
                      </pre>
                    ) : null}
                  </div>
                ))}
              </div>
            </div>
            <MetricsChart metrics={metrics} />
          </div>
          <div className="rounded-[28px] border border-white/10 bg-panel/80 p-6 shadow-panel">
            <p className="text-xs font-bold uppercase tracking-[0.24em] text-mint">
              Metrics breakdown
            </p>
            <div className="mt-5 space-y-4">
              {metrics.variants.map((variant) => (
                <div
                  key={variant.variant_key}
                  className="rounded-2xl border border-white/10 bg-black/10 p-4"
                >
                  <div className="flex items-center justify-between gap-3">
                    <div className="text-lg font-bold text-white">
                      Variant {variant.variant_key}
                    </div>
                    <div className="text-sm text-fog">
                      {Math.round(variant.conversion_rate * 10000) / 100}%
                    </div>
                  </div>
                  <div className="mt-3 grid gap-3 sm:grid-cols-2">
                    <div className="rounded-2xl border border-white/10 px-4 py-3">
                      <div className="text-xs uppercase tracking-[0.18em] text-fog">Users</div>
                      <div className="mt-2 text-2xl font-bold text-white">{variant.users}</div>
                    </div>
                    <div className="rounded-2xl border border-white/10 px-4 py-3">
                      <div className="text-xs uppercase tracking-[0.18em] text-fog">
                        Conversions
                      </div>
                      <div className="mt-2 text-2xl font-bold text-white">
                        {variant.conversions}
                      </div>
                    </div>
                  </div>
                  <div className="mt-4 text-sm text-fog">
                    Lift vs control:{" "}
                    {variant.lift_vs_control_percent === null
                      ? "n/a"
                      : `${variant.lift_vs_control_percent.toFixed(2)}%`}
                  </div>
                  <div className="mt-1 text-sm text-fog">
                    P-value vs control:{" "}
                    {variant.p_value_vs_control === null
                      ? "n/a"
                      : variant.p_value_vs_control.toFixed(4)}
                  </div>
                </div>
              ))}
            </div>
          </div>
        </section>
      </AppShell>
    );
  } catch {
    notFound();
  }
}
