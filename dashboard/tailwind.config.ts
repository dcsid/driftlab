import type { Config } from "tailwindcss";

const config: Config = {
  content: ["./src/**/*.{js,ts,jsx,tsx,mdx}"],
  theme: {
    extend: {
      colors: {
        canvas: "#07131f",
        panel: "#102235",
        line: "#20364d",
        fog: "#9bb0c2",
        ember: "#ff7a45",
        mint: "#4dd7c1",
        sand: "#f6dcc2"
      },
      boxShadow: {
        panel: "0 20px 80px rgba(0, 0, 0, 0.28)"
      },
      backgroundImage: {
        grid:
          "linear-gradient(rgba(255,255,255,0.04) 1px, transparent 1px), linear-gradient(90deg, rgba(255,255,255,0.04) 1px, transparent 1px)"
      }
    }
  },
  plugins: []
};

export default config;
