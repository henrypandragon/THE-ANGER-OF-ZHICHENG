#requires -Version 7.2
param([string]$Output = "$PSScriptRoot/../builds/v0.8.3-local")
$ErrorActionPreference = 'Stop'
$src = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'online083.md') -Raw -Encoding utf8
$html = (ConvertFrom-Markdown -InputObject $src).Html
$headings = [regex]::Matches($html, '<h2 id="([^"]+)">(\d+)　([^<]+)</h2>')
$labels = '注册 GitHub','登录游戏','共享设备','开房对战','退出账号','常见问题'
if ($headings.Count -ne $labels.Length) { throw 'Guide sections and navigation differ' }
$nav = for ($i=0; $i -lt $headings.Count; $i++) {
    $h = $headings[$i].Groups
    '<a href="#{0}"><span>{1}</span>{2}</a>' -f $h[1].Value,$h[2].Value,$labels[$i]
}
$html = $html -replace '<h1.*?</h1>', ''
$html = $html -replace '<h2 id="([^"]+)">(\d+)　([^<]+)</h2>', '<h2 id="$1"><span>$2</span>$3</h2>'
$html = $html -replace '<a href="https://','<a target="_blank" rel="noopener noreferrer" href="https://'
$html = [regex]::Replace($html,'<p><img src="(screens/\w+\.png)" alt="([^"]+)" /></p>', {
    param($m)
    $bytes = [IO.File]::ReadAllBytes((Join-Path $PSScriptRoot $m.Groups[1].Value))
    $caption = $m.Groups[2].Value
    '<figure><img width="960" height="540" loading="lazy" src="data:image/png;base64,{0}" alt="{1}"><figcaption>{1}</figcaption></figure>' -f [Convert]::ToBase64String($bytes),$caption
})
if ([regex]::Matches($html,'<figure>').Count -ne 3) {throw 'Expected three game screenshots'}
$document = @"
<!doctype html>
<html lang="zh-CN"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="referrer" content="no-referrer">
<title>好友联机指南 · The ANGER OF ZHICHENG 0.8.3</title>
<style>
*{box-sizing:border-box}
html{scroll-padding-top:30px}
body{margin:0;background:#f6f3eb;color:#1c2b37;font:17px/1.85 "Microsoft YaHei",system-ui,sans-serif;overflow-wrap:anywhere}
header,footer{background:#0d1b28;color:#fff4de}
header{border-top:5px solid #ae2916;position:relative;overflow:hidden}
.wrap{width:min(1140px,92%);margin:auto}
header .wrap{position:relative;padding:44px 0}
header .wrap:after{content:"";width:300px;height:300px;border-radius:50%;position:absolute;right:4%;bottom:-91px;background:repeating-linear-gradient(174deg,#b83119 0 11px,#bb3419 12px 14px);box-shadow:0 0 0 15px #0d1b28,0 0 0 16px #b98d52}
header span,header p,header h1{position:relative;z-index:1}
header span{font:bold 14px Georgia,serif;letter-spacing:.17em;color:#f4bf77}
h1,h2,h3{font-family:"Noto Serif SC","Songti SC","SimSun",serif;line-height:1.4}
h1{font-size:clamp(32px,5vw,56px);margin:10px 0}
header p{margin:0;font-size:16px}
.grid{display:grid;grid-template-columns:210px minmax(0,1fr);gap:56px;align-items:start;margin:36px auto 72px}
nav{position:sticky;top:24px;border-top:3px solid #a92f17}
nav a,nav b{display:block;padding:10px 8px;border-bottom:1px solid #d5cabb;text-decoration:none;color:#253544;font-size:16px}
nav b{font-size:13px;letter-spacing:.12em}
nav span{font:italic 16px Georgia;color:#a22a18;margin-right:14px}
a{color:#833219;text-underline-offset:4px}
a:hover,a:focus-visible{background:#f2deb6;color:#5d210d}
main>p:first-child{margin-top:0}
main{min-width:0;max-width:840px}
strong{color:#872b19}
h2{margin:2em 0 .72em;padding-top:20px;border-top:1px solid #b8986f;font-size:clamp(24px,3vw,32px)}
h2 span{color:#a92f17;font:italic 1.1em Georgia,serif;display:inline-block;margin-right:16px}
h3{font-size:22px;margin:1.7em 0 .45em}
ol,ul{padding-left:1.65em}li{margin:.65em 0;padding-left:.3em}li::marker{font-weight:bold;color:#a92f17}
code{font: .92em Consolas,monospace;background:#e9e3d6;padding:2px 5px}
blockquote{margin:24px 0;padding:12px 21px;border-left:4px solid #b5331c;background:#ece4d5}
blockquote p{margin:0}
figure{margin:26px 0;background:#122333;color:#f6e5c8}
img{display:block;width:100%;height:auto}
figcaption{font-size:15px;padding:10px 18px}
footer .wrap{padding:24px 0;font-size:14px}footer a{color:#f5bf76;float:right}
@media(max-width:850px){.grid{display:block;margin-top:20px}nav{position:static;display:grid;grid-template-columns:1fr 1fr;margin-bottom:28px}nav b{display:none}nav a{font-size:15px}header .wrap:after{width:91px;height:91px;right:-26px;bottom:-46px}header .wrap{padding:25px 0}header p{max-width:80%}body{font-size:16px}.wrap{width:90%}}
@media print{body{background:white;font-size:11pt}header,footer{background:white;color:#1b2630}header span{color:#333}nav,header .wrap:after,footer a{display:none}.grid{display:block;margin-top:0}.wrap{width:100%}h1{font-size:26pt}header .wrap{padding:12px 0}h2,h3{break-after:avoid}figure,li{break-inside:avoid}figure{background:white;color:black}figure img{max-width:145mm;margin:auto}a{color:inherit}}
</style></head>
<body id="top">
<header><div class="wrap"><span>The ANGER OF ZHICHENG　 /　 0.8.3</span><h1>好友联机指南</h1><p>Windows 双人对战　 ·　 QQ 邮箱 → GitHub → Tailscale 好友房</p></div></header>
<div class="wrap grid">
<nav aria-label="指南目录"><b>操作步骤</b>$($nav -join '')</nav>
<main>$html</main></div>
<footer><div class="wrap"><a href="#top">回到顶部 ↑</a>第七码头　 /　 WINDOWS　 0.8.3</div></footer>
</body></html>
"@
$plain = $src -replace '(?m)^!\[[^\]]*\]\(screens/[^)]+\)\s*', ''
$plain = $plain -replace '\[([^\]]+)\]\((https://[^)]+)\)', '$1（$2）'
$plain = $plain -replace '(?m)^#{1,3} +|^> |\*\*|`',''
$plain = $plain -replace '(\r?\n){3,}', "`n`n"
New-Item -ItemType Directory -Force -Path $Output | Out-Null
$document | Set-Content -LiteralPath (Join-Path $Output 'Online-Guide.html') -Encoding utf8
("图文版请双击同目录的 Online-Guide.html，浏览器可离线阅读。`n`n"+$plain.Trim()) -replace '\r?\n',"`r`n" | Set-Content -LiteralPath (Join-Path $Output 'Online-Guide.txt') -Encoding utf8BOM
