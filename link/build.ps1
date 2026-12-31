param([string]$Output = "../builds/v0.8.3-local")
$ErrorActionPreference = "Stop"
Push-Location $PSScriptRoot
try {
    $env:CGO_ENABLED = "0"
    $tags = "ts_omit_logtail"
    go test -tags $tags -timeout 90s .
    if ($LASTEXITCODE) { throw "Private transport tests failed" }
    New-Item -ItemType Directory -Path $Output -Force | Out-Null
    go build -trimpath -tags $tags -ldflags="-s -w -H=windowsgui" -o "$Output/ZhichengLink.exe" .
    if ($LASTEXITCODE) { throw "Windows link build failed" }
    $deps = go list -tags $tags -deps -f '{{if .Module}}{{.Module.Dir}}{{end}}' . | Sort-Object -Unique
    if ($LASTEXITCODE) { throw "Cannot enumerate dependencies" }
    $roots = @((go env GOROOT)) + @($deps | Where-Object { $_ -and $_ -ne $PSScriptRoot })
    $notices = foreach ($dir in $roots) {
        $files = Get-ChildItem -LiteralPath $dir -File | Where-Object { $_.Name -match '^(LICENSE|LICENCE|COPYING|NOTICE)([.-].*)?$' }
        foreach ($file in $files) {
            "---- $(Split-Path $dir -Leaf) / $($file.Name) ----"
            Get-Content -LiteralPath $file.FullName -Raw
        }
    }
    $notices | Set-Content -Encoding utf8 "$Output/LICENSE.ZhichengLink.txt"
    Get-Item "$Output/ZhichengLink.exe" | Format-Table Name,Length
} finally {
    Pop-Location
}
