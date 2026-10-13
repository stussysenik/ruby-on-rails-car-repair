import { Controller } from "@hotwired/stimulus";

// Client-side saved-cars garage. Stores ids + timestamps in localStorage and
// syncs them to a cookie so the server can resolve the "saved" preset.
const KEY = "timeless-garage";

function read() {
  try {
    return JSON.parse(localStorage.getItem(KEY) || "[]");
  } catch {
    return [];
  }
}

function write(entries) {
  localStorage.setItem(KEY, JSON.stringify(entries));
  // Sync id list to a cookie (1yr) for server-side saved-preset resolution.
  const ids = entries.map((e) => e.car_id);
  document.cookie = `garage=${encodeURIComponent(JSON.stringify(ids))}; path=/; max-age=${60*60*24*365}`;
}

export default class extends Controller {
  static values = { carId: String, garaged: Boolean };
  static targets = ["icon"];

  connect() {
    this.refresh();
  }

  toggle(event) {
    event.preventDefault();
    const id = this.carIdValue;
    let entries = read();
    const existing = entries.find((e) => e.car_id === id);

    if (existing) {
      entries = entries.filter((e) => e.car_id !== id);
    } else {
      entries.push({ car_id: id, added_at: new Date().toISOString(), status: "wanted" });
    }
    write(entries);
    this.refresh();
    this.dispatch("changed", { detail: { garaged: !existing } });
  }

  has(id) {
    return read().some((e) => e.car_id === id);
  }

  refresh() {
    if (this.hasIconTarget) {
      this.iconTarget.textContent = this.has(this.carIdValue) ? "★" : "☆";
    }
  }

  // Static-ish helper used by the garage page count.
  static count() {
    return read().length;
  }
}
