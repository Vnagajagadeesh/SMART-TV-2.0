function escapeHtml(val) {
  return String(val ?? "Unknown")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

async function loadJson(path) {
  try {
    const res = await fetch(path, { cache: "no-store" });
    if (!res.ok) return null;
    return await res.json();
  } catch {
    return null;
  }
}

function renderKV(el, pairs) {
  if (!el) return;
  el.innerHTML = pairs
    .map(([k, v]) => `<dt>${escapeHtml(k)}</dt><dd>${escapeHtml(v ?? "Unknown")}</dd>`)
    .join("");
}

async function init() {
  const [env, tv, net, verifiedProfile, templateProfile] = await Promise.all([
    loadJson("../reports/environment-check.json"),
    loadJson("../reports/device-diagnostics.json"),
    loadJson("../reports/network-benchmark.json"),
    loadJson("../cloud/profiles/realme-ai-pont-tv11.verified.json"),
    loadJson("../cloud/profiles/realme-ai-pont-tv11.template.json")
  ]);
  const profile = verifiedProfile || templateProfile;

  const pill = document.getElementById("connection-pill");
  if (tv) {
    pill.textContent = `TV Connected: ${tv.device?.model || "AI-PONT"}`;
    pill.classList.add("ok");
  } else if (env && env.adb_found) {
    pill.textContent = "ADB Ready · Awaiting TV Connection";
  } else {
    pill.textContent = "Read-Only Local Mode · Run Diagnostics to Populate";
  }

  if (env) {
    renderKV(document.getElementById("env-details"), [
      ["Host OS", env.os],
      ["ADB Found", env.adb_found ? `Yes (${env.adb_path})` : "No (Install required)"],
      ["Active IPv4", env.active_ipv4?.map(a => `${a.IPAddress}/${a.PrefixLength}`).join(", ")],
      ["Checked At", env.timestamp]
    ]);
  } else {
    renderKV(document.getElementById("env-details"), [
      ["Status", "Run diagnostics/device-detection/check-environment.ps1 to populate"]
    ]);
  }

  if (tv) {
    renderKV(document.getElementById("tv-details"), [
      ["Manufacturer", tv.device?.manufacturer],
      ["Model / Board", `${tv.device?.model} (${tv.device?.board})`],
      ["Android / SDK", `${tv.device?.android_ver} (SDK ${tv.device?.sdk_ver})`],
      ["CPU ABIs", tv.device?.cpu_abis],
      ["Default Home", tv.default_home],
      ["Packages", `${tv.package_counts?.total} total / ${tv.package_counts?.disabled} disabled`]
    ]);
  } else {
    renderKV(document.getElementById("tv-details"), [
      ["Status", "Run diagnostics/device-detection/tv-read-only-diagnostics.ps1 to populate"]
    ]);
  }

  if (profile) {
    renderKV(document.getElementById("launcher-details"), [
      ["Target Launcher", `${profile.launcher.package} v${profile.launcher.version}`],
      ["Stock Launcher", profile.launcher.keep_stock_launcher ? "Preserved (Safe)" : "Modified"],
      ["Home Strategy", profile.launcher.home_strategy],
      ["Animation Scales", `${profile.performance.window_animation_scale}x`]
    ]);

    document.getElementById("policy-summary").innerHTML = `
      <p style="margin-bottom:10px;color:#9aa4b5">
        Profile: <strong>${escapeHtml(profile.profile_id)}</strong> · Debloat Mode: <strong>${escapeHtml(profile.debloat.mode)}</strong> ·
        Protected Packages: <strong>${escapeHtml(profile.debloat.never_touch.length)}</strong>
      </p>`;
  }

  if (net) {
    const dnsRows = (net.dns_tests || []).map(d =>
      `<tr><td>${escapeHtml(d.resolver)}</td><td>${escapeHtml(d.server)}</td><td>${escapeHtml(d.avg_ms ?? "N/A")} ms</td><td>${escapeHtml(d.failures)}</td></tr>`
    ).join("");
    const pingRows = (net.ping_tests || []).map(p =>
      `<tr><td>${escapeHtml(p.label)}</td><td>${escapeHtml(p.host)}</td><td>${escapeHtml(p.avg_ms ?? "N/A")} ms (min ${escapeHtml(p.min_ms)}/max ${escapeHtml(p.max_ms)})</td><td>${escapeHtml(p.loss_pct)}%</td></tr>`
    ).join("");
    document.getElementById("network-table").innerHTML = `
      <table>
        <thead><tr><th>DNS Resolver</th><th>Server</th><th>Avg Lookup</th><th>Failures</th></tr></thead>
        <tbody>${dnsRows}</tbody>
      </table>
      <table style="margin-top:14px">
        <thead><tr><th>Endpoint</th><th>Host</th><th>Latency</th><th>Loss</th></tr></thead>
        <tbody>${pingRows}</tbody>
      </table>`;
  } else {
    document.getElementById("network-table").innerHTML =
      `<p style="color:#9aa4b5">No benchmark report found yet. Run <code>diagnostics/network/network-benchmark.ps1</code> to populate results.</p>`;
  }
}

init();
