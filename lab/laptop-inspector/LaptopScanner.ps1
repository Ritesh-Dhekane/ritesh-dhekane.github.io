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
<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Laptop Inspector</title><style>
:root{color-scheme:dark;--bg:#10151f;--panel:#1b2433;--muted:#a6b4c9;--accent:#66b8ff;--ok:#42d392;--bad:#ff7474;--warn:#f5bd63}*{box-sizing:border-box}body{margin:0;background:var(--bg);color:#edf3ff;font:15px system-ui,sans-serif}main{max-width:1150px;margin:auto;padding:24px}h1,h2,h3{margin:0 0 12px}p{line-height:1.5;color:var(--muted)}section,.panel{background:var(--panel);border:1px solid #344258;border-radius:14px;padding:18px;margin:14px 0}button,input,select,textarea{font:inherit;border-radius:8px;border:1px solid #53647b;padding:9px;background:#121b29;color:inherit}button{cursor:pointer;background:#29394f}button:hover{border-color:var(--accent)}button.primary{background:#2267ad;color:white}button:disabled{opacity:.5;cursor:default}.row{display:flex;gap:10px;align-items:center;flex-wrap:wrap}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:10px}.muted,small{color:var(--muted)}.ok{color:var(--ok)}.bad{color:var(--bad)}.warn{color:var(--warn)}.bar{height:10px;background:#334156;border-radius:8px;overflow:hidden}.bar i{display:block;height:100%;background:var(--accent);transition:width .2s}table{width:100%;border-collapse:collapse}td,th{padding:8px;text-align:left;border-bottom:1px solid #344258;vertical-align:top;overflow-wrap:anywhere}th{color:var(--muted)}.keyrow{display:flex;gap:4px;margin:4px 0;flex-wrap:nowrap}.key{flex:1;min-width:0;padding:9px 2px;text-align:center;font-size:11px;background:#29364a;border:1px solid #45566e;border-radius:4px;overflow:hidden}.key.hit{background:#176344;border-color:var(--ok)}.key.off{opacity:.25}.key.repeat{border-color:var(--warn)}.key.wide{flex:2}.key.space{flex:6}.keypad{overflow-x:auto}.keyboard{min-width:550px}.manual{display:grid;grid-template-columns:1fr auto;gap:8px;align-items:center;padding:10px 0;border-bottom:1px solid #344258}.manual select{max-width:135px}.tag{font-size:12px;border:1px solid #53647b;padding:3px 8px;border-radius:20px}details{margin:10px 0}summary{cursor:pointer;color:var(--accent)}#pixel{position:fixed;inset:0;z-index:100;display:none;cursor:pointer}#pixel span{position:absolute;bottom:12px;left:12px;background:#555;color:white;padding:8px;border-radius:5px}#cam{max-width:100%;width:320px}pre{white-space:pre-wrap;overflow-wrap:anywhere}label{display:block;margin:6px 0} @media print{body{background:white;color:black}button,.noprint,#pixel{display:none!important}section,.panel{background:white;border-color:#aaa}p,small,.muted{color:#333}}
</style></head><body><main><header><h1>Laptop Inspector</h1><p>Local hardware diagnostics · Windows 10 / 11+ · No data sent online</p></header>
<section class="noprint"><h2>1. Automatic diagnostics</h2><p>Keep the charger connected and close heavy apps. The short CPU test temporarily uses processor resources. Run on a hard, ventilated surface.</p><div class="row"><button class="primary" id="start">Run scan</button><button id="retry">Refresh results</button><button id="stop">Stop scanner</button><span id="scanStatus" class="muted">Ready</span></div><div class="bar" style="margin-top:12px"><i id="progress" style="width:0%"></i></div><div id="log"></div></section>
<section><h2>2. Hardware report</h2><div id="hardware">Run the scan to populate this section.</div></section>
<section class="noprint"><h2>3. Keyboard test</h2><p>Click Start, then press every physical key on the laptop. Green means detected. Fn and some special keys may not reach the browser. Select keys absent on your layout to exclude them. Test keys individually; avoid Windows shortcuts.</p><div class="row"><button id="keyStart" class="primary">Start keyboard test</button><button id="keyReset">Reset</button><button id="layout">Toggle numpad</button><button id="exclude">Exclude absent keys: off</button><span id="keyCount" class="tag">0 tested</span></div><div class="keypad"><div class="keyboard" id="keys"></div></div><p id="keyHint">Click Start to capture keys.</p></section>
<section class="noprint"><h2>4. Screen test</h2><p>Inspect each solid color and gradient for dead pixels, uneven brightness and discoloration. Press Esc to exit.</p><div class="row" id="colors"></div><div id="pixel"><span>Click or press Esc to exit</span></div></section>
<section class="noprint"><h2>5. Peripheral tests</h2><div class="row"><button id="camera">Start webcam</button><button id="camStop">Stop camera</button><button id="mic">Record mic (5s)</button><button id="sound">Test stereo speakers</button></div><video id="cam" autoplay muted playsinline></video><audio id="audio" controls hidden></audio><p id="periph">Camera and microphone require browser permission. Recording stays in this page.</p></section>
<section><h2>6. Guided physical inspection</h2><p>Choose a result for each item after testing. Leave untested items as unknown.</p><div id="manual"></div><label>Inspection notes <textarea id="notes" rows="3" style="width:100%" placeholder="Describe damage or issues"></textarea></label></section>
<section><h2>7. Price &amp; purchase decision</h2><p>Enter comparable local used prices for the same model and configuration. No live market lookup is performed. Use actual sold prices where possible.</p><div class="grid"><label>Seller asking price (₹)<input type="number" min="0" id="ask"></label><label>Comparable market low (₹)<input type="number" min="0" id="low"></label><label>Comparable market high (₹)<input type="number" min="0" id="high"></label><label>Expected repairs (₹)<input type="number" min="0" id="repair" value="0"></label><label>INR per USD (optional)<input type="number" min="1" id="fx" placeholder="Current exchange rate"></label></div><button id="calculate" class="primary">Calculate valuation</button><div id="valuation"></div></section>
<section><h2>8. Final assessment</h2><p>Score is based on available evidence, not a guarantee. Unknown tests reduce confidence; serious faults override the score.</p><button class="primary" id="report">Generate report</button><button id="save">Save HTML report</button><button id="print">Print / PDF</button><div id="result"></div></section>
</main><script>
const TOKEN='__TOKEN__'; const $=id=>document.getElementById(id); let scan=null, timer=null, keyMode=false, exclude=false, num=false, hits=new Set(), omitted=new Set(), repeated=new Set(), manual={}, cameraStream=null, micStream=null, audioUrl=null, lastVal=null;
const items=[['Display: dead pixels / colors',10],['Display: bleeding / flicker',5],['Keyboard physical keys',10],['Touchpad / clicks / scrolling',5],['Hinges / chassis / cracks',10],['Battery swelling / liquid signs',10],['USB-A ports',3],['USB-C / charging ports',3],['HDMI / external display',2],['Wi-Fi',4],['Bluetooth',2],['Webcam',2],['Microphone',2],['Speakers / headphone jack',3],['Charger / cable',4],['Fan noise / heat',5],['Fingerprint / other sensors',2],['Purchase invoice / ownership',5],['BIOS lock / company management cleared',5],['Keyboard backlight',2]];
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
$('manual').innerHTML=items.map(([n],i)=>`<div class="manual"><span>${esc(n)}</span><select data-i="${i}"><option value="unknown">Untested</option><option value="pass">Pass</option><option value="warn">Minor issue</option><option value="fail">Fail</option><option value="na">N/A</option></select></div>`).join('');
$('manual').onchange=e=>{if(e.target.dataset.i!==undefined)manual[e.target.dataset.i]=e.target.value};
const rows=[['Escape','F1','F2','F3','F4','F5','F6','F7','F8','F9','F10','F11','F12','PrintScreen','Delete'],['Backquote','Digit1','Digit2','Digit3','Digit4','Digit5','Digit6','Digit7','Digit8','Digit9','Digit0','Minus','Equal','Backspace'],['Tab','KeyQ','KeyW','KeyE','KeyR','KeyT','KeyY','KeyU','KeyI','KeyO','KeyP','BracketLeft','BracketRight','Backslash'],['CapsLock','KeyA','KeyS','KeyD','KeyF','KeyG','KeyH','KeyJ','KeyK','KeyL','Semicolon','Quote','Enter'],['ShiftLeft','KeyZ','KeyX','KeyC','KeyV','KeyB','KeyN','KeyM','Comma','Period','Slash','ShiftRight'],['ControlLeft','MetaLeft','AltLeft','Space','AltRight','ContextMenu','ControlRight','ArrowLeft','ArrowUp','ArrowDown','ArrowRight']];
const pad=['NumLock','NumpadDivide','NumpadMultiply','NumpadSubtract','Numpad7','Numpad8','Numpad9','NumpadAdd','Numpad4','Numpad5','Numpad6','Numpad1','Numpad2','Numpad3','NumpadEnter','Numpad0','NumpadDecimal'];
function codes(){return rows.flat().concat(num?pad:[])}function label(k){return k.replace('Key','').replace('Digit','').replace('Numpad','N').replace('Arrow','').replace('Left',' L').replace('Right',' R')}
function renderKeys(){let r=rows.concat(num?[pad]:[]);$('keys').innerHTML=r.map(row=>`<div class="keyrow">${row.map(k=>`<div data-key="${k}" class="key ${hits.has(k)?'hit':''} ${omitted.has(k)?'off':''} ${repeated.has(k)?'repeat':''} ${k==='Space'?'space':/Shift|Backspace|Enter|Tab|CapsLock/.test(k)?'wide':''}">${label(k)}</div>`).join('')}</div>`).join('');let a=codes().filter(k=>!omitted.has(k));$('keyCount').textContent=`${a.filter(k=>hits.has(k)).length}/${a.length} keys`;}
$('keys').onclick=e=>{if(exclude&&e.target.dataset.key){let k=e.target.dataset.key;omitted.has(k)?omitted.delete(k):omitted.add(k);renderKeys()}};
$('keyStart').onclick=()=>{keyMode=!keyMode;exclude=false;$('exclude').textContent='Exclude absent keys: off';$('keyStart').textContent=keyMode?'Stop keyboard test':'Start keyboard test';$('keyHint').textContent=keyMode?'Press keys now. Some Fn / system keys cannot be captured.':'Keyboard capture stopped.'};
$('keyReset').onclick=()=>{hits.clear();repeated.clear();omitted.clear();renderKeys()};$('layout').onclick=()=>{num=!num;renderKeys()};$('exclude').onclick=()=>{exclude=!exclude;keyMode=false;$('keyStart').textContent='Start keyboard test';$('exclude').textContent='Exclude absent keys: '+(exclude?'on':'off');$('keyHint').textContent=exclude?'Click keys that do not exist on this keyboard.':'Click Start to capture keys.'};
window.addEventListener('keydown',e=>{if(!keyMode)return;if(e.code==='Escape'&&e.ctrlKey){keyMode=false;$('keyStart').textContent='Start keyboard test';return}e.preventDefault();if(e.repeat){repeated.add(e.code)}else{hits.add(e.code)}renderKeys()});renderKeys();
let colors=['#ff0000','#00ff00','#0000ff','#ffffff','#000000','#808080','linear-gradient(90deg,#000,#fff)'];$('colors').innerHTML=colors.map((c,i)=>`<button data-c="${i}">${['Red','Green','Blue','White','Black','Gray','Gradient'][i]}</button>`).join('');$('colors').onclick=async e=>{if(e.target.dataset.c===undefined)return;let p=$('pixel');p.style.background=colors[+e.target.dataset.c];p.style.display='block';try{await p.requestFullscreen()}catch{}};function closePixel(){ $('pixel').style.display='none';if(document.fullscreenElement)document.exitFullscreen().catch(()=>{}) }$('pixel').onclick=closePixel;document.addEventListener('keydown',e=>{if(e.key==='Escape'&&$('pixel').style.display==='block')closePixel()});document.addEventListener('fullscreenchange',()=>{if(!document.fullscreenElement)$('pixel').style.display='none'});
$('camera').onclick=async()=>{try{if(cameraStream)cameraStream.getTracks().forEach(t=>t.stop());cameraStream=await navigator.mediaDevices.getUserMedia({video:true});$('cam').srcObject=cameraStream;$('periph').textContent='Camera preview active.'}catch(e){$('periph').textContent='Camera unavailable: '+e.message}};$('camStop').onclick=()=>{if(cameraStream)cameraStream.getTracks().forEach(t=>t.stop());$('cam').srcObject=null};
$('mic').onclick=async()=>{try{micStream=await navigator.mediaDevices.getUserMedia({audio:true});let rec=new MediaRecorder(micStream),chunks=[];rec.ondataavailable=e=>chunks.push(e.data);rec.onstop=()=>{micStream.getTracks().forEach(t=>t.stop());if(audioUrl)URL.revokeObjectURL(audioUrl);audioUrl=URL.createObjectURL(new Blob(chunks,{type:rec.mimeType}));$('audio').src=audioUrl;$('audio').hidden=false;$('periph').textContent='Play the recording to verify microphone.'};rec.start();$('periph').textContent='Recording for 5 seconds…';setTimeout(()=>rec.stop(),5000)}catch(e){$('periph').textContent='Microphone unavailable: '+e.message}};
$('sound').onclick=async()=>{try{let ctx=new AudioContext();for(let i=0;i<2;i++){let o=ctx.createOscillator(),g=ctx.createGain(),p=ctx.createStereoPanner();p.pan.value=i?1:-1;g.gain.value=.08;o.frequency.value=i?660:440;o.connect(g).connect(p).connect(ctx.destination);o.start();await new Promise(r=>setTimeout(r,700));o.stop()}await ctx.close();$('periph').textContent='Left then right tone played.'}catch(e){$('periph').textContent=e.message}};
async function api(path,method='GET'){let r=await fetch('/'+TOKEN+'/'+path,{method});if(!r.ok)throw Error('Local scanner error '+r.status);return r.json()}
function showScan(s){scan=s;let progress=s.progress||0;$('progress').style.width=progress+'%';$('scanStatus').textContent=s.state+' '+progress+'%';$('log').innerHTML=(s.log||[]).map(x=>`<div class="muted">${esc(x)}</div>`).join('');if(s.data&&s.data.length)$('hardware').innerHTML=s.data.map(group=>`<details open><summary>${esc(group.name)}</summary><table>${Object.entries(group.values).map(([k,v])=>`<tr><td>${esc(k)}</td><td>${esc(typeof v==='object'?JSON.stringify(v):v)}</td></tr>`).join('')}</table></details>`).join('')}
async function poll(){try{let s=await api('status');showScan(s);if(s.state==='Running')timer=setTimeout(poll,1000);else $('start').disabled=false}catch(e){$('scanStatus').textContent=e.message;$('start').disabled=false}}
$('start').onclick=async()=>{try{$('start').disabled=true;clearTimeout(timer);await api('start','POST');poll()}catch(e){$('scanStatus').textContent=e.message;$('start').disabled=false}};$('retry').onclick=()=>{clearTimeout(timer);poll()};$('stop').onclick=async()=>{if(confirm('Stop the local scanner? This closes the backend.')){try{await api('stop','POST')}catch{}$('scanStatus').textContent='Scanner stopped'}};
function money(n){return '₹'+Math.round(n).toLocaleString('en-IN')}function valuation(){let low=+$('low').value,high=+$('high').value,ask=+$('ask').value,repair=+$('repair').value,fx=+$('fx').value;if(!low||high<low||!$('ask').value||repair<0){$('valuation').textContent='Enter valid comparable prices and asking price.';lastVal=null;return null}let a=Math.max(0,low-repair),b=Math.max(0,high-repair);let verdict=ask>b?'Negotiate':ask<=a?'Within low end':'Within market range';lastVal={a,b,ask,repair,verdict,fx};$('valuation').innerHTML=`<p>Adjusted range: <b>${money(a)} – ${money(b)}</b>${fx>0?' ($'+Math.round(a/fx)+'–$'+Math.round(b/fx)+')':''}</p><p>${esc(verdict)} · Repair allowance ${money(repair)}. This is a rough estimate, not an appraisal.</p>`;return lastVal}
$('calculate').onclick=valuation;
function assessment(){let scores=[],unknown=[],critical=[],sum=0,weight=0,total=0;items.forEach(([n,w],i)=>{let v=manual[i]||'unknown';if(v==='na')return;total+=w;if(v==='unknown'){unknown.push(n);return}let score=v==='pass'?100:v==='warn'?55:0;sum+=w*score;weight+=w;scores.push([n,score]);if(v==='fail'&&[5,17,18].includes(i))critical.push(n)});if(scan?.data){for(let g of scan.data){if(g.name==='Health flags'){for(let [k,v] of Object.entries(g.values))if(String(v).startsWith('FAIL'))critical.push(k)}}}let score=weight?Math.round(sum/weight):null;let coverage=total?Math.round(100*weight/total):0;let k=codes().filter(x=>!omitted.has(x));let kp=k.length?k.filter(x=>hits.has(x)).length/k.length:0;let keyManual=manual[2]||'unknown';if(keyManual==='pass'&&kp<1)unknown.push('Keyboard: not all displayed keys detected; exclude absent keys or verify manually');let verdict=critical.length?'Avoid / investigate critical issues':coverage<80||score===null?'Incomplete inspection':score<60?'High risk':score<80?'Negotiate / inspect': 'Condition looks good';if(keyManual==='pass'&&kp<1&&verdict==='Condition looks good')verdict='Incomplete keyboard verification';if(lastVal&&lastVal.ask>lastVal.b&&verdict==='Condition looks good')verdict='Negotiate';return {score,coverage,critical,unknown,scores,verdict,keyboard:Math.round(kp*100),keyManual}}
function report(){let a=assessment();let v=lastVal;let html=`<h3>${esc(a.verdict)}</h3><p>Manual condition score: <b>${a.score===null?'Not scored':a.score+'/100'}</b> · Coverage: ${a.coverage}% · Keyboard detected: ${a.keyboard}%</p><p>Score covers manual checks only; automatic data and keyboard coverage are shown separately. A pass is not proof of absence of faults.</p><h3>Critical flags</h3><p>${esc(a.critical.join('; ')||'None recorded')}</p><h3>Untested checks</h3><p>${esc(a.unknown.join('; ')||'None')}</p><h3>Manual results</h3><table>${items.map(([n],i)=>`<tr><td>${esc(n)}</td><td>${esc(manual[i]||'unknown')}</td></tr>`).join('')}</table><h3>Notes</h3><p>${esc($('notes').value)}</p><h3>Valuation</h3><p>${v?esc(money(v.a)+' – '+money(v.b)+'; asking '+money(v.ask)+'; '+v.verdict):'Not calculated'}</p><h3>Automatic diagnostics</h3>${scan?.data?.length?scan.data.map(g=>`<h4>${esc(g.name)}</h4><table>${Object.entries(g.values).map(([k,v])=>`<tr><td>${esc(k)}</td><td>${esc(typeof v==='object'?JSON.stringify(v):v)}</td></tr>`).join('')}</table>`).join(''):'No scan results'}<p>Generated ${esc(new Date().toLocaleString())}</p>`;$('result').innerHTML=html;return html}
$('report').onclick=report;$('save').onclick=()=>{let content=report();let blob=new Blob(['<!doctype html><html><head><meta charset="utf-8"><title>Laptop report</title><style>body{font:15px system-ui;max-width:900px;margin:30px auto}td{padding:6px;border-bottom:1px solid #ccc}table{width:100%}</style></head><body><h1>Laptop inspection report</h1>'+content+'</body></html>'],{type:'text/html'});let u=URL.createObjectURL(blob),a=document.createElement('a');a.href=u;a.download='Laptop-Inspection-Report.html';a.click();setTimeout(()=>URL.revokeObjectURL(u),1000)};$('print').onclick=()=>{report();window.print()};poll();
</script></body></html>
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
