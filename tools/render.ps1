# Renders entry.png (1024x1024): the world's news of Thursday 3 December 2026 in six panels.
# Flat shapes only, drawn with System.Drawing; fonts are the stock Segoe UI family.
# Run from the repository root:  powershell -ExecutionPolicy Bypass -File tools/render.ps1

Add-Type -AssemblyName System.Drawing

$W = 1024
$H = 1024
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'entry.png'

$bmp = New-Object System.Drawing.Bitmap $W, $H, ([System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

function C([string]$hex) { return [System.Drawing.ColorTranslator]::FromHtml($hex) }
function B([string]$hex) { return New-Object System.Drawing.SolidBrush (C $hex) }
function P([string]$hex, [float]$w) {
  $p = New-Object System.Drawing.Pen (C $hex), $w
  $p.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $p.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $p.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  return $p
}
function F([float]$size, [string]$style = 'Regular', [string]$family = 'Segoe UI') {
  return New-Object System.Drawing.Font $family, $size, ([System.Drawing.FontStyle]$style), ([System.Drawing.GraphicsUnit]::Pixel)
}
function Pt([float]$x, [float]$y) { return New-Object System.Drawing.PointF $x, $y }

function RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = 2 * $r
  $path.AddArc($x, $y, $d, $d, 180, 90)
  $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $path.CloseFigure()
  return $path
}
function FillRound([string]$hex, [float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $path = RoundRect $x $y $w $h $r
  $g.FillPath((B $hex), $path)
  $path.Dispose()
}

# Writes text inside a box, wrapping on words; returns the height it took.
function Text([string]$s, $font, [string]$hex, [float]$x, [float]$y, [float]$w, [float]$h, [string]$align = 'Near') {
  $fmt = New-Object System.Drawing.StringFormat
  $fmt.Alignment = [System.Drawing.StringAlignment]$align
  $fmt.Trimming = [System.Drawing.StringTrimming]::Word
  $rect = New-Object System.Drawing.RectangleF $x, $y, $w, $h
  $g.DrawString($s, $font, (B $hex), $rect, $fmt)
  $size = $g.MeasureString($s, $font, [int]$w, $fmt)
  return $size.Height
}

# A five-pointed star centred at (cx, cy).
function Star([string]$hex, [float]$cx, [float]$cy, [float]$r) {
  $pts = @()
  for ($i = 0; $i -lt 10; $i++) {
    $rad = if ($i % 2 -eq 0) { $r } else { $r * 0.42 }
    $a = -[Math]::PI / 2 + $i * [Math]::PI / 5
    $pts += Pt ($cx + $rad * [Math]::Cos($a)) ($cy + $rad * [Math]::Sin($a))
  }
  $g.FillPolygon((B $hex), [System.Drawing.PointF[]]$pts)
}

# A jagged burst (explosion / fire) centred at (cx, cy).
function Burst([string]$hex, [float]$cx, [float]$cy, [float]$r, [int]$n = 9) {
  $pts = @()
  for ($i = 0; $i -lt 2 * $n; $i++) {
    $rad = if ($i % 2 -eq 0) { $r } else { $r * 0.55 }
    $a = -[Math]::PI / 2 + $i * [Math]::PI / $n
    $pts += Pt ($cx + $rad * [Math]::Cos($a)) ($cy + $rad * [Math]::Sin($a))
  }
  $g.FillPolygon((B $hex), [System.Drawing.PointF[]]$pts)
}

# ---------------------------------------------------------------- icons (each fills a 120x120 tile at x, y)

function Icon-KyivMall([float]$x, [float]$y) {
  FillRound '#dfe6ee' $x $y 120 120 14
  # smoke
  $g.FillEllipse((B '#9aa3ad'), $x + 52, $y + 6, 34, 26)
  $g.FillEllipse((B '#b3bbc4'), $x + 70, $y + 2, 30, 22)
  # mall building
  $g.FillRectangle((B '#5d6673'), $x + 14, $y + 50, 92, 58)
  $g.FillRectangle((B '#3f4652'), $x + 10, $y + 44, 100, 10)
  for ($c = 0; $c -lt 4; $c++) { for ($r = 0; $r -lt 2; $r++) {
    $g.FillRectangle((B '#cfe3f5'), $x + 22 + $c * 21, $y + 62 + $r * 18, 13, 11)
  } }
  $g.FillRectangle((B '#2b3038'), $x + 50, $y + 90, 20, 18)
  # fire on the roof
  Burst '#e8431f' ($x + 66) ($y + 38) 24 8
  Burst '#f7b52c' ($x + 66) ($y + 41) 13 7
  # ground
  $g.FillRectangle((B '#8a929c'), $x + 6, $y + 108, 108, 5)
}

function Icon-Chip([float]$x, [float]$y) {
  FillRound '#dceee3' $x $y 120 120 14
  $pin = P '#8c9a91' 5
  for ($i = 0; $i -lt 4; $i++) {
    $o = 34 + $i * 17
    $g.DrawLine($pin, $x + $o, $y + 14, $x + $o, $y + 28)
    $g.DrawLine($pin, $x + $o, $y + 92, $x + $o, $y + 106)
    $g.DrawLine($pin, $x + 14, $y + $o, $x + 28, $y + $o)
    $g.DrawLine($pin, $x + 92, $y + $o, $x + 106, $y + $o)
  }
  FillRound '#1d2a22' ($x + 26) ($y + 26) 68 68 8
  FillRound '#76b900' ($x + 36) ($y + 36) 48 48 5
  Text 'AI' (F 26 'Bold') '#10170f' ($x + 36) ($y + 42) 48 40 'Center' | Out-Null
}

function Icon-ElNino([float]$x, [float]$y) {
  FillRound '#fde6cf' $x $y 120 120 14
  # hot sun
  $g.FillEllipse((B '#f39c12'), $x + 30, $y + 10, 60, 60)
  $g.FillEllipse((B '#e74c3c'), $x + 42, $y + 22, 36, 36)
  # Pacific waves
  $g.FillRectangle((B '#1f6fb2'), $x + 6, $y + 76, 108, 38)
  $wave = P '#ffffff' 4
  for ($k = 0; $k -lt 2; $k++) {
    $yy = $y + 86 + $k * 14
    $pts = @()
    for ($i = 0; $i -le 12; $i++) { $pts += Pt ($x + 10 + $i * 8.3) ($yy + 4 * [Math]::Sin($i * 1.1 + $k)) }
    $g.DrawLines($wave, [System.Drawing.PointF[]]$pts)
  }
  # thermometer
  FillRound '#ffffff' ($x + 94) ($y + 14) 16 52 8
  $g.FillRectangle((B '#d62f2f'), $x + 99, $y + 22, 6, 40)
  $g.FillEllipse((B '#d62f2f'), $x + 92, $y + 56, 20, 20)
}

function Icon-Tanker([float]$x, [float]$y) {
  FillRound '#d9e7f5' $x $y 120 120 14
  # smoke and blast
  $g.FillEllipse((B '#7b8590'), $x + 56, $y + 8, 34, 24)
  Burst '#e8431f' ($x + 72) ($y + 46) 26 9
  Burst '#f7c12c' ($x + 72) ($y + 48) 14 7
  # tanker hull
  $hull = @( (Pt ($x + 8) ($y + 64)), (Pt ($x + 112) ($y + 64)), (Pt ($x + 102) ($y + 86)), (Pt ($x + 16) ($y + 86)) )
  $g.FillPolygon((B '#2a2f38'), [System.Drawing.PointF[]]$hull)
  $g.FillRectangle((B '#b0362c'), $x + 14, $y + 80, 92, 6)
  $g.FillRectangle((B '#f2f2f2'), $x + 16, $y + 48, 20, 16)
  $g.FillRectangle((B '#2a2f38'), $x + 20, $y + 40, 6, 9)
  # sea
  $g.FillRectangle((B '#1f6fb2'), $x + 4, $y + 86, 112, 28)
  $g.DrawLine((P '#ffffff' 3), $x + 14, $y + 98, $x + 44, $y + 98)
  $g.DrawLine((P '#ffffff' 3), $x + 64, $y + 104, $x + 100, $y + 104)
}

function Icon-Flags([float]$x, [float]$y) {
  FillRound '#ebe2f1' $x $y 120 120 14
  $pole = P '#5a5f69' 4
  $g.DrawLine($pole, $x + 18, $y + 18, $x + 18, $y + 110)
  $g.DrawLine($pole, $x + 102, $y + 18, $x + 102, $y + 110)
  # China
  $g.FillRectangle((B '#de2910'), $x + 20, $y + 20, 46, 32)
  Star '#ffde00' ($x + 30) ($y + 30) 7
  Star '#ffde00' ($x + 41) ($y + 24) 2.4
  Star '#ffde00' ($x + 45) ($y + 29) 2.4
  Star '#ffde00' ($x + 45) ($y + 35) 2.4
  Star '#ffde00' ($x + 41) ($y + 40) 2.4
  # North Korea
  $nx = $x + 54; $ny = $y + 58
  $g.FillRectangle((B '#024fa2'), $nx, $ny, 46, 32)
  $g.FillRectangle((B '#ffffff'), $nx, $ny + 5, 46, 22)
  $g.FillRectangle((B '#ed1c27'), $nx, $ny + 7, 46, 18)
  $g.FillEllipse((B '#ffffff'), $nx + 8, $ny + 8, 16, 16)
  Star '#ed1c27' ($nx + 16) ($ny + 16.5) 7
}

function Icon-Trailer([float]$x, [float]$y) {
  FillRound '#f8dbe7' $x $y 120 120 14
  FillRound '#1b1e25' ($x + 10) ($y + 20) 100 70 10
  FillRound '#e0245e' ($x + 40) ($y + 36) 40 38 8
  $tri = @( (Pt ($x + 54) ($y + 45)), (Pt ($x + 54) ($y + 65)), (Pt ($x + 70) ($y + 55)) )
  $g.FillPolygon((B '#ffffff'), [System.Drawing.PointF[]]$tri)
  $g.FillRectangle((B '#3b3f48'), $x + 50, $y + 90, 20, 10)
  $g.FillRectangle((B '#3b3f48'), $x + 36, $y + 100, 48, 6)
  # progress bar
  $g.FillRectangle((B '#5a5f69'), $x + 18, $y + 82, 84, 3)
  $g.FillRectangle((B '#e0245e'), $x + 18, $y + 82, 30, 3)
}

# ---------------------------------------------------------------- page

$dot = [string][char]0x00B7
$ntilde = [string][char]0x00F1

$g.Clear((C '#0f1420'))

# header
Text 'WORLD NEWS IN ONE PICTURE' (F 19 'Bold') '#f5c242' 24 20 980 30 | Out-Null
Text 'Thursday, 3 December 2026' (F 62 'Bold') '#ffffff' 18 44 990 80 | Out-Null
Text "Six of the day's top stories, at a glance" (F 24) '#c3cad6' 26 120 900 34 | Out-Null

$panels = @(
  @{ tag = "UKRAINE  $dot  WAR";      color = '#c0392b'; icon = 'Icon-KyivMall'
     head = 'Russian strike hits Kyiv shopping mall'
     body = '4 killed in the Obolon district on a third straight day of daytime raids' },
  @{ tag = "USA  $dot  TECH";         color = '#1f7a4d'; icon = 'Icon-Chip'
     head = "US Senate grills Nvidia's Jensen Huang"
     body = 'Questioned over AI chips that reached China; says chips are being smuggled' },
  @{ tag = 'CLIMATE';              color = '#d35400'; icon = 'Icon-ElNino'
     head = "El Ni${ntilde}o now strongest on record"
     body = 'UN weather agency WMO: set to last until at least March 2027' },
  @{ tag = "IRAN  $dot  GULF";        color = '#1c6fb8'; icon = 'Icon-Tanker'
     head = 'Iran says tanker hit a mine in Hormuz'
     body = 'Revolutionary Guards say the oil tanker caught fire leaving the strait' },
  @{ tag = "ASIA  $dot  DIPLOMACY";   color = '#7d3c98'; icon = 'Icon-Flags'
     head = 'Kim Jong Un ends state visit to China'
     body = 'First by a North Korean leader since 1982; last stop in Tianjin' },
  @{ tag = "CULTURE  $dot  STREAMING"; color = '#c2185b'; icon = 'Icon-Trailer'
     head = 'IShowSpeed teases return to Asia'
     body = "Trailer 'The Return to Asia' is out; dates and cities not yet announced" }
)

$m = 20; $gap = 14; $top = 164
$pw = ($W - 2 * $m - $gap) / 2
$ph = 262
for ($i = 0; $i -lt $panels.Count; $i++) {
  $p = $panels[$i]
  $col = $i % 2; $row = [Math]::Floor($i / 2)
  $x = $m + $col * ($pw + $gap)
  $y = $top + $row * ($ph + $gap)
  FillRound '#f6f3ec' $x $y $pw $ph 12
  # tag bar
  $bar = RoundRect $x $y $pw 36 12
  $g.FillPath((B $p.color), $bar)
  $g.FillRectangle((B $p.color), $x, $y + 20, $pw, 16)
  Text $p.tag (F 17 'Bold') '#ffffff' ($x + 14) ($y + 7) ($pw - 28) 26 | Out-Null
  # headline
  Text $p.head (F 31 'Bold') '#14171f' ($x + 14) ($y + 44) ($pw - 24) 84 | Out-Null
  # picture and detail
  & $p.icon ($x + 14) ($y + 134)
  Text $p.body (F 21) '#323743' ($x + 148) ($y + 136) ($pw - 160) 120 | Out-Null
}

# footer
Text "Sources: Reuters $dot AP $dot NPR $dot WMO $dot UPI $dot Rolling Out" (F 15) '#8d96a6' 24 996 700 24 | Out-Null
Text 'Events of Thu 3 Dec 2026' (F 15 'Bold') '#8d96a6' 600 996 404 24 'Far' | Out-Null

$g.Dispose()
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output ("wrote entry.png, {0} bytes" -f (Get-Item $out).Length)
