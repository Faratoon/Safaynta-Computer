# Safaynta Computer - Web mode (browser UI on localhost)
# Run:  Safaynta-Web.bat   then open http://127.0.0.1:8765
$ErrorActionPreference = 'SilentlyContinue'
. "$PSScriptRoot\Safaynta-Core.ps1"

$port = 8765
$url  = "http://127.0.0.1:$port/"

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($url)
try {
    $listener.Start()
} catch {
    Write-Host ''
    Write-Host 'FIIRO: Server kama bilaaban karo (URL ACL).'
    Write-Host 'Furfur: ku qor terminal-ka (admin):'
    Write-Host "  netsh http add urlacl url=$url user=Everyone"
    Write-Host '  markaas dib u soco Safaynta-Web.bat'
    exit 1
}

Write-Host ''
Write-Host "Safaynta Computer web wuxuu ka shaqeeyaa: $url"
Write-Host 'Si aad u joojiso: ku riix Ctrl+C halkan (ama xir window-ka).'
Start-Process $url

$html = @'
<!doctype html>
<html><head><meta charset="utf-8"><title>Safaynta Computer</title>
<style>
body{font-family:'Segoe UI',sans-serif;background:#0f172a;color:#e2e8f0;margin:0;padding:22px}
h1{color:#38bdf8;margin:0 0 6px 0}
p.sub{color:#94a3b8;margin:0 0 14px 0}
.btn{display:inline-block;margin:6px;padding:12px 16px;border:0;border-radius:8px;
background:#2563eb;color:#fff;cursor:pointer;font-size:15px;font-family:inherit}
.btn:hover{background:#1d4ed8}.btn:disabled{opacity:.5}
pre{background:#1e293b;padding:14px;border-radius:8px;overflow:auto;
max-height:55vh;white-space:pre-wrap;font-size:13px}
</style></head><body>
<h1>SAFAYNTA COMPUTER</h1>
<p class="sub">Hawl yar oo ammaan ah - wax kasta waa lagu qoraa log-ka</p>
<button class="btn" onclick="run('disk')">1. Sawirka Disk-ka</button>
<button class="btn" onclick="run('temp')">2. Nadiifi Temp-kaaga</button>
<button class="btn" onclick="run('winTemp')">3. Nadiifi Windows Temp (admin)</button>
<button class="btn" onclick="run('rb')">4. Nadiifi Recycle Bin</button>
<button class="btn" onclick="run('empty')">5. Raadi Empty Folders</button>
<button class="btn" onclick="run('moveEmpty')">6. Empty -> Empty-Junk</button>
<button class="btn" onclick="run('dups')">7. Raadi Nuqullada</button>
<button class="btn" onclick="run('big')">8. Faylasha >100MB</button>
<button class="btn" onclick="run('fix')">9. Desktop/Documents LOCAL</button>
<pre id="out">Natiijooyinka halkan ka soo bixi doonaan...</pre>
<script>
async function run(a){
 const bs=document.querySelectorAll('.btn'); bs.forEach(b=>b.disabled=true);
 const out=document.getElementById('out');
 try{
  const r=await fetch('/api/run?a='+a); const t=await r.text();
  out.textContent+='\n===== '+a+' =====\n'+t.replace(/^\s+|\s+$/g,'')+'\n';
 }catch(e){ out.textContent+='\nERROR: '+e+'\n'; }
 out.scrollTop=out.scrollHeight; bs.forEach(b=>b.disabled=false);
}
</script></body></html>
'@

while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $req = $ctx.Request
    $res = $ctx.Response
    try {
        if ($req.Url.AbsolutePath -eq '/api/run') {
            $a = $req.QueryString['a']
            $result = switch ($a) {
                'disk'     { Get-DiskInfo }
                'temp'     { Remove-UserTemp }
                'winTemp'  { Remove-WindowsTemp }
                'rb'       { Clear-RB }
                'empty'    { Get-EmptyFolders }
                'moveEmpty'{ Move-EmptyToBackup }
                'dups'     { Get-DupNames }
                'big'      { Get-BigFiles }
                'fix'      { Fix-LocalShellFolders }
                default    { @("Unknown action: $a") }
            }
            $body = ($result -join "`r`n")
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($body)
            $res.ContentType = 'text/plain; charset=utf-8'
        } else {
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($html)
            $res.ContentType = 'text/html; charset=utf-8'
        }
        $res.ContentLength64 = $bytes.Length
        $res.OutputStream.Write($bytes, 0, $bytes.Length)
    } catch { }
    finally { $res.Close() }
}