"use client";

import { startTransition, useState, useTransition } from "react";

import { updateFlag } from "@/lib/api";
import { FeatureFlag } from "@/types/api";

import { StatusPill } from "./status-pill";

export function FlagManager({ initialFlags }: { initialFlags: FeatureFlag[] }) {
  const [flags, setFlags] = useState(initialFlags);
  const [isPending, startUiTransition] = useTransition();

  return (
    <div className="space-y-4">
      {flags.map((flag) => (
        <div
          key={flag.id}
          className="rounded-[28px] border border-white/10 bg-panel/80 p-5 shadow-panel"
        >
          <div className="flex flex-col gap-4 md:flex-row md:items-start md:justify-between">
            <div>
              <p className="text-xs font-bold uppercase tracking-[0.22em] text-mint">
                {flag.key}
              </p>
              <h3 className="mt-2 text-xl font-bold text-white">{flag.name}</h3>
              <p className="mt-2 max-w-2xl text-sm text-fog">
                {flag.description || "No description provided yet."}
              </p>
            </div>
            <div className="flex items-center gap-3">
              <StatusPill value={flag.enabled ? "active" : "paused"} />
              <button
                type="button"
                disabled={isPending}
                onClick={() => {
                  startUiTransition(async () => {
                    const updated = await updateFlag(flag.id, {
                      name: flag.name,
                      description: flag.description,
                      enabled: !flag.enabled,
                      payload_json: flag.payload_json
                    });
                    startTransition(() => {
                      setFlags((current) =>
                        current.map((item) => (item.id === flag.id ? updated : item))
                      );
                    });
                  });
                }}
                className="rounded-full border border-white/10 bg-white/5 px-4 py-2 text-sm font-semibold text-white transition hover:border-mint/40 hover:bg-mint/10 disabled:opacity-50"
              >
                {flag.enabled ? "Disable" : "Enable"}
              </button>
            </div>
          </div>
          {flag.payload_json ? (
            <pre className="mt-4 overflow-x-auto rounded-2xl border border-white/10 bg-black/10 p-4 text-xs text-fog">
              {JSON.stringify(flag.payload_json, null, 2)}
            </pre>
          ) : null}
        </div>
      ))}
    </div>
  );
}
