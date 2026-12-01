import js from "@eslint/js";
import globals from "globals";

export default [
  { ignores: ["dist", "elm-stuff", "review", "node_modules"] },
  js.configs.recommended,
  {
    files: ["src/**/*.js"],
    languageOptions: { sourceType: "module", globals: globals.browser },
  },
  {
    files: ["*.js"],
    languageOptions: { sourceType: "module", globals: globals.node },
  },
];
