import "leaflet/dist/leaflet.css";
import "./styles/main.scss";
import { Elm } from "./Main.elm";
import { loadSession, saveSession } from "./storage.js";
import { defineLeafletMap } from "./leaflet-map.js";
import { installImageFallback } from "./image-fallback.js";
import { connectAuth } from "./auth.js";

defineLeafletMap();
installImageFallback();

const app = Elm.Main.init({
  node: document.getElementById("app"),
  flags: loadSession(),
});

app.ports.saveSession.subscribe(saveSession);
connectAuth(app.ports);
