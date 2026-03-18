"use client";

import {
  Bar,
  BarChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis
} from "recharts";

import { ExperimentMetrics } from "@/types/api";

export function MetricsChart({ metrics }: { metrics: ExperimentMetrics }) {
  const chartData = metrics.variants.map((variant) => ({
    name: variant.variant_key,
    users: variant.users,
    conversions: variant.conversions,
    rate: Number((variant.conversion_rate * 100).toFixed(2))
  }));

  return (
    <div className="h-80 rounded-[28px] border border-white/10 bg-panel/80 p-4 shadow-panel">
      <div className="mb-4">
        <p className="text-xs font-bold uppercase tracking-[0.24em] text-mint">
          Conversion Snapshot
        </p>
        <h3 className="mt-2 text-xl font-bold text-white">
          Variant performance for {metrics.primary_metric}
        </h3>
      </div>
      <ResponsiveContainer width="100%" height="100%">
        <BarChart data={chartData}>
          <CartesianGrid stroke="rgba(255,255,255,0.08)" vertical={false} />
          <XAxis dataKey="name" stroke="#9bb0c2" />
          <YAxis stroke="#9bb0c2" />
          <Tooltip
            contentStyle={{
              borderRadius: 18,
              border: "1px solid rgba(255,255,255,0.12)",
              background: "#102235"
            }}
          />
          <Bar dataKey="users" fill="#4dd7c1" radius={[10, 10, 0, 0]} />
          <Bar dataKey="rate" fill="#ff7a45" radius={[10, 10, 0, 0]} />
        </BarChart>
      </ResponsiveContainer>
    </div>
  );
}
