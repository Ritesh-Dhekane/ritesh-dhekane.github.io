# Laptop Inspector - Windows PowerShell 5.1+, run as current user.
# No installation, no external network calls. Optional elevation improves some readings.
$ErrorActionPreference = 'Stop'
$port = 0
$listener = New-Object System.Net.Sockets.TcpListener ([Net.IPAddress]::Loopback,0)
$listener.Start(); $port = $listener.LocalEndpoint.Port; $listener.Stop()
$token = [guid]::NewGuid().ToString('N')
$prefix = "http://127.0.0.1:$port/"
$http = New-Object System.Net.HttpListener
$http.Prefixes.Add($prefix)
try { $http.Start() } catch { Write-Host "Cannot start local dashboard: $_"; Read-Host 'Press Enter'; exit 1 }
$html = @'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="light dark">
<title>Laptop Inspector</title>
<meta name="description" content="Laptop Inspector: check a used laptop before you buy it. Keyboard, screen, camera, mic and speaker tests, a guided checklist, a price check and a verdict, plus an optional Windows hardware scan.">
<script>var TOKEN='__TOKEN__',LOCAL=TOKEN.length===32;document.documentElement.classList.toggle('is-local',LOCAL);try{var t=localStorage.getItem('theme');if(t==='light'||t==='dark')document.documentElement.dataset.theme=t}catch(e){}</script>
<style>
:root{color-scheme:light dark;--bg:light-dark(#f5f3ef,#111113);--panel:light-dark(#ece8e1,#18181b);--panel-2:light-dark(#e4dfd6,#222226);--text:light-dark(#1b1b1d,#edeae4);--text-2:light-dark(#625e57,#9a958c);--line:light-dark(#d9d4cb,#2a2a2e);--accent:light-dark(#c8692c,#d27a3e);--accent-text:light-dark(#9a4607,#d27a3e);--wash:light-dark(rgba(200,105,44,.1),rgba(210,122,62,.12));--btn-bg:light-dark(#1b1b1d,#edeae4);--btn-text:light-dark(#f5f3ef,#111113);--ok:light-dark(#2f7d4a,#6cc08b);--warn:light-dark(#8a5d00,#e3b34f);--bad:light-dark(#b3261e,#f2a19c);--font:'Geist',ui-sans-serif,system-ui,-apple-system,'Segoe UI',sans-serif;--r:8px;accent-color:var(--accent)}
:root[data-theme=light]{color-scheme:light}:root[data-theme=dark]{color-scheme:dark}
*{box-sizing:border-box;min-width:0}
html{scroll-padding-top:72px;scroll-behavior:smooth}
body{margin:0;background:var(--bg);color:var(--text);font:16px/1.55 var(--font);overflow-x:clip}
a{color:var(--accent-text)}
h1,h2,h3{margin:0;line-height:1.1;font-weight:600;letter-spacing:-.01em}
h1{font-size:clamp(34px,5vw,52px);letter-spacing:-.03em}
h2{font-size:clamp(22px,2.6vw,28px)}
h3{font-size:16px}
p{margin:0 0 12px}
.wrap{max-width:1240px;margin:0 auto;padding-inline:max(16px,4vw)}
.muted,.fine{color:var(--text-2)}.fine{font-size:14px}
:focus-visible{outline:2px solid var(--accent);outline-offset:2px}
.top{padding-block:clamp(28px,5vw,64px) clamp(20px,3vw,40px)}
.hero{display:grid;grid-template-columns:minmax(0,1.3fr) minmax(0,1fr);gap:clamp(20px,4vw,56px);align-items:end}
.back{display:inline-block;margin-bottom:18px;color:var(--text-2);text-decoration:none;font-size:14px}.back:hover{color:var(--text)}
.lede{font-size:clamp(17px,1.6vw,19px);max-width:56ch;margin-top:14px}
.summary{background:var(--panel);border:1px solid var(--line);border-radius:var(--r);padding:20px}
.sum-head{display:flex;justify-content:space-between;align-items:baseline;gap:12px;font-size:14px;color:var(--text-2)}.sum-head b{color:var(--text);font-size:15px}
.meter{height:6px;border-radius:6px;background:var(--panel-2);overflow:hidden;margin:10px 0 14px}.meter i{display:block;height:100%;width:0;background:var(--accent);transition:width .3s}
.sum-list{list-style:none;margin:0 0 14px;padding:0;display:grid;grid-template-columns:1fr 1fr;gap:6px 16px;font-size:14px}
.sum-list li{display:flex;align-items:center;gap:8px}
.sum-verdict{border-top:1px solid var(--line);padding-top:12px;display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap}
.sum-verdict span{font-size:14px;color:var(--text-2)}.sum-verdict b{display:block;color:var(--text);font-size:16px}
.dot{width:10px;height:10px;border-radius:50%;border:1.5px solid var(--text-2);flex:none}
.dot.active{border-color:var(--accent);background:var(--wash)}.dot.done{border-color:var(--accent);background:var(--accent)}.dot.optional{border-style:dashed}
.steps{position:sticky;top:0;z-index:20;background:color-mix(in srgb,var(--bg) 88%,transparent);backdrop-filter:blur(10px);-webkit-backdrop-filter:blur(10px);border-block:1px solid var(--line)}
.scroll{display:flex;gap:4px;overflow-x:auto;scrollbar-width:none;scroll-target-group:auto}
.scroll a{flex:none;display:flex;align-items:center;gap:8px;min-height:48px;padding:0 12px;color:var(--text-2);text-decoration:none;font-size:15px;border-bottom:2px solid transparent}
.scroll a:hover{color:var(--text)}
.scroll a:is(:target-current,.target-current){color:var(--text);border-bottom-color:var(--accent);font-weight:600}
main{padding-block:clamp(20px,3vw,36px) 64px;display:grid;gap:20px}
section{background:var(--panel);border:1px solid var(--line);border-radius:var(--r);padding:clamp(18px,3vw,32px)}
section:focus{outline:none}
.sec-head{display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;margin-bottom:10px}
.chip{font-size:13px;padding:3px 10px;border-radius:20px;border:1px solid var(--line);color:var(--text-2);white-space:nowrap}
.chip.done{border-color:var(--accent);color:var(--accent-text);background:var(--wash)}.chip.active{color:var(--text)}
.intro{max-width:70ch;color:var(--text-2)}
.row{display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin:14px 0}
.btn{font:inherit;font-size:15px;min-height:44px;padding:0 18px;border-radius:var(--r);border:1px solid var(--line);background:var(--bg);color:var(--text);cursor:pointer;display:inline-flex;align-items:center;justify-content:center;gap:8px;text-decoration:none;transition:border-color .15s,background .15s}
.btn:hover{border-color:var(--text-2)}
.btn.primary{background:var(--btn-bg);color:var(--btn-text);border-color:var(--btn-bg)}.btn.primary:hover{opacity:.9}
.btn.ghost{background:transparent}
.btn[aria-pressed=true]{border-color:var(--accent);background:var(--wash);color:var(--accent-text)}
.btn:disabled{opacity:.45;cursor:default}
.btn.small{min-height:36px;padding:0 12px;font-size:14px}
.status{font-size:14px;color:var(--text-2);margin:0}
input,textarea{font:inherit;font-size:16px;color:var(--text);background:var(--bg);border:1px solid var(--line);border-radius:var(--r);padding:10px 12px;width:100%}
input:focus,textarea:focus{border-color:var(--accent)}
label{display:block;font-size:14px;color:var(--text-2)}label>input,label>textarea{margin-top:6px}
.how{margin:16px 0;padding:0;list-style:none;display:grid;gap:14px;counter-reset:s}
.how li{display:grid;grid-template-columns:32px minmax(0,1fr);gap:12px;counter-increment:s}
.how li::before{content:counter(s);width:32px;height:32px;border-radius:50%;display:grid;place-items:center;background:var(--wash);color:var(--accent-text);font-weight:600;font-size:14px}
.how b{display:block;margin-bottom:6px}
.code{display:flex;gap:8px;align-items:center;background:var(--bg);border:1px solid var(--line);border-radius:var(--r);padding:6px 6px 6px 12px}
.code code{font-family:ui-monospace,SFMono-Regular,Consolas,monospace;font-size:14px;flex:1;overflow-wrap:anywhere}
.log{font-size:13px;color:var(--text-2);margin-top:8px}
.flags{display:grid;gap:8px;margin:16px 0}
.flag{padding:10px 14px;border-radius:var(--r);border:1px solid var(--line);background:var(--bg);font-size:15px}
.flag.bad{border-color:var(--bad);color:var(--bad)}.flag.warn{border-color:var(--warn);color:var(--warn)}.flag.ok{color:var(--ok)}
.hw{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,300px),1fr));gap:12px}
.hw-card{background:var(--bg);border:1px solid var(--line);border-radius:var(--r);padding:14px 16px}
.hw-card h3{margin-bottom:8px}
.hw-card dl{margin:0;display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1.3fr);gap:4px 12px;font-size:14px}
.hw-card dt{color:var(--text-2)}.hw-card dd{margin:0;overflow-wrap:anywhere}
.keypad{overflow-x:auto;margin:12px 0;padding-bottom:4px}
.keyboard{min-width:620px;display:grid;gap:5px}
.keyrow{display:flex;gap:5px}
.key{flex:1;height:42px;display:grid;place-items:center;font-size:12px;border-radius:6px;background:var(--bg);border:1px solid var(--line);color:var(--text-2);user-select:none;transition:background .1s}
.key.wide{flex:1.7}.key.space{flex:6}
.key.hit{background:var(--accent);border-color:var(--accent);color:#fff}
.key.repeat{box-shadow:inset 0 0 0 2px var(--warn)}
.key.off{opacity:.2;border-style:dashed}
.marking .key{cursor:pointer}
.swatches{display:grid;grid-template-columns:repeat(auto-fill,minmax(110px,1fr));gap:10px;margin:14px 0}
.swatch{font:inherit;font-size:14px;border:1px solid var(--line);background:var(--bg);color:var(--text);border-radius:var(--r);padding:8px;cursor:pointer;text-align:left;display:grid;gap:8px}
.swatch i{display:block;height:44px;border-radius:5px;background:var(--c);border:1px solid var(--line)}
.swatch.seen span::after{content:' ✓';color:var(--accent-text)}
#pixel{position:fixed;inset:0;z-index:100;cursor:pointer;border:0}
#pixel[hidden]{display:none}
#pixel span{position:absolute;bottom:16px;left:16px;background:rgba(0,0,0,.65);color:#fff;padding:8px 12px;border-radius:6px;font-size:14px}
.tiles{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,260px),1fr));gap:12px;margin-top:14px}
.tile{background:var(--bg);border:1px solid var(--line);border-radius:var(--r);padding:16px;display:flex;flex-direction:column;gap:10px}
.tile.done{border-color:var(--accent)}
.tile p{margin:0;font-size:14px;color:var(--text-2)}
video{width:100%;border-radius:6px;background:#000;aspect-ratio:4/3;object-fit:cover}
audio{width:100%}
.group{border:0;padding:0;margin:0 0 18px}
.group legend{font-weight:600;font-size:15px;padding:0;margin-bottom:6px}
.item{display:grid;grid-template-columns:minmax(0,1fr) auto;gap:8px 16px;align-items:center;padding:10px 0;border-top:1px solid var(--line)}
.item small{display:block;color:var(--text-2);font-size:13px}
.seg{display:flex;border:1px solid var(--line);border-radius:var(--r);overflow:hidden;background:var(--bg)}
.opt{position:relative;color:var(--text)}
.opt input{position:absolute;opacity:0;inset:0;margin:0;width:100%;cursor:pointer}
.opt span{display:grid;place-items:center;min-width:60px;min-height:40px;padding:0 10px;font-size:14px;border-left:1px solid var(--line)}
.opt:first-child span{border-left:0}
.opt input:focus-visible+span{outline:2px solid var(--accent);outline-offset:-2px}
.opt.pass input:checked+span{background:var(--ok);color:var(--bg)}
.opt.warn input:checked+span{background:var(--warn);color:var(--bg)}
.opt.fail input:checked+span{background:var(--bad);color:var(--bg)}
.opt.na input:checked+span{background:var(--panel-2);font-weight:600}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,190px),1fr));gap:12px;margin:14px 0}
.range{position:relative;height:14px;border-radius:8px;background:var(--panel-2);margin:18px 0 8px}
.range .band{position:absolute;top:0;bottom:0;background:var(--wash);border:1px solid var(--accent);border-radius:8px}
.range .ask{position:absolute;top:-6px;width:4px;height:26px;margin-left:-2px;border-radius:2px;background:var(--text)}
.range-labels{display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;font-size:14px}
.val-verdict{font-weight:600;font-size:18px;margin:6px 0 0}.val-verdict.bad{color:var(--bad)}.val-verdict.ok{color:var(--ok)}
.verdict{border-radius:var(--r);padding:clamp(18px,3vw,28px);background:var(--bg);border:1px solid var(--line);border-left:6px solid var(--text-2);margin:14px 0}
.verdict.ok{border-left-color:var(--ok)}.verdict.warn{border-left-color:var(--warn)}.verdict.bad{border-left-color:var(--bad)}
.verdict h3{font-size:clamp(22px,3vw,30px);letter-spacing:-.02em}
.figs{display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:12px;margin:16px 0 0}
.figs div{font-size:14px;color:var(--text-2)}.figs b{display:block;font-size:26px;color:var(--text);font-weight:600;letter-spacing:-.02em}
.report-body h4{margin:18px 0 6px;font-size:15px}
.report-body ul{margin:0;padding-left:20px}
.report-body details{margin-top:12px}.report-body summary{cursor:pointer;color:var(--accent-text)}
.report-body table{width:100%;border-collapse:collapse;font-size:14px}.report-body td{padding:6px 8px;border-bottom:1px solid var(--line);vertical-align:top;overflow-wrap:anywhere}
.tbl{overflow-x:auto}
footer{padding:0 0 48px;font-size:14px;color:var(--text-2)}
.is-local .web,html:not(.is-local) .local{display:none!important}
@media (max-width:820px){.hero{grid-template-columns:minmax(0,1fr)}}
@media (max-width:560px){.item{grid-template-columns:minmax(0,1fr)}.seg{width:100%}.opt{flex:1}.opt span{min-width:0}}
@media (prefers-reduced-motion:reduce){*{transition:none!important;scroll-behavior:auto!important}}
@media print{.steps,.noprint,.btn,.summary,#pixel,.back{display:none!important}body{background:#fff;color:#000}section{border-color:#bbb;break-inside:avoid}}
</style>
</head>
<body>
<header class="top">
  <div class="wrap hero">
    <div>
      <a class="back web" href="/lab/">&larr; Lab</a>
      <h1>Laptop Inspector</h1>
      <p class="lede">Check a used laptop before you pay for it. Work through the steps in any order; the verdict updates as you go.</p>
      <p class="fine web">Everything runs in this browser. Nothing is uploaded.</p>
      <p class="fine local">Running from the scanner on this laptop. Nothing leaves this machine.</p>
    </div>
    <div class="summary" role="region" aria-label="Progress">
      <div class="sum-head"><span>Progress</span><b id="sumCount">0 steps done</b></div>
      <div class="meter"><i id="sumBar"></i></div>
      <ul class="sum-list" id="sumList"></ul>
      <div class="sum-verdict"><div><span>Verdict so far</span><b id="sumVerdict">Not enough checks yet</b></div><a class="btn small" href="#report">Open verdict</a></div>
    </div>
  </div>
</header>
<nav class="steps" aria-label="Steps"><div class="wrap scroll" id="nav"></div></nav>
<main class="wrap">

<section id="scan" tabindex="-1" aria-labelledby="h-scan">
  <div class="sec-head"><h2 id="h-scan">Hardware scan</h2><span class="chip" id="chip-scan"></span></div>
  <div class="local">
    <p class="intro">Reads battery wear, disk health, Device Manager errors, crashes in the last 30 days and security state from Windows, then runs a short CPU load. About 30 seconds. Keep the charger in and close heavy apps.</p>
    <div class="row"><button class="btn primary" id="start">Run scan</button><button class="btn" id="retry">Refresh results</button><button class="btn ghost" id="stop">Close scanner</button></div>
    <div class="meter"><i id="progress"></i></div>
    <p class="status" id="scanStatus" role="status">Ready</p>
    <div class="log" id="log"></div>
    <div class="flags" id="flags"></div>
    <div class="hw" id="hardware"></div>
  </div>
  <div class="web">
    <p class="intro">Some checks only Windows can answer: battery wear, disk health and errors, Device Manager faults, crashes in the last 30 days, TPM, BitLocker and activation. A small PowerShell script reads them on the laptop you are checking and opens this same page with the results.</p>
    <ol class="how">
      <li><div><b>Download the script onto the laptop</b><a class="btn primary" href="LaptopScanner.ps1" download>Download LaptopScanner.ps1</a></div></li>
      <li><div><b>Run it from PowerShell in the Downloads folder</b><div class="code"><code id="cmd">powershell -ExecutionPolicy Bypass -File .\LaptopScanner.ps1</code><button class="btn small" id="copy">Copy</button></div></div></li>
      <li><div><b>Press Run scan in the page that opens</b><span class="muted">Keep the PowerShell window open until you finish.</span></div></li>
    </ol>
    <p class="fine">No install and no admin needed; running as admin adds disk details. It only reads and changes nothing. Skip it if you like: the steps below work right here.</p>
  </div>
</section>

<section id="keyboard" tabindex="-1" aria-labelledby="h-keyboard">
  <div class="sec-head"><h2 id="h-keyboard">Keyboard</h2><span class="chip" id="chip-keyboard"></span></div>
  <p class="intro">Press Start, then press every key once. Keys turn copper when they register; an amber ring means the key repeated on its own. Fn and some media keys never reach a browser.</p>
  <div class="row">
    <button class="btn primary" id="keyStart" aria-pressed="false">Start keyboard test</button>
    <button class="btn" id="layout" aria-pressed="false">Numpad</button>
    <button class="btn" id="exclude" aria-pressed="false">Mark missing keys</button>
    <button class="btn ghost" id="keyReset">Reset</button>
    <span class="chip" id="keyCount">0 keys</span>
  </div>
  <div class="keypad" tabindex="0" aria-label="Keyboard map"><div class="keyboard" id="keys"></div></div>
  <p class="status" id="keyHint" role="status">Press Start to capture keys.</p>
</section>

<section id="screen" tabindex="-1" aria-labelledby="h-screen">
  <div class="sec-head"><h2 id="h-screen">Screen</h2><span class="chip" id="chip-screen"></span></div>
  <p class="intro">Each colour opens full screen. Look for dots that stay one colour, bright patches along the edges, lines and yellow tints. Click or press Space for the next colour, Esc to stop.</p>
  <div class="swatches" id="colors"></div>
  <button id="pixel" hidden aria-label="Next colour"><span>Click for next colour · Esc to stop</span></button>
</section>

<section id="media" tabindex="-1" aria-labelledby="h-media">
  <div class="sec-head"><h2 id="h-media">Camera and sound</h2><span class="chip" id="chip-media"></span></div>
  <p class="intro">The browser asks before using the camera or microphone. Recordings stay on this page.</p>
  <div class="tiles">
    <div class="tile" id="t-cam"><h3>Webcam</h3><video id="cam" autoplay muted playsinline hidden></video><p id="camMsg">Check the picture is sharp and the light next to the lens turns on.</p><button class="btn" id="camera">Start camera</button></div>
    <div class="tile" id="t-mic"><h3>Microphone</h3><audio id="audio" controls hidden></audio><p id="micMsg">Records 5 seconds, then play it back.</p><button class="btn" id="mic">Record 5 seconds</button></div>
    <div class="tile" id="t-spk"><h3>Speakers</h3><p id="spkMsg">Plays a tone on the left, then on the right. Each side should sound clean.</p><button class="btn" id="sound">Play left, then right</button></div>
  </div>
</section>

<section id="checklist" tabindex="-1" aria-labelledby="h-checklist">
  <div class="sec-head"><h2 id="h-checklist">Checklist</h2><span class="chip" id="chip-checklist"></span></div>
  <p class="intro">Mark each item after you try it. Leave an item blank if you could not test it; blanks lower the confidence of the verdict.</p>
  <div id="manual"></div>
  <label>Notes<textarea id="notes" rows="3" placeholder="Scratches, missing screws, what the seller said"></textarea></label>
  <div class="row"><button class="btn ghost small" id="clearManual">Clear checklist</button></div>
</section>

<section id="price" tabindex="-1" aria-labelledby="h-price">
  <div class="sec-head"><h2 id="h-price">Price</h2><span class="chip" id="chip-price"></span></div>
  <p class="intro">Enter the seller's price and what the same model and configuration sells for locally. There is no live market lookup; sold listings are better than asking prices.</p>
  <div class="grid">
    <label>Seller's price (₹)<input type="number" min="0" inputmode="numeric" id="ask"></label>
    <label>Market low (₹)<input type="number" min="0" inputmode="numeric" id="low"></label>
    <label>Market high (₹)<input type="number" min="0" inputmode="numeric" id="high"></label>
    <label>Expected repairs (₹)<input type="number" min="0" inputmode="numeric" id="repair" placeholder="0"></label>
    <label>₹ per US$ (optional)<input type="number" min="1" inputmode="decimal" id="fx"></label>
  </div>
  <div id="valuation" aria-live="polite"></div>
</section>

<section id="report" tabindex="-1" aria-labelledby="h-report">
  <div class="sec-head"><h2 id="h-report">Verdict</h2></div>
  <p class="intro">Based on what you tested, not a guarantee. Untested items lower the confidence; a serious fault overrides the score.</p>
  <div id="result" aria-live="polite"></div>
  <div class="row"><button class="btn primary" id="save">Save report</button><button class="btn" id="print">Print or PDF</button><button class="btn ghost" id="newLaptop">Start a new laptop</button></div>
</section>
</main>
<footer class="wrap">Laptop Inspector · runs offline · Windows 10 and 11 for the scan</footer>
<script>
{
const $=id=>document.getElementById(id);
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const money=n=>'₹'+Math.round(n).toLocaleString('en-IN');
const STEPS=[['scan','Hardware scan'],['keyboard','Keyboard'],['screen','Screen'],['media','Camera and sound'],['checklist','Checklist'],['price','Price'],['report','Verdict']];
const items=[['Display: dead pixels / colours',10,'Use the screen test above.'],['Display: bleeding / flicker',5,'Black screen in a dim room; tilt the lid.'],['Keyboard physical keys',10,'Every key types and none stick.'],['Touchpad / clicks / scrolling',5,'Two-finger scroll and both click corners.'],['Hinges / chassis / cracks',10,'Open and close slowly; check corners and bezel.'],['Battery swelling / liquid signs',10,'Lid sits flat, touchpad not raised, no stains under keys.'],['USB-A ports',3,'A pen drive or mouse in each port.'],['USB-C / charging ports',3,'Charge through each port that should.'],['HDMI / external display',2,'Only if you have a screen to plug in.'],['Wi-Fi',4,'Join a network and open a page.'],['Bluetooth',2,'Pair a phone or earbuds.'],['Webcam',2,'Use the camera test above.'],['Microphone',2,'Record and play back above.'],['Speakers / headphone jack',3,'Speaker test above; try earphones too.'],['Charger / cable',4,'Original wattage, no exposed wire.'],['Fan noise / heat',5,'No grinding fan; base not too hot to touch.'],['Fingerprint / other sensors',2,'Sign in with them if set up.'],['Purchase invoice / ownership',5,'A bill that matches the serial number.'],['BIOS lock / company management cleared',5,'No BIOS password, not managed by a company.'],['Keyboard backlight',2,'Cycle through the levels.']];
const GROUPS=[['Display',[0,1]],['Keyboard, touchpad and sensors',[2,3,19,16]],['Body, battery and power',[4,5,14,15]],['Ports and wireless',[6,7,8,9,10]],['Camera and sound',[11,12,13]],['Paperwork and locks',[17,18]]];
const OPTS=[['pass','Pass'],['warn','Minor'],['fail','Fail'],['na','N/A']];
const PRICE=['ask','low','high','repair','fx'];
const COLORS=[['Red','#ff0000'],['Green','#00ff00'],['Blue','#0000ff'],['White','#ffffff'],['Black','#000000'],['Grey','#808080'],['Gradient','linear-gradient(90deg,#000,#fff)']];
const rows=[['Escape','F1','F2','F3','F4','F5','F6','F7','F8','F9','F10','F11','F12','PrintScreen','Delete'],['Backquote','Digit1','Digit2','Digit3','Digit4','Digit5','Digit6','Digit7','Digit8','Digit9','Digit0','Minus','Equal','Backspace'],['Tab','KeyQ','KeyW','KeyE','KeyR','KeyT','KeyY','KeyU','KeyI','KeyO','KeyP','BracketLeft','BracketRight','Backslash'],['CapsLock','KeyA','KeyS','KeyD','KeyF','KeyG','KeyH','KeyJ','KeyK','KeyL','Semicolon','Quote','Enter'],['ShiftLeft','KeyZ','KeyX','KeyC','KeyV','KeyB','KeyN','KeyM','Comma','Period','Slash','ShiftRight'],['ControlLeft','MetaLeft','AltLeft','Space','AltRight','ContextMenu','ControlRight','ArrowLeft','ArrowUp','ArrowDown','ArrowRight']];
const pad=['NumLock','NumpadDivide','NumpadMultiply','NumpadSubtract','Numpad7','Numpad8','Numpad9','NumpadAdd','Numpad4','Numpad5','Numpad6','Numpad1','Numpad2','Numpad3','NumpadEnter','Numpad0','NumpadDecimal'];
const NAMES={Escape:'Esc',Backquote:'`',Minus:'-',Equal:'=',Backspace:'⌫',BracketLeft:'[',BracketRight:']',Backslash:'\\',CapsLock:'Caps',Semicolon:';',Quote:"'",Comma:',',Period:'.',Slash:'/',ShiftLeft:'Shift',ShiftRight:'Shift',ControlLeft:'Ctrl',ControlRight:'Ctrl',MetaLeft:'Win',AltLeft:'Alt',AltRight:'Alt',ContextMenu:'Menu',Space:'Space',PrintScreen:'PrtSc',Delete:'Del',ArrowLeft:'←',ArrowUp:'↑',ArrowDown:'↓',ArrowRight:'→',NumLock:'Num',NumpadDivide:'/',NumpadMultiply:'*',NumpadSubtract:'-',NumpadAdd:'+',NumpadEnter:'Enter',NumpadDecimal:'.'};
const KEY='laptop-inspector';
let scan=null,timer=null,keyMode=false,exclude=false,num=false,lastVal=null,camStream=null,shown=-1;
const hits=new Set(),omitted=new Set(),repeated=new Set(),seen=new Set(),manual={},media={cam:false,mic:false,spk:false};

try{const s=JSON.parse(localStorage.getItem(KEY)||'{}');Object.assign(manual,s.manual||{});if(s.notes)$('notes').value=s.notes;(s.price||[]).forEach((v,i)=>{if(v)$(PRICE[i]).value=v})}catch(e){}
function save(){try{localStorage.setItem(KEY,JSON.stringify({manual,notes:$('notes').value,price:PRICE.map(id=>$(id).value)}))}catch(e){}}

$('nav').innerHTML=STEPS.map(([id,n])=>`<a href="#${id}" id="nav-${id}"><i class="dot"></i>${n}</a>`).join('');

function codes(){return rows.flat().concat(num?pad:[])}
function label(k){return NAMES[k]||k.replace('Key','').replace('Digit','').replace('Numpad','')}
function kp(){const a=codes().filter(k=>!omitted.has(k));return a.length?a.filter(k=>hits.has(k)).length/a.length:0}
function renderKeys(){const r=rows.concat(num?[pad]:[]);$('keys').innerHTML=r.map(row=>`<div class="keyrow">${row.map(k=>`<div data-key="${k}" class="key${hits.has(k)?' hit':''}${omitted.has(k)?' off':''}${repeated.has(k)?' repeat':''}${k==='Space'?' space':/Shift|Backspace|Enter|Tab|CapsLock/.test(k)?' wide':''}">${esc(label(k))}</div>`).join('')}</div>`).join('');const a=codes().filter(k=>!omitted.has(k));$('keyCount').textContent=`${a.filter(k=>hits.has(k)).length} of ${a.length} keys`;$('keys').parentElement.classList.toggle('marking',exclude)}
function setKeyMode(on){keyMode=on;$('keyStart').setAttribute('aria-pressed',on);$('keyStart').textContent=on?'Stop keyboard test':'Start keyboard test';if(on)setExclude(false);$('keyHint').textContent=on?'Listening. Press each key once; Ctrl+Esc stops.':'Keyboard capture stopped.'}
function setExclude(on){exclude=on;$('exclude').setAttribute('aria-pressed',on);if(on&&keyMode)setKeyMode(false);if(on)$('keyHint').textContent='Click keys this laptop does not have. Press the button again when done.';renderKeys()}
$('keyStart').onclick=()=>setKeyMode(!keyMode);
$('exclude').onclick=()=>setExclude(!exclude);
$('layout').onclick=()=>{num=!num;$('layout').setAttribute('aria-pressed',num);renderKeys();changed()};
$('keyReset').onclick=()=>{hits.clear();repeated.clear();omitted.clear();renderKeys();changed()};
$('keys').onclick=e=>{const k=e.target.dataset.key;if(exclude&&k){omitted.has(k)?omitted.delete(k):omitted.add(k);renderKeys();changed()}};
window.addEventListener('keydown',e=>{if(!keyMode)return;if(e.code==='Escape'&&e.ctrlKey){setKeyMode(false);return}e.preventDefault();if(e.repeat)repeated.add(e.code);else hits.add(e.code);renderKeys();changed()});
renderKeys();

$('colors').innerHTML=COLORS.map(([n,c],i)=>`<button class="swatch" data-c="${i}" style="--c:${c}"><i></i><span>${n}</span></button>`).join('');
function showColor(i){if(i>=COLORS.length)return closePixel();shown=i;seen.add(i);const p=$('pixel');p.style.background=COLORS[i][1];p.hidden=false;document.querySelector(`[data-c="${i}"]`).classList.add('seen');changed()}
function closePixel(){shown=-1;$('pixel').hidden=true;if(document.fullscreenElement)document.exitFullscreen().catch(()=>{})}
$('colors').onclick=e=>{const b=e.target.closest('[data-c]');if(!b)return;showColor(+b.dataset.c);$('pixel').focus();$('pixel').requestFullscreen?.().catch(()=>{})};
$('pixel').onclick=()=>showColor(shown+1);
document.addEventListener('keydown',e=>{if(shown<0)return;if(e.key==='Escape')closePixel();else if(e.key===' '||e.key==='ArrowRight'){e.preventDefault();showColor(shown+1)}});
document.addEventListener('fullscreenchange',()=>{if(!document.fullscreenElement&&shown>=0)closePixel()});

$('camera').onclick=async()=>{if(camStream){camStream.getTracks().forEach(t=>t.stop());camStream=null;$('cam').srcObject=null;$('cam').hidden=true;$('camera').textContent='Start camera';return}try{camStream=await navigator.mediaDevices.getUserMedia({video:true});$('cam').srcObject=camStream;$('cam').hidden=false;$('camera').textContent='Stop camera';$('camMsg').textContent='Camera is on.';media.cam=true;changed()}catch(e){$('camMsg').textContent='Camera unavailable: '+e.message}};
$('mic').onclick=async()=>{let stream;try{stream=await navigator.mediaDevices.getUserMedia({audio:true})}catch(e){$('micMsg').textContent='Microphone unavailable: '+e.message;return}const rec=new MediaRecorder(stream),chunks=[];rec.ondataavailable=e=>chunks.push(e.data);rec.onstop=()=>{stream.getTracks().forEach(t=>t.stop());const a=$('audio');if(a.src)URL.revokeObjectURL(a.src);a.src=URL.createObjectURL(new Blob(chunks,{type:rec.mimeType}));a.hidden=false;$('mic').disabled=false;$('mic').textContent='Record again';$('micMsg').textContent='Play it back: your voice should be clear, without hiss or crackle.';media.mic=true;changed()};rec.start();$('mic').disabled=true;let left=5;$('mic').textContent=`Recording… ${left}`;const iv=setInterval(()=>{left--;if(left>0)$('mic').textContent=`Recording… ${left}`;else{clearInterval(iv);rec.stop()}},1000)};
$('sound').onclick=async()=>{try{const ctx=new AudioContext();for(const [side,pan,f] of [['left',-1,440],['right',1,660]]){$('spkMsg').textContent=`Playing on the ${side}…`;const o=ctx.createOscillator(),g=ctx.createGain(),p=ctx.createStereoPanner();p.pan.value=pan;g.gain.value=.08;o.frequency.value=f;o.connect(g).connect(p).connect(ctx.destination);o.start();await new Promise(r=>setTimeout(r,800));o.stop()}await ctx.close();$('spkMsg').textContent='Played left, then right. Mark Speakers in the checklist.';media.spk=true;changed()}catch(e){$('spkMsg').textContent=e.message}};

$('manual').innerHTML=GROUPS.map(([g,ids])=>`<fieldset class="group"><legend>${g}</legend>${ids.map(i=>`<div class="item"><div><span id="l${i}">${esc(items[i][0])}</span><small>${esc(items[i][2])}</small></div><div class="seg" role="radiogroup" aria-labelledby="l${i}">${OPTS.map(([v,t])=>`<label class="opt ${v}"><input type="radio" name="m${i}" value="${v}"${manual[i]===v?' checked':''}><span>${t}</span></label>`).join('')}</div></div>`).join('')}</fieldset>`).join('');
$('manual').addEventListener('change',e=>{const m=/^m(\d+)$/.exec(e.target.name||'');if(m){manual[m[1]]=e.target.value;changed()}});
$('notes').addEventListener('input',changed);
$('clearManual').onclick=()=>{for(const k in manual)delete manual[k];$('manual').querySelectorAll('input').forEach(i=>i.checked=false);changed()};

function valuation(){const [ask,low,high,repair,fx]=PRICE.map(id=>parseFloat($(id).value));const out=$('valuation');if(!(low>0)||!(high>=low)||!(ask>0)||repair<0){lastVal=null;out.innerHTML='<p class="muted">Enter the seller\'s price and a market low and high to see where it sits.</p>';return}const r=repair>0?repair:0,a=Math.max(0,low-r),b=Math.max(0,high-r),tone=ask>b?'bad':ask<=a?'ok':'';const verdict=ask>b?'Above the fair range: negotiate':ask<=a?'At or below the low end of the range':'Inside the fair range';lastVal={a,b,ask,repair:r,verdict};const lo=Math.min(a,ask)*.9,hi=Math.max(b,ask)*1.1,p=v=>(v-lo)/(hi-lo)*100;out.innerHTML=`<p class="val-verdict ${tone}">${verdict}</p><div class="range" role="img" aria-label="Fair range ${money(a)} to ${money(b)}, seller asks ${money(ask)}"><span class="band" style="left:${p(a)}%;width:${p(b)-p(a)}%"></span><span class="ask" style="left:${p(ask)}%"></span></div><div class="range-labels"><span>Fair range <b>${money(a)} – ${money(b)}</b>${fx>0?` (US$${Math.round(a/fx).toLocaleString()}–${Math.round(b/fx).toLocaleString()})`:''}</span><span>Seller asks <b>${money(ask)}</b></span></div><p class="fine" style="margin-top:10px">Fair range is your market low and high minus expected repairs (${money(r)}). A rough guide, not an appraisal.</p>`}
PRICE.forEach(id=>$(id).addEventListener('input',changed));

function assessment(){const unknown=[],critical=[];let sum=0,weight=0,total=0;items.forEach(([n,w],i)=>{const v=manual[i]||'unknown';if(v==='na')return;total+=w;if(v==='unknown'){unknown.push(n);return}sum+=w*(v==='pass'?100:v==='warn'?55:0);weight+=w;if(v==='fail'&&[5,17,18].includes(i))critical.push(n)});for(const g of scan?.data||[])if(g.name==='Health flags')for(const [k,v] of Object.entries(g.values))if(String(v).startsWith('FAIL'))critical.push(k);const score=weight?Math.round(sum/weight):null,coverage=total?Math.round(100*weight/total):0,k=kp(),keyManual=manual[2]||'unknown';if(keyManual==='pass'&&k<1)unknown.push('Keyboard: not every key on the map registered; mark missing keys or check by hand');let verdict=critical.length?'Avoid, or investigate the critical issues':coverage<80||score===null?'Incomplete inspection':score<60?'High risk':score<80?'Negotiate and inspect closer':'Condition looks good';if(keyManual==='pass'&&k<1&&verdict==='Condition looks good')verdict='Keyboard not fully verified';if(lastVal&&lastVal.ask>lastVal.b&&verdict==='Condition looks good')verdict='Good condition, but negotiate the price';const tone=critical.length||(score!==null&&score<60)?'bad':verdict==='Condition looks good'?'ok':verdict.startsWith('Incomplete')?'':'warn';return {score,coverage,critical,unknown,verdict,tone,keyboard:Math.round(k*100)}}
function hwTables(){return (scan?.data||[]).map(g=>`<h4>${esc(g.name)}</h4><div class="tbl"><table>${Object.entries(g.values).map(([k,v])=>`<tr><td>${esc(k)}</td><td>${esc(typeof v==='object'?JSON.stringify(v):v)}</td></tr>`).join('')}</table></div>`).join('')}
function reportHtml(a){const v=lastVal;return `<div class="verdict ${a.tone}"><h3>${esc(a.verdict)}</h3><div class="figs"><div><b>${a.score===null?'–':a.score}</b>Checklist score</div><div><b>${a.coverage}%</b>Checklist covered</div><div><b>${a.keyboard}%</b>Keys registered</div><div><b>${v?money(v.ask):'–'}</b>${v?esc(v.verdict):'Price not entered'}</div></div></div><div class="report-body"><h4>Critical issues</h4>${a.critical.length?`<ul>${a.critical.map(x=>`<li>${esc(x)}</li>`).join('')}</ul>`:'<p class="muted">None recorded.</p>'}${a.unknown.length?`<details${a.unknown.length<=6?' open':''}><summary>Not tested yet (${a.unknown.length})</summary><ul>${a.unknown.map(x=>`<li>${esc(x)}</li>`).join('')}</ul></details>`:'<h4>Not tested yet</h4><p class="muted">Everything was tested.</p>'}${$('notes').value?`<h4>Notes</h4><p>${esc($('notes').value)}</p>`:''}<details><summary>All checklist results</summary><div class="tbl"><table>${items.map(([n],i)=>`<tr><td>${esc(n)}</td><td>${esc(({pass:'Pass',warn:'Minor issue',fail:'Fail',na:'N/A'})[manual[i]]||'Not tested')}</td></tr>`).join('')}</table></div></details>${scan?.data?.length?`<details><summary>Hardware scan results</summary>${hwTables()}</details>`:''}</div>`}

function stepStatus(a){const n=Object.keys(manual).length;return {scan:LOCAL?(scan?.state==='Complete'?'done':scan?.state==='Running'?'active':''):'optional',keyboard:kp()>=.9?'done':hits.size?'active':'',screen:seen.size>=COLORS.length?'done':seen.size?'active':'',media:media.cam&&media.mic&&media.spk?'done':media.cam||media.mic||media.spk?'active':'',checklist:a.coverage>=80?'done':n?'active':'',price:lastVal?'done':''}}
const WORD={done:'Done',active:'In progress',optional:'Optional','':'Not started'};
function changed(){valuation();const a=assessment(),st=stepStatus(a),ids=Object.keys(st).filter(k=>st[k]!=='optional'),done=ids.filter(k=>st[k]==='done').length;for(const [id,n] of STEPS){const s=st[id];$('nav-'+id).querySelector('.dot').className='dot '+(s??'');const c=$('chip-'+id);if(c){c.textContent=WORD[s];c.className='chip '+s}}$('sumList').innerHTML=STEPS.filter(([id])=>id in st).map(([id,n])=>`<li><i class="dot ${st[id]}"></i>${n}</li>`).join('');$('sumCount').textContent=`${done} of ${ids.length} steps done`;$('sumBar').style.width=(100*done/ids.length)+'%';$('sumVerdict').textContent=a.coverage<30&&!a.critical.length?'Not enough checks yet':a.verdict;$('result').innerHTML=reportHtml(a);save()}

$('save').onclick=()=>{const a=assessment();const blob=new Blob([`<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Laptop inspection report</title><style>body{font:15px/1.5 system-ui,sans-serif;max-width:860px;margin:32px auto;padding:0 16px;color:#1b1b1d}table{width:100%;border-collapse:collapse}td{padding:6px 8px;border-bottom:1px solid #ddd;vertical-align:top}.verdict{border-left:6px solid #888;padding:12px 18px;background:#f5f3ef}.verdict.ok{border-color:#2f7d4a}.verdict.warn{border-color:#8a5d00}.verdict.bad{border-color:#b3261e}.figs{display:flex;gap:24px;flex-wrap:wrap}.figs b{display:block;font-size:22px}details{margin-top:12px}</style></head><body><h1>Laptop inspection report</h1><p>${esc(new Date().toLocaleString())}</p>${reportHtml(a).replace(/<details>/g,'<details open>')}</body></html>`],{type:'text/html'});const u=URL.createObjectURL(blob),l=document.createElement('a');l.href=u;l.download='Laptop-Inspection-Report.html';l.click();setTimeout(()=>URL.revokeObjectURL(u),1000)};
$('print').onclick=()=>{document.querySelectorAll('#result details').forEach(d=>d.open=true);window.print()};
$('newLaptop').onclick=()=>{if(!confirm('Clear the checklist, notes, prices and test results for a new laptop?'))return;try{localStorage.removeItem(KEY)}catch(e){}location.reload()};
$('copy').onclick=async()=>{try{await navigator.clipboard.writeText($('cmd').textContent);$('copy').textContent='Copied'}catch(e){$('copy').textContent='Select and copy'}setTimeout(()=>$('copy').textContent='Copy',2000)};

async function api(path,method='GET'){const r=await fetch('/'+TOKEN+'/'+path,{method});if(!r.ok)throw Error('Local scanner error '+r.status);return r.json()}
function showScan(s){scan=s;const pct=s.progress||0;$('progress').style.width=pct+'%';$('scanStatus').textContent=s.state==='Running'?`Scanning… ${pct}%`:s.state==='Complete'?'Scan complete. Continue with the steps below.':s.state==='Failed'?'Scan stopped early; results may be incomplete.':'Ready';$('log').innerHTML=(s.log||[]).map(x=>`<div>${esc(x)}</div>`).join('');const data=s.data||[],flags=data.find(g=>g.name==='Health flags');$('flags').innerHTML=flags?Object.entries(flags.values).map(([k,v])=>{const t=String(v);return `<div class="flag ${t.startsWith('FAIL')?'bad':t.startsWith('WARN')?'warn':'ok'}"><b>${esc(k)}</b>: ${esc(t)}</div>`}).join(''):'';$('hardware').innerHTML=data.filter(g=>g!==flags).map(g=>`<div class="hw-card"><h3>${esc(g.name)}</h3><dl>${Object.entries(g.values).map(([k,v])=>`<dt>${esc(k)}</dt><dd>${esc(typeof v==='object'?JSON.stringify(v):v)}</dd>`).join('')}</dl></div>`).join('');changed()}
async function poll(){try{const s=await api('status');showScan(s);if(s.state==='Running')timer=setTimeout(poll,1000);else $('start').disabled=false}catch(e){$('scanStatus').textContent=e.message;$('start').disabled=false}}
if(LOCAL){$('start').onclick=async()=>{try{$('start').disabled=true;clearTimeout(timer);await api('start','POST');poll()}catch(e){$('scanStatus').textContent=e.message;$('start').disabled=false}};$('retry').onclick=()=>{clearTimeout(timer);poll()};$('stop').onclick=async()=>{if(!confirm('Close the scanner? The PowerShell window will stop; this page keeps your results.'))return;try{await api('stop','POST')}catch(e){}clearTimeout(timer);$('scanStatus').textContent='Scanner closed. You can close the PowerShell window.';['start','retry','stop'].forEach(id=>$(id).disabled=true)};poll()}

const links=[...document.querySelectorAll('#nav a')];
if(CSS.supports('scroll-target-group: auto')){const sync=()=>{const cur=document.querySelector('#nav a:target-current');links.forEach(l=>l.setAttribute('aria-current',l===cur?'true':'false'))};sync();document.addEventListener('scrollend',sync)}
else{const spy=new IntersectionObserver(es=>{for(const en of es)if(en.isIntersecting)links.forEach(l=>{const on=l.getAttribute('href')==='#'+en.target.id;l.classList.toggle('target-current',on);l.setAttribute('aria-current',on)})},{rootMargin:'-45% 0px -50% 0px'});document.querySelectorAll('main section').forEach(s=>spy.observe(s))}
changed();
}
</script>
</body>
</html>
'@
$html = $html.Replace('__TOKEN__',$token)
$scanScript = {
  $ErrorActionPreference='Stop'
  function emit($name,$values,$pct){ @{kind='group';name=$name;values=$values;progress=$pct} | ConvertTo-Json -Depth 8 -Compress }
  function note($s,$pct){ @{kind='note';message=$s;progress=$pct} | ConvertTo-Json -Compress }
  function safe($block){try { & $block } catch { 'Unavailable: '+$_.Exception.Message } }
  $flags=@{}
  note 'Reading system information' 5
  try {
    $cs=Get-CimInstance Win32_ComputerSystem; $bios=Get-CimInstance Win32_BIOS; $os=Get-CimInstance Win32_OperatingSystem
    emit 'System' ([ordered]@{'Manufacturer'=$cs.Manufacturer;'Model'=$cs.Model;'Serial'=$bios.SerialNumber;'BIOS version'=$bios.SMBIOSBIOSVersion;'BIOS date'=[string]$bios.ReleaseDate;'Windows'=$os.Caption;'Build'=$os.BuildNumber;'Architecture'=$os.OSArchitecture;'Installed RAM GB'=[math]::Round($cs.TotalPhysicalMemory/1GB,2);'Last boot'=[string]$os.LastBootUpTime}) 12
  } catch { note ('System information unavailable: '+$_.Exception.Message) 12 }
  try {
    $cpu=Get-CimInstance Win32_Processor; $mem=Get-CimInstance Win32_PhysicalMemory
    $v=[ordered]@{}; $i=0; foreach($c in $cpu){$i++;$v["CPU $i"]="$($c.Name); $($c.NumberOfCores) cores; $($c.NumberOfLogicalProcessors) threads; max $($c.MaxClockSpeed) MHz"}; $i=0
    foreach($m in $mem){$i++;$v["RAM module $i"]="$([math]::Round($m.Capacity/1GB,1)) GB; $($m.ConfiguredClockSpeed) MHz; $($m.Manufacturer)"}; emit 'Processor and memory' $v 20
  } catch { note ('CPU/RAM unavailable: '+$_.Exception.Message) 20 }
  try {
    $v=[ordered]@{};$i=0; foreach($g in Get-CimInstance Win32_VideoController){$i++;$v["Adapter $i"]="$($g.Name); $($g.CurrentHorizontalResolution)x$($g.CurrentVerticalResolution); $($g.CurrentRefreshRate) Hz; driver $($g.DriverVersion)"}; emit 'Graphics' $v 25
  } catch { note ('Graphics unavailable: '+$_.Exception.Message) 25 }
  note 'Checking battery capacity' 30
  try {
    $b=Get-CimInstance -Namespace root/wmi -ClassName BatteryStaticData; $f=Get-CimInstance -Namespace root/wmi -ClassName BatteryFullChargedCapacity; $cy=@(); try {$cy=Get-CimInstance -Namespace root/wmi -ClassName BatteryCycleCount -ErrorAction Stop} catch {}
    $v=[ordered]@{}; $i=0
    foreach($x in $b){$i++; $match=$f|Where-Object InstanceName -eq $x.InstanceName|Select-Object -First 1; $cycle=$cy|Where-Object InstanceName -eq $x.InstanceName|Select-Object -First 1
      $v["Battery $i design mWh"]=$x.DesignedCapacity; $v["Battery $i full mWh"]=$match.FullChargedCapacity; $v["Battery $i cycles"]=$cycle.CycleCount
      if($x.DesignedCapacity -gt 0 -and $match.FullChargedCapacity -gt 0){$health=[math]::Round(100*$match.FullChargedCapacity/$x.DesignedCapacity,1);$v["Battery $i capacity health %"]=$health;if($health -lt 60){$flags['Battery capacity below 60%']='WARN: replacement may be needed'}}
    }; if(!$i){$v['Battery']='No battery capacity data exposed'}; emit 'Battery' $v 37
  } catch { note ('Battery capacity unavailable: '+$_.Exception.Message) 37 }
  try {
    $v=[ordered]@{}; $i=0; foreach($b in Get-CimInstance Win32_Battery){$i++;$v["Battery $i status code"]=$b.BatteryStatus;$v["Battery $i charge %"]=$b.EstimatedChargeRemaining}; if($i){emit 'Battery status' $v 40}
  } catch { note 'Battery status unavailable' 40 }
  note 'Reading storage health (may require administrator)' 43
  try {
    $v=[ordered]@{}; $i=0; foreach($d in Get-PhysicalDisk){$i++;$v["Disk $i"]="$($d.FriendlyName); $([math]::Round($d.Size/1GB,1)) GB; $($d.MediaType); health $($d.HealthStatus); operational $($d.OperationalStatus -join ', ')";
      if([string]$d.HealthStatus -eq 'Unhealthy'){$flags["Disk $i health"]='FAIL: unhealthy storage'}
      if([string]$d.HealthStatus -eq 'Warning'){$flags["Disk $i health"]='WARN: storage warning'}
      try{$r=Get-StorageReliabilityCounter -PhysicalDisk $d -ErrorAction Stop; foreach($p in 'PowerOnHours','Temperature','Wear','ReadErrorsTotal','WriteErrorsTotal','ReadErrorsUncorrected','WriteErrorsUncorrected'){if($null -ne $r.$p){$v["Disk $i $p"]=$r.$p}}; if($r.ReadErrorsUncorrected -gt 0 -or $r.WriteErrorsUncorrected -gt 0){$flags["Disk $i uncorrected errors"]='FAIL: investigate storage'}}catch{$v["Disk $i reliability"]='Unavailable'}
    }; if(!$i){$v['Physical disks']='Unavailable'}; emit 'Storage health' $v 52
  } catch { note ('Storage health unavailable: '+$_.Exception.Message) 52 }
  try {
    $v=[ordered]@{};foreach($d in Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3'){$v[$d.DeviceID]="$([math]::Round($d.Size/1GB,1)) GB total; $([math]::Round($d.FreeSpace/1GB,1)) GB free"};emit 'Volumes' $v 55
  }catch{note 'Volumes unavailable' 55}
  note 'Checking device errors and event history' 58
  try {
    $bad=Get-CimInstance Win32_PnPEntity -Filter 'ConfigManagerErrorCode <> 0' | Select-Object -First 30
    $v=[ordered]@{};foreach($d in $bad){$v[$d.Name]="Device error $($d.ConfigManagerErrorCode)"};if(!$v.Count){$v['Device errors']='None reported'};emit 'Device Manager' $v 64
  }catch{note 'Device Manager unavailable' 64}
  try {
    $since=(Get-Date).AddDays(-30);$v=[ordered]@{}
    foreach($pair in @(@('Unexpected shutdowns',41,'Microsoft-Windows-Kernel-Power'),@('Bugcheck reports',1001,'Microsoft-Windows-WER-SystemErrorReporting'),@('Hardware errors',18,'Microsoft-Windows-WHEA-Logger'))){
      try{$events=@(Get-WinEvent -FilterHashtable @{LogName='System';Id=$pair[1];ProviderName=$pair[2];StartTime=$since} -MaxEvents 200 -ErrorAction Stop);$v[$pair[0]]=$events.Count}catch{if($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound*'){$v[$pair[0]]=0}else{$v[$pair[0]]='Unavailable'}}
    };emit 'Event history (last 30 days, max 200 per type)' $v 70
  }catch{note 'Event history unavailable' 70}
  try {
    $v=[ordered]@{};$v['Secure Boot']=safe { Confirm-SecureBootUEFI };$v['TPM']=safe { $t=Get-Tpm; "Present=$($t.TpmPresent); Ready=$($t.TpmReady)" };$v['Domain joined']=$cs.PartOfDomain
    $v['Organization registration']=safe { $lines=@(dsregcmd /status 2>$null | Select-String '^\s*(AzureAdJoined|DomainJoined|WorkplaceJoined)\s*:'); if($lines.Count){($lines|ForEach-Object {$_.Line.Trim()}) -join '; '}else{'Unknown'} }
    $v['Windows activation']=safe { $a=Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" | Select-Object -First 1; if($null -eq $a){'Unknown'}elseif($a.LicenseStatus -eq 1){'Activated'}else{"License status $($a.LicenseStatus)"} }
    $v['BitLocker status']=safe { $b=Get-BitLockerVolume -MountPoint $env:SystemDrive; [string]$b.ProtectionStatus };emit 'Security (not proof of ownership)' $v 76
  }catch{note 'Security checks unavailable' 76}
  note 'Running short CPU workload (about 5 seconds)' 80
  try {
    $sw=[Diagnostics.Stopwatch]::StartNew();$n=0;[double]$acc=0
    while($sw.Elapsed.TotalSeconds -lt 5){for($j=1;$j -le 1000;$j++){$acc += [math]::Sqrt($j)};$n+=1000};$sw.Stop()
    emit 'Short CPU workload' ([ordered]@{'Duration seconds'=[math]::Round($sw.Elapsed.TotalSeconds,2);'Operations per second'=[math]::Round($n/$sw.Elapsed.TotalSeconds);'Interpretation'='Single-thread PowerShell workload only; not a standardized benchmark or thermal test'}) 88
  }catch{note 'CPU workload unavailable' 88}
  if(!$flags.Count){$flags['Automatic flags']='No critical flags detected by available checks'};emit 'Health flags' $flags 98
  note 'Automatic scan complete. Continue guided tests.' 100
}
$state=@{state='Ready';progress=0;log=@();data=@()};$job=$null;$running=$true
function send($ctx,$status,$type,$body){
  $bytes=[Text.Encoding]::UTF8.GetBytes($body);$ctx.Response.StatusCode=$status;$ctx.Response.ContentType=$type;$ctx.Response.ContentLength64=$bytes.Length
  try{$ctx.Response.OutputStream.Write($bytes,0,$bytes.Length)}finally{$ctx.Response.Close()}
}
function updateScan {
  if($null -eq $script:job){return}
  foreach($line in @(Receive-Job -Job $script:job -ErrorAction SilentlyContinue)){
    try{$o=$line|ConvertFrom-Json;if($o.kind -eq 'group'){$script:state.data+=@(@{name=$o.name;values=$o.values})}elseif($o.kind -eq 'note'){$script:state.log+=@($o.message)};$script:state.progress=$o.progress}catch{$script:state.log+=@('A diagnostic output could not be parsed.')}
  }
  if($script:job.State -ne 'Running' -and $script:job.State -ne 'NotStarted'){
    if($script:job.State -eq 'Completed'){$script:state.state='Complete';$script:state.progress=100}else{$script:state.state='Failed';$script:state.log+=@('Scan stopped or failed; results may be incomplete.')}
    Remove-Job -Job $script:job -Force -ErrorAction SilentlyContinue;$script:job=$null
  }
}
try{
  $url=$prefix+$token+'/';Write-Host "Laptop Inspector: $url";Write-Host 'Keep this window open. Use Stop scanner when finished.'
  Start-Process $url
  while($running){
    $ctx=$http.GetContext();$path=$ctx.Request.Url.AbsolutePath
    try{
      if($path -eq "/$token/" -and $ctx.Request.HttpMethod -eq 'GET'){send $ctx 200 'text/html; charset=utf-8' $html;continue}
      if($path -eq "/$token/status" -and $ctx.Request.HttpMethod -eq 'GET'){updateScan;send $ctx 200 'application/json' ($state|ConvertTo-Json -Depth 12 -Compress);continue}
      if($path -eq "/$token/start" -and $ctx.Request.HttpMethod -eq 'POST'){
        updateScan;if($null -eq $job){$state=@{state='Running';progress=0;log=@('Starting scan');data=@()};$job=Start-Job -ScriptBlock $scanScript};send $ctx 200 'application/json' '{"ok":true}';continue
      }
      if($path -eq "/$token/stop" -and $ctx.Request.HttpMethod -eq 'POST'){send $ctx 200 'application/json' '{"ok":true}';$running=$false;continue}
      send $ctx 404 'text/plain' 'Not found'
    }catch{try{send $ctx 500 'text/plain' 'Scanner error'}catch{}}
  }
}finally{if($null -ne $job){Stop-Job $job -ErrorAction SilentlyContinue;Remove-Job $job -Force -ErrorAction SilentlyContinue};$http.Stop();$http.Close();Write-Host 'Scanner stopped.'}
