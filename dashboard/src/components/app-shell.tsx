import Link from "next/link";
import { ReactNode } from "react";

const navigation = [
  { href: "/", label: "Overview" },
  { href: "/experiments", label: "Experiments" },
  { href: "/flags", label: "Feature Flags" },
  { href: "/simulations", label: "Simulations" }
];

export function AppShell({
  children,
  title,
  eyebrow,
  description
}: {
  children: ReactNode;
  title: string;
  eyebrow: string;
  description: string;
}) {
  return (
    <div className="relative min-h-screen overflow-hidden bg-canvas text-white">
      <div className="absolute inset-0 bg-[radial-gradient(circle_at_top_left,_rgba(77,215,193,0.16),_transparent_32%),radial-gradient(circle_at_80%_20%,_rgba(255,122,69,0.18),_transparent_30%)]" />
      <div className="absolute inset-0 bg-grid bg-[size:36px_36px] opacity-60" />
      <div className="relative mx-auto flex min-h-screen max-w-7xl gap-6 px-4 py-6 sm:px-6 lg:px-8">
        <aside className="hidden w-72 shrink-0 flex-col rounded-[32px] border border-white/10 bg-panel/85 p-6 shadow-panel backdrop-blur lg:flex">
          <div>
            <p className="text-xs font-bold uppercase tracking-[0.3em] text-mint">
              DriftLab
            </p>
            <h1 className="mt-3 font-sans text-3xl font-bold leading-none text-sand">
              Mobile experimentation control plane
            </h1>
          </div>
          <nav className="mt-10 space-y-2">
            {navigation.map((item) => (
              <Link
                key={item.href}
                href={item.href}
                className="block rounded-2xl border border-transparent px-4 py-3 text-sm font-semibold text-fog transition hover:border-white/10 hover:bg-white/5 hover:text-white"
              >
                {item.label}
              </Link>
            ))}
          </nav>
          <div className="mt-auto rounded-[28px] border border-ember/20 bg-ember/10 p-4">
            <p className="text-xs uppercase tracking-[0.24em] text-ember">
              Recruiter Flow
            </p>
            <p className="mt-3 text-sm text-fog">
              Change a rollout here, open the Flutter app, force a variant, then watch
              analytics land back in the dashboard.
            </p>
          </div>
        </aside>
        <main className="flex-1">
          <header className="rounded-[32px] border border-white/10 bg-panel/75 p-6 shadow-panel backdrop-blur">
            <p className="text-xs font-bold uppercase tracking-[0.28em] text-mint">
              {eyebrow}
            </p>
            <div className="mt-4 flex flex-col gap-4 lg:flex-row lg:items-end lg:justify-between">
              <div>
                <h2 className="font-sans text-4xl font-bold tracking-tight text-sand">
                  {title}
                </h2>
                <p className="mt-3 max-w-3xl text-sm leading-6 text-fog">
                  {description}
                </p>
              </div>
              <div className="flex flex-wrap gap-2 lg:hidden">
                {navigation.map((item) => (
                  <Link
                    key={item.href}
                    href={item.href}
                    className="rounded-full border border-white/10 px-4 py-2 text-sm text-fog"
                  >
                    {item.label}
                  </Link>
                ))}
              </div>
            </div>
          </header>
          <div className="mt-6">{children}</div>
        </main>
      </div>
    </div>
  );
}
