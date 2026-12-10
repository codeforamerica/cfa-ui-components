// iOS Safari skips :active on a quick tap unless the page listens for touchstart.
export default function installTouchActiveState(): void {
  document.addEventListener("touchstart", () => {}, { passive: true });
}
