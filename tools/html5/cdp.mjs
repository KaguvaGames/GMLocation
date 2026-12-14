// Headless Edge driver for HTML5 exports (copied from GameNetworkingSockets/tools/html5_check; GEO=lat,lon,acc added):
//   node tools/html5_check/cdp.mjs <url> <outdir> <steps.json>        (EDGE_LANG=es-MX: the browser's language)
// Writes <outdir>/console.txt (console, exceptions, eval results), the screenshots and the profiles.
// Steps, in order (one key each, or several in one step):
//   {"wait": ms}                   wait
//   {"size": [w, h, dpr]}          viewport and device pixel ratio (dpr 1.5 / 2: high-density screens)
//   {"touch": true}                touch emulation (a phone)
//   {"click": [x, y], "hold": ms}  a mouse click in CSS pixels (hold: how long pressed, default 400: low fps)
//   {"down": [x, y]} / {"up": [x, y]}   press / release (holding fire)
//   {"key": "p"} / {"key": "Enter"}     a key press
//   {"eval": "js expression"}      its value goes to console.txt (GameMaker's functions are globals: random(1)...)
//   {"profile": ms, "name": "n"}   CPU profile: profile_n.txt (self time), incl_n.txt (time per gml_ function)
//   {"shot": "name"}               screenshot (WebGL included) -> name.png
import { spawn } from "node:child_process";
import fs from "node:fs";
import path from "node:path";

