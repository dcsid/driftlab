import type { Metadata } from "next";
import { IBM_Plex_Sans, Space_Grotesk } from "next/font/google";
import { ReactNode } from "react";

import "./globals.css";

const bodyFont = IBM_Plex_Sans({
  subsets: ["latin"],
  variable: "--font-body",
  weight: ["400", "500", "600", "700"]
});

const displayFont = Space_Grotesk({
  subsets: ["latin"],
  variable: "--font-display",
  weight: ["500", "700"]
});

export const metadata: Metadata = {
  title: "DriftLab Dashboard",
  description: "Control plane for Flutter feature flags, experiments, analytics, and simulations."
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body className={`${bodyFont.variable} ${displayFont.variable}`}>
        <style>{`
          .font-sans { font-family: var(--font-display), sans-serif; }
          body { font-family: var(--font-body), sans-serif; }
        `}</style>
        {children}
      </body>
    </html>
  );
}
