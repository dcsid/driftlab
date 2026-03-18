import Link from "next/link";

import { AppShell } from "@/components/app-shell";
import { StatusPill } from "@/components/status-pill";
import { getExperiments } from "@/lib/api";

export default async function ExperimentsPage() {
  const experiments = await getExperiments();

  return (
    <AppShell
      eyebrow="Experiments"
      title="Remote rollout catalog"
      description="Manage active tests, compare their weights, and drill into primary metric performance per variant."
    >
      <div className="rounded-[28px] border border-white/10 bg-panel/80 p-6 shadow-panel">
        <div className="overflow-x-auto">
          <table className="min-w-full text-left text-sm text-fog">
            <thead className="text-xs uppercase tracking-[0.22em] text-mint">
              <tr>
                <th className="pb-4 pr-4">Experiment</th>
                <th className="pb-4 pr-4">Status</th>
                <th className="pb-4 pr-4">Rollout</th>
                <th className="pb-4 pr-4">Primary metric</th>
                <th className="pb-4 pr-4">Variants</th>
              </tr>
            </thead>
            <tbody>
              {experiments.map((experiment) => (
                <tr key={experiment.id} className="border-t border-white/10 align-top">
                  <td className="py-4 pr-4">
                    <Link
                      href={`/experiments/${experiment.id}`}
                      className="font-semibold text-white transition hover:text-ember"
                    >
                      {experiment.name}
                    </Link>
                    <div className="mt-1 text-xs uppercase tracking-[0.16em] text-fog">
                      {experiment.key}
                    </div>
                  </td>
                  <td className="py-4 pr-4">
                    <StatusPill value={experiment.status} />
                  </td>
                  <td className="py-4 pr-4 text-white">
                    {experiment.rollout_percentage}%
                  </td>
                  <td className="py-4 pr-4">{experiment.primary_metric}</td>
                  <td className="py-4 pr-4">
                    <div className="flex flex-wrap gap-2">
                      {experiment.variants.map((variant) => (
                        <span
                          key={variant.id}
                          className="rounded-full border border-white/10 px-3 py-1 text-xs text-fog"
                        >
                          {variant.key} • {variant.weight}
                        </span>
                      ))}
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </AppShell>
  );
}
