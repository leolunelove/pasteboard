const appearanceKey = "pasteboard-site-appearance";
const systemAppearance = matchMedia("(prefers-color-scheme: dark)");
const settings = document.querySelector("#appearance-settings");
const choices = [...document.querySelectorAll('input[name="appearance"]')];
let appearance = "dark";
try {
  const saved = localStorage.getItem(appearanceKey);
  if (["dark", "light", "system"].includes(saved)) appearance = saved;
} catch {}
function applyAppearance() {
  const dark =
    appearance === "dark" ||
    (appearance === "system" && systemAppearance.matches);
  document.documentElement.dataset.theme = dark ? "dark" : "light";
  document.querySelector('meta[name="theme-color"]').content = dark
    ? "#151820"
    : "#f8f8f6";
  document.querySelector("[data-board-preview]").src =
    `assets/pasteboard-board${dark ? "-dark" : "-light"}.png`;
  document.querySelector("[data-settings-preview]").src =
    `assets/pasteboard-settings-${dark ? "dark" : "light"}.png`;
  choices.forEach((choice) => {
    choice.checked = choice.value === appearance;
  });
}
applyAppearance();
systemAppearance.addEventListener("change", () => {
  if (appearance === "system") applyAppearance();
});
choices.forEach((choice) => {
  choice.addEventListener("change", () => {
    if (!choice.checked) return;
    appearance = choice.value;
    try {
      localStorage.setItem(appearanceKey, appearance);
    } catch {}
    applyAppearance();
  });
});
let appearanceTrigger;
document.querySelectorAll("[data-appearance]").forEach((button) => {
  button.addEventListener("click", () => {
    appearanceTrigger = button;
    if (typeof settings.showModal === "function" && !settings.open) {
      settings.showModal();
      choices.find((choice) => choice.checked)?.focus();
    }
  });
});
settings.addEventListener("close", () => {
  appearanceTrigger?.focus({ preventScroll: true });
});
const notice = document.querySelector("#preview-notice");
const noticeKey = "pasteboard-preview-notice-1";
let returnFocus;
function showNotice(trigger) {
  returnFocus = trigger || document.querySelector(".hero-actions .button");
  if (typeof notice.showModal === "function" && !notice.open)
    notice.showModal();
}
document.querySelectorAll("[data-preview]").forEach((button) => {
  button.addEventListener("click", () => showNotice(button));
});
notice.addEventListener("close", () => {
  try {
    sessionStorage.setItem(noticeKey, "seen");
  } catch {}
  returnFocus?.focus({ preventScroll: true });
});
let seen = false;
try {
  seen = sessionStorage.getItem(noticeKey) === "seen";
} catch {}
if (!seen) showNotice();
fetch("release.json", { cache: "no-store" })
  .then((response) => {
    if (!response.ok) throw new Error("Release details unavailable");
    return response.json();
  })
  .then((release) => {
    document.querySelectorAll("[data-version]").forEach((label) => {
      label.textContent = release.version;
    });
    document.querySelector("[data-download-size]").textContent =
      `${(release.bytes / 1024 / 1024).toFixed(1)} MB download`;
  })
  .catch(() => {});
