# 重新生成一份「大字号」的 vlab jar
# 用法（在 vlab2.1.0 目录里）：
#   powershell -ExecutionPolicy Bypass -File 工具-改字号.ps1 -Size 15
#   不传 -Size 就是 15 号（原版是 11 号；副标题自动取 Size-1，原版是 10 号）
param([int]$Size = 15)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$here   = Split-Path -Parent $MyInvocation.MyCommand.Path
$srcJar = Join-Path $here 'vlab.jar'
$dstJar = Join-Path $here ("vlab-{0}.jar" -f $Size)

if (-not (Test-Path $srcJar)) { throw "找不到 $srcJar" }
if ($Size -lt 11 -or $Size -gt 24) { throw "字号请取 11..24（原版 11）" }
$sub = $Size - 1

function Patch([byte[]]$bytes, [int]$from, [int]$to) {
    $out = $bytes.Clone()
    $n = 0
    for ($i = 0; $i -lt $bytes.Length - 3; $i++) {
        if ($bytes[$i] -eq 0x03 -and $bytes[$i+1] -eq 0x10 -and
            $bytes[$i+2] -eq $from -and $bytes[$i+3] -eq 0xB7) {
            $out[$i+2] = [byte]$to
            $n++
        }
    }
    return @{ Bytes = $out; Hits = $n }
}

$zipIn  = [System.IO.Compression.ZipFile]::OpenRead($srcJar)
if (Test-Path $dstJar) { Remove-Item $dstJar -Force }
$zipOut = [System.IO.Compression.ZipFile]::Open($dstJar, [System.IO.Compression.ZipArchiveMode]::Create)

$total = 0
foreach ($e in $zipIn.Entries) {
    if ($e.FullName -match '^META-INF/.*\.(SF|RSA|DSA)$') { continue }
    $ms = New-Object System.IO.MemoryStream
    $s = $e.Open(); $s.CopyTo($ms); $s.Dispose()
    $bytes = $ms.ToArray(); $ms.Dispose()

    if ($e.FullName -match '^irydium/widgets/d/(b|d|f)\.class$') {
        $a = Patch $bytes 11 $Size
        $b = Patch $a.Bytes 10 $sub
        $bytes = $b.Bytes
        $total += $a.Hits + $b.Hits
    }

    $ne = $zipOut.CreateEntry($e.FullName, [System.IO.Compression.CompressionLevel]::Optimal)
    $os = $ne.Open(); $os.Write($bytes, 0, $bytes.Length); $os.Dispose()
}
$zipOut.Dispose(); $zipIn.Dispose()

Write-Host ("已生成 {0}（字号 {1}/{2}，共替换 {3} 处）" -f $dstJar, $Size, $sub, $total) -ForegroundColor Green
Write-Host ("运行： java -jar `"{0}`" -l zh" -f (Split-Path $dstJar -Leaf)) -ForegroundColor Cyan