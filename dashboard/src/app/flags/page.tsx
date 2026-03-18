import { AppShell } from "@/components/app-shell";
import { FlagManager } from "@/components/flag-manager";
import { getFlags } from "@/lib/api";

export default async function FlagsPage() {
  const flags = await getFlags();

  return (
    <AppShell
      eyebrow="Feature flags"
      title="Instant control switches"
      description="Use feature flags as kill switches, guard new UI, and support typed remote payloads for Flutter clients."
    >
      <FlagManager initialFlags={flags} />
    </AppShell>
  );
}
