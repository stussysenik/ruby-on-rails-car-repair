import { Controller } from "@hotwired/stimulus";

// Persists the dark/light choice in localStorage and reflects it on <html>.
export default class extends Controller {
  static targets = ["icon"];

  connect() {
    const stored = localStorage.getItem("timeless-theme");
    const theme = stored === "light" || stored === "dark" ? stored : "dark";
    this.apply(theme);
  }

  toggle() {
    const current = document.documentElement.getAttribute("data-theme");
    const next = current === "dark" ? "light" : "dark";
    this.apply(next);
    localStorage.setItem("timeless-theme", next);
  }

  apply(theme) {
    document.documentElement.setAttribute("data-theme", theme);
    if (this.hasIconTarget) {
      this.iconTarget.textContent = theme === "dark" ? "☀" : "☾";
    }
  }
}
