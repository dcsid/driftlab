import clsx from "clsx";

export function StatusPill({ value }: { value: string }) {
  return (
    <span
      className={clsx(
        "inline-flex rounded-full border px-3 py-1 text-xs font-semibold uppercase tracking-[0.18em]",
        value === "active" && "border-mint/30 bg-mint/12 text-mint",
        value === "paused" && "border-amber-400/30 bg-amber-400/10 text-amber-300",
        value === "completed" && "border-ember/30 bg-ember/10 text-ember",
        value === "draft" && "border-white/10 bg-white/5 text-fog",
        value === "running" && "border-mint/30 bg-mint/12 text-mint",
        value === "failed" && "border-red-400/30 bg-red-500/10 text-red-300"
      )}
    >
      {value}
    </span>
  );
}
