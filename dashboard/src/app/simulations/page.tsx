import { AppShell } from "@/components/app-shell";
import { SimulationPanel } from "@/components/simulation-panel";
import { getExperiments, getSimulations } from "@/lib/api";

export default async function SimulationsPage() {
  const [experiments, simulations] = await Promise.all([
    getExperiments(),
    getSimulations()
  ]);

  return (
    <AppShell
      eyebrow="Simulations"
      title="Synthetic traffic engine"
      description="Populate metrics without waiting for organic users by generating deterministic assignments and realistic event streams."
    >
      <SimulationPanel experiments={experiments} initialRuns={simulations} />
    </AppShell>
  );
}
