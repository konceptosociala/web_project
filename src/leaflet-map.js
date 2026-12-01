import L from "leaflet";
import markerIcon from "leaflet/dist/images/marker-icon.png";
import markerIcon2x from "leaflet/dist/images/marker-icon-2x.png";
import markerShadow from "leaflet/dist/images/marker-shadow.png";

const icon = L.icon({
  iconUrl: markerIcon,
  iconRetinaUrl: markerIcon2x,
  shadowUrl: markerShadow,
  iconSize: [25, 41],
  iconAnchor: [12, 41],
  popupAnchor: [1, -34],
  shadowSize: [41, 41],
});

class LeafletMap extends HTMLElement {
  connectedCallback() {
    const lat = Number(this.getAttribute("lat"));
    const lng = Number(this.getAttribute("lng"));
    const zoom = Number(this.getAttribute("zoom")) || 15;
    const label = this.getAttribute("label") || "";

    try {
      if (Number.isNaN(lat) || Number.isNaN(lng)) {
        throw new Error("Некоректні координати");
      }
      const container = document.createElement("div");
      container.className = "leaflet-map__canvas";
      this.replaceChildren(container);

      this.map = L.map(container).setView([lat, lng], zoom);
      L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
        maxZoom: 19,
        attribution: "&copy; OpenStreetMap contributors",
      }).addTo(this.map);
      L.marker([lat, lng], { icon }).addTo(this.map).bindPopup(label).openPopup();
    } catch (error) {
      console.error(error);
      this.textContent = "Не вдалося завантажити карту.";
      this.classList.add("leaflet-map--failed");
    }
  }

  disconnectedCallback() {
    if (this.map) {
      this.map.remove();
      this.map = null;
    }
  }
}

export function defineLeafletMap() {
  if (!customElements.get("leaflet-map")) {
    customElements.define("leaflet-map", LeafletMap);
  }
}
