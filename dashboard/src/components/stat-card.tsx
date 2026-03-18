import { ReactNode } from "react";

export function StatCard({
  label,
  value,
  tone,
  meta
}: {
  label: string;
  value: string;
  tone: "mint" | "ember" | "sand";
  meta: ReactNode;
}) {
  const accents = {
    mint: "text-mint border-mint/20 bg-mint/10",
    ember: "text-ember border-ember/20 bg-ember/10",
    sand: "text-sand border-sand/20 bg-sand/10"
  };

  return (
    <div className="rounded-[28px] border border-white/10 bg-panel/80 p-5 shadow-panel">
      <div
        className={`inline-flex rounded-full border px-3 py-1 text-xs font-bold uppercase tracking-[0.22em] ${accents[tone]}`}
      >
        {label}
      </div>
      <div className="mt-5 text-4xl font-bold tracking-tight text-white">{value}</div>
      <div className="mt-3 text-sm text-fog">{meta}</div>
    </div>
  );
}
