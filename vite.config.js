import { defineConfig } from "vite";
import elm from "vite-plugin-elm";

export default defineConfig({
  base: "./",
  plugins: [elm()],
  css: {
    preprocessorOptions: {
      scss: {
        api: "modern-compiler",
        quietDeps: true,
        silenceDeprecations: ["import", "global-builtin", "color-functions"],
      },
    },
  },
});
