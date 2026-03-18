import {
  Experiment,
  ExperimentMetrics,
  FeatureFlag,
  OverviewData,
  SimulationRun
} from "@/types/api";

const apiBaseUrl =
  process.env.NEXT_PUBLIC_API_BASE_URL ?? "http://localhost:8000/api/v1";

async function apiFetch<T>(path: string, init?: RequestInit): Promise<T> {
  const response = await fetch(`${apiBaseUrl}${path}`, {
    ...init,
    cache: "no-store",
    headers: {
      "Content-Type": "application/json",
      ...(init?.headers ?? {})
    }
  });

  if (!response.ok) {
    const message = await response.text();
    throw new Error(message || `API request failed for ${path}`);
  }

  return (await response.json()) as T;
}

export async function getOverview(): Promise<OverviewData> {
  return apiFetch<OverviewData>("/overview");
}

export async function getExperiments(): Promise<Experiment[]> {
  return apiFetch<Experiment[]>("/experiments");
}

export async function getExperiment(id: string): Promise<Experiment> {
  return apiFetch<Experiment>(`/experiments/${id}`);
}

export async function getExperimentMetrics(id: string): Promise<ExperimentMetrics> {
  return apiFetch<ExperimentMetrics>(`/experiments/${id}/metrics`);
}

export async function getFlags(): Promise<FeatureFlag[]> {
  return apiFetch<FeatureFlag[]>("/flags");
}

export async function updateFlag(id: number, payload: Partial<FeatureFlag>): Promise<FeatureFlag> {
  return apiFetch<FeatureFlag>(`/flags/${id}`, {
    method: "PUT",
    body: JSON.stringify(payload)
  });
}

export async function getSimulations(): Promise<SimulationRun[]> {
  return apiFetch<SimulationRun[]>("/simulations");
}

export async function runSimulation(payload: Record<string, unknown>): Promise<SimulationRun> {
  return apiFetch<SimulationRun>("/simulations/run", {
    method: "POST",
    body: JSON.stringify(payload)
  });
}
