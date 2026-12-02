const PLACEHOLDER = "images/placeholder.svg";

export function installImageFallback(root = document) {
  root.addEventListener(
    "error",
    (event) => {
      const target = event.target;
      if (!(target instanceof HTMLImageElement) || target.dataset.fallback) return;
      target.dataset.fallback = "true";
      target.src = PLACEHOLDER;
    },
    true,
  );
}
