import starlight from "@astrojs/starlight";
import { defineConfig } from "astro/config";

export default defineConfig({
  site: "https://siteline.abdullahrather.com",
  trailingSlash: "always",
  integrations: [
    starlight({
      title: "Siteline Docs",
      logo: { src: "../app/assets/icon/siteline.svg" },
      favicon: "/favicon.svg",
      social: [{ icon: "github", label: "GitHub", href: "https://github.com/abdullahrather/siteline" }],
      customCss: ["@fontsource-variable/inter", "./src/styles/theme.css"],
      components: { Hero: "./src/components/Hero.astro" },
      credits: false,
      head: [
        { tag: "meta", attrs: { property: "og:image", content: "https://siteline.abdullahrather.com/preview.png" } },
        { tag: "meta", attrs: { name: "twitter:card", content: "summary_large_image" } },
      ],
      sidebar: [
        { label: "Start", items: ["features", "download", "run-locally"] },
        { label: "Set up", items: ["dictation", "push-notifications", "operations"] },
        { label: "Behind it", items: ["offline", "development"] },
      ],
    }),
  ],
});
