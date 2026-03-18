"use client";

import { startTransition, useState, useTransition } from "react";

import { runSimulation } from "@/lib/api";
import { Experiment, SimulationRun } from "@/types/api";

import { StatusPill } from "./status-pill";

export function SimulationPanel({
  experiments,
  initialRuns
}: {
  experiments: Experiment[];
  initialRuns: SimulationRun[];
}) {
  const [runs, setRuns] = useState(initialRuns);
  const [selectedExperimentId, setSelectedExperimentId] = useState(
    experiments[0]?.id.toString() ?? ""
  );
  const [isPending, startUiTransition] = useTransition();

  return (
    <div className="grid gap-6 lg:grid-cols-[1.05fr_1.2fr]">
      <section className="rounded-[28px] border border-white/10 bg-panel/80 p-6 shadow-panel">
        <p className="text-xs font-bold uppercase tracking-[0.24em] text-mint">
          Run synthetic traffic
        </p>
        <h3 className="mt-3 text-2xl font-bold text-white">Simulation control</h3>
        <p className="mt-2 text-sm text-fog">
          Generate synthetic users and conversion events so the dashboard feels alive
          even before real app traffic arrives.
        </p>
        <div className="mt-6 space-y-4">
          <label className="block">
            <span className="mb-2 block text-sm font-semibold text-white">
              Experiment
            </span>
            <select
              value={selectedExperimentId}
              onChange={(event) => setSelectedExperimentId(event.target.value)}
              className="w-full rounded-2xl border border-white/10 bg-black/10 px-4 py-3 text-white outline-none"
            >
              {experiments.map((experiment) => (
                <option key={experiment.id} value={experiment.id}>
                  {experiment.name}
                </option>
              ))}
            </select>
          </label>
          <button
            type="button"
            disabled={isPending || !selectedExperimentId}
            onClick={() => {
              startUiTransition(async () => {
                const simulation = await runSimulation({
                  name: `dashboard-sim-${Date.now()}`,
                  experiment_id: Number(selectedExperimentId),
                  number_of_users: 400,
                  sessions_per_user: 2,
                  variant_conversion_probabilities: { A: 0.28, B: 0.42 },
                  event_probabilities: {
                    button_clicked: 0.4,
                    session_started: 0.62
                  },
                  seed: 42
                });

                startTransition(() => {
                  setRuns((current) => [simulation, ...current]);
                });
              });
            }}
            className="rounded-full bg-ember px-5 py-3 text-sm font-bold text-canvas transition hover:opacity-90 disabled:opacity-50"
          >
            {isPending ? "Running..." : "Run simulation"}
          </button>
        </div>
      </section>
      <section className="rounded-[28px] border border-white/10 bg-panel/80 p-6 shadow-panel">
        <p className="text-xs font-bold uppercase tracking-[0.24em] text-mint">
          Previous runs
        </p>
        <div className="mt-5 space-y-4">
          {runs.map((run) => (
            <div
              key={run.id}
              className="rounded-2xl border border-white/10 bg-black/10 p-4"
            >
              <div className="flex items-center justify-between gap-4">
                <div>
                  <div className="text-sm font-bold text-white">{run.name}</div>
                  <div className="mt-1 text-xs text-fog">
                    {new Date(run.created_at).toLocaleString()}
                  </div>
                </div>
                <StatusPill value={run.status} />
              </div>
              {run.summary_json ? (
                <pre className="mt-4 overflow-x-auto text-xs text-fog">
                  {JSON.stringify(run.summary_json, null, 2)}
                </pre>
              ) : null}
            </div>
          ))}
        </div>
      </section>
    </div>
  );
}