const [url, out, stepsFile] = process.argv.slice(2);
const steps = JSON.parse(fs.readFileSync(stepsFile, "utf8"));
fs.mkdirSync(out, { recursive: true });
const port = Number(process.env.CDP_PORT || 9333);
const profile = path.join(out, "profile");
const edge = spawn("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe", [
  "--headless=new", `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, "--no-first-run",
  "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--autoplay-policy=no-user-gesture-required", "--mute-audio",
  "--window-size=1280,720", ...(process.env.EDGE_LANG ? [`--lang=${process.env.EDGE_LANG}`, `--accept-lang=${process.env.EDGE_LANG}`] : []), "about:blank"], { stdio: "ignore" });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let target;
for (let i = 0; i < 50 && !target; i++) {
  await sleep(200);
  try { target = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find((t) => t.type === "page"); } catch {}
}
const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener("open", r));
let id = 0; const pending = new Map(); const logs = [];
ws.addEventListener("message", (m) => {
  const msg = JSON.parse(m.data);
  if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
  if (msg.method === "Runtime.consoleAPICalled")
    logs.push(`[${msg.params.type}] ` + msg.params.args.map((a) => a.value ?? a.description ?? "").join(" "));
  if (msg.method === "Page.javascriptDialogOpening") { // a GML error is an alert(): log it, close it
    logs.push("[dialog] " + msg.params.message);
    ws.send(JSON.stringify({ id: ++id, method: "Page.handleJavaScriptDialog", params: { accept: true } }));
  }
  if (msg.method === "Runtime.exceptionThrown")
    logs.push("[exception] " + (msg.params.exceptionDetails.exception?.description || msg.params.exceptionDetails.text));
});
const send = (method, params = {}) => new Promise((r) => { const i = ++id; pending.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
await send("Runtime.enable"); await send("Page.enable");
await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 720, deviceScaleFactor: 1, mobile: false });
// GMLocation: GEO=lat,lon,accuracy grants the page location access and fakes the position
if (process.env.GEO) {
  const [latitude, longitude, accuracy] = process.env.GEO.split(",").map(Number);
  await send("Browser.grantPermissions", { permissions: ["geolocation"], origin: new URL(url).origin });
  await send("Emulation.setGeolocationOverride", { latitude, longitude, accuracy: accuracy || 10 });
}
await send("Page.navigate", { url });
const mouse = async (type, x, y) => send("Input.dispatchMouseEvent", { type, x, y, button: "left", clickCount: 1 });
for (const s of steps) {
  if (s.wait) await sleep(s.wait);
  if (s.size) await send("Emulation.setDeviceMetricsOverride", { width: s.size[0], height: s.size[1], deviceScaleFactor: s.size[2] || 1, mobile: false });
  if (s.touch) { await send("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 }); await send("Emulation.setEmitTouchEventsForMouse", { enabled: true, configuration: "mobile" }); }
  if (s.click) { await mouse("mouseMoved", ...s.click); await sleep(50); await mouse("mousePressed", ...s.click); await sleep(s.hold || 400); await mouse("mouseReleased", ...s.click); }
  if (s.key) { for (const t of ["keyDown", "keyUp"]) await send("Input.dispatchKeyEvent", { type: t, key: s.key, code: s.key, windowsVirtualKeyCode: s.key === "Enter" ? 13 : s.key === "Escape" ? 27 : (s.key.length === 1 ? s.key.toUpperCase().charCodeAt(0) : 0), text: s.key.length === 1 ? s.key : undefined, code: s.key.length === 1 ? "Key" + s.key.toUpperCase() : s.key }); }
  if (s.eval) { const r = await send("Runtime.evaluate", { expression: s.eval, awaitPromise: true, returnByValue: true }); logs.push("[eval] " + JSON.stringify(r.result?.result?.value)); }
  if (s.profile) {
    await send("Profiler.enable"); await send("Profiler.setSamplingInterval", { interval: 200 }); await send("Profiler.start");
    await sleep(s.profile);
    const r = await send("Profiler.stop"); const prof = r.result.profile;
    const self = new Map(); const total = prof.samples.length; const counts = new Map();
    for (const sid of prof.samples) counts.set(sid, (counts.get(sid) || 0) + 1);
    for (const n of prof.nodes) { const c = counts.get(n.id) || 0; if (!c) continue; const f = n.callFrame;
      const k = `${f.functionName || "(anon)"} @${(f.url || "").split("/").pop()}:${f.lineNumber}:${f.columnNumber}`; self.set(k, (self.get(k) || 0) + c); }
    // inclusive time per GML function. QB = the runner's (obfuscated) vertex buffer constructor in runtime
    // 2024.14.4.268; its callers = who makes new vertex buffers each frame (another runtime: another name)
    const byId = new Map(prof.nodes.map((n) => [n.id, n])); const parent = new Map();
    for (const n of prof.nodes) for (const c of n.children || []) parent.set(c, n.id);
    const incl = new Map(); const qbParents = new Map();
    for (const [sid, c] of counts) {
      const seen = new Set(); let id = sid, chain = [];
      while (id !== undefined) { const n = byId.get(id); const fn = n.callFrame.functionName; chain.push(fn);
        if ((fn.startsWith("gml_") || fn.startsWith("_Draw") ) && !seen.has(fn)) { seen.add(fn); incl.set(fn, (incl.get(fn) || 0) + c); }
        id = parent.get(id); }
      const QB = process.env.QB_NAME || "_qb";
      if (chain[0] === QB) { const g = chain.find((f) => f.startsWith("gml_")) || chain.slice(1, 4).join("<"); qbParents.set(g, (qbParents.get(g) || 0) + c); }
    }
    const inc = [...incl.entries()].sort((a, b) => b[1] - a[1]).slice(0, 40).map(([k, v]) => `${(100 * v / total).toFixed(1)}%  ${k}`);
    const qbp = [...qbParents.entries()].sort((a, b) => b[1] - a[1]).slice(0, 15).map(([k, v]) => `${(100 * v / total).toFixed(1)}%  ${k}`);
    fs.writeFileSync(path.join(out, "incl_" + (s.name || "p") + ".txt"), inc.join(String.fromCharCode(10)) + String.fromCharCode(10) + "--- " + (process.env.QB_NAME || "_qb") + " (new vertex buffers) from:" + String.fromCharCode(10) + qbp.join(String.fromCharCode(10)));
    const top = [...self.entries()].sort((a, b) => b[1] - a[1]).slice(0, 40).map(([k, v]) => `${(100 * v / total).toFixed(1)}%  ${k}`);
    fs.writeFileSync(path.join(out, "profile_" + (s.name || "p") + ".txt"), top.join(String.fromCharCode(10))); logs.push("[profile] " + s.name);
  }
  if (s.down) { await mouse("mouseMoved", ...s.down); await mouse("mousePressed", ...s.down); }
  if (s.up) { await mouse("mouseReleased", ...s.up); }
  if (s.shot) { const r = await send("Page.captureScreenshot", { format: "png" }); fs.writeFileSync(path.join(out, s.shot + ".png"), Buffer.from(r.result.data, "base64")); logs.push("[shot] " + s.shot); }
}
fs.writeFileSync(path.join(out, "console.txt"), logs.join("\n"));
ws.close(); edge.kill();
process.exit(0);
