export type ExperimentStatus = "draft" | "active" | "paused" | "completed";

export type FeatureFlag = {
  id: number;
  key: string;
  name: string;
  description?: string | null;
  enabled: boolean;
  payload_json?: Record<string, unknown> | null;
  created_at: string;
  updated_at: string;
};

export type ExperimentVariant = {
  id: number;
  key: string;
  name: string;
  weight: number;
  config_payload_json?: Record<string, unknown> | null;
  created_at: string;
  updated_at: string;
};

export type Experiment = {
  id: number;
  key: string;
  name: string;
  description?: string | null;
  status: ExperimentStatus;
  rollout_percentage: number;
  primary_metric: string;
  targeting_rules_json?: Record<string, unknown> | null;
  variants: ExperimentVariant[];
  created_at: string;
  updated_at: string;
};

export type OverviewData = {
  active_experiments: number;
  total_events: number;
  total_flags: number;
  total_simulations: number;
  recent_simulations: Array<{
    id: number;
    name: string;
    status: string;
    created_at: string;
  }>;
};

export type VariantMetrics = {
  variant_key: string;
  users: number;
  events: number;
  conversions: number;
  conversion_rate: number;
  lift_vs_control_percent: number | null;
  confidence_interval: {
    lower: number;
    upper: number;
  };
  p_value_vs_control: number | null;
};

export type ExperimentMetrics = {
  experiment_id: number;
  experiment_key: string;
  primary_metric: string;
  generated_at: string;
  total_users: number;
  total_events: number;
  control_variant: string;
  variants: VariantMetrics[];
};

export type SimulationRun = {
  id: number;
  name: string;
  parameters_json?: Record<string, unknown> | null;
  status: "running" | "completed" | "failed";
  summary_json?: Record<string, unknown> | null;
  created_at: string;
  updated_at: string;
};
