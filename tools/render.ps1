# Renders entry.png (1024x1024): an illustrated world front page for Thursday 3 December 2026.
# Every story was dated 3 December 2026 against at least one named outlet; stories from other days are
# listed in the "not 3 December" strip instead. Flat shapes only, drawn with System.Drawing;
# fonts are stock Windows fonts (Georgia, Segoe UI).
# Run from the repository root:  powershell -ExecutionPolicy Bypass -File tools/render.ps1

Add-Type -AssemblyName System.Drawing

$W = 1024
$H = 1024
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'entry.png'

$bmp = New-Object System.Drawing.Bitmap $W, $H, ([System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

# ---------------------------------------------------------------- helpers

function C([string]$hex) { return [System.Drawing.ColorTranslator]::FromHtml($hex) }
function B([string]$hex) { return New-Object System.Drawing.SolidBrush (C $hex) }
function P([string]$hex, [float]$w) {
  $p = New-Object System.Drawing.Pen (C $hex), $w
  $p.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $p.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $p.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
  return $p
}
function DashP([string]$hex, [float]$w) {
  $p = P $hex $w
  $p.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
  return $p
}
function F([float]$size, [string]$style = 'Regular', [string]$family = 'Segoe UI') {
  return New-Object System.Drawing.Font $family, $size, ([System.Drawing.FontStyle]$style), ([System.Drawing.GraphicsUnit]::Pixel)
}
function Pt([float]$x, [float]$y) { return New-Object System.Drawing.PointF $x, $y }
function Poly([string]$hex, [float[]]$xy) {
  $pts = @()
  for ($i = 0; $i -lt $xy.Count; $i += 2) { $pts += Pt $xy[$i] $xy[$i + 1] }
  $g.FillPolygon((B $hex), [System.Drawing.PointF[]]$pts)
}
function Rect([string]$hex, [float]$x, [float]$y, [float]$w, [float]$h) { $g.FillRectangle((B $hex), $x, $y, $w, $h) }
function Oval([string]$hex, [float]$x, [float]$y, [float]$w, [float]$h) { $g.FillEllipse((B $hex), $x, $y, $w, $h) }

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

# Writes text inside a box, wrapping on words and stopping at the box's last whole line.
function Text([string]$s, $font, [string]$hex, [float]$x, [float]$y, [float]$w, [float]$h, [string]$align = 'Near') {
  $fmt = New-Object System.Drawing.StringFormat
  $fmt.Alignment = [System.Drawing.StringAlignment]$align
  $fmt.Trimming = [System.Drawing.StringTrimming]::EllipsisWord
  $fmt.FormatFlags = [System.Drawing.StringFormatFlags]::LineLimit
  $rect = New-Object System.Drawing.RectangleF $x, $y, $w, $h
  $g.DrawString($s, $font, (B $hex), $rect, $fmt)
}

$typo = [System.Drawing.StringFormat]::GenericTypographic.Clone()
$typo.FormatFlags = $typo.FormatFlags -bor [System.Drawing.StringFormatFlags]::MeasureTrailingSpaces
function TextWidth([string]$s, $font) { return $g.MeasureString($s, $font, 4000, $typo).Width }
# Draws a run of (text, font, colour) pieces on one line from x; returns the x after the last piece.
function Run([float]$x, [float]$y, [object[]]$pieces) {
  for ($i = 0; $i -lt $pieces.Count; $i += 3) {
    $s = $pieces[$i]; $f = $pieces[$i + 1]; $c = $pieces[$i + 2]
    $g.DrawString($s, $f, (B $c), $x, $y, $typo)
    $x += (TextWidth $s $f)
  }
  return $x
}

function Star([string]$hex, [float]$cx, [float]$cy, [float]$r) {
  $pts = @()
  for ($i = 0; $i -lt 10; $i++) {
    $rad = if ($i % 2 -eq 0) { $r } else { $r * 0.42 }
    $a = -[Math]::PI / 2 + $i * [Math]::PI / 5
    $pts += Pt ($cx + $rad * [Math]::Cos($a)) ($cy + $rad * [Math]::Sin($a))
  }
  $g.FillPolygon((B $hex), [System.Drawing.PointF[]]$pts)
}
function Burst([string]$hex, [float]$cx, [float]$cy, [float]$r, [int]$n = 9) {
  $pts = @()
  for ($i = 0; $i -lt 2 * $n; $i++) {
    $rad = if ($i % 2 -eq 0) { $r } else { $r * 0.55 }
    $a = -[Math]::PI / 2 + $i * [Math]::PI / $n
    $pts += Pt ($cx + $rad * [Math]::Cos($a)) ($cy + $rad * [Math]::Sin($a))
  }
  $g.FillPolygon((B $hex), [System.Drawing.PointF[]]$pts)
}
function FlagH([float]$x, [float]$y, [float]$w, [float]$h, [string[]]$cols) {
  $n = $cols.Count
  for ($i = 0; $i -lt $n; $i++) { Rect $cols[$i] $x ($y + $i * $h / $n) $w ($h / $n + 0.5) }
}
function FlagV([float]$x, [float]$y, [float]$w, [float]$h, [string[]]$cols) {
  $n = $cols.Count
  for ($i = 0; $i -lt $n; $i++) { Rect $cols[$i] ($x + $i * $w / $n) $y ($w / $n + 0.5) $h }
}
function Pole([float]$x, [float]$y1, [float]$y2) { $g.DrawLine((P '#4b5160' 1.6), $x, $y1, $x, $y2) }

# ---------------------------------------------------------------- scenes
# Each scene is drawn in a 200 x 60 design box, scaled to the card's width and clipped to its picture area.

function Scene([string]$name, [float]$x, [float]$y, [float]$w, [float]$h) {
  $state = $g.Save()
  $clip = RoundRect $x $y $w ($h + 12) 8
  $g.SetClip($clip)
  $g.SetClip((New-Object System.Drawing.RectangleF $x, $y, $w, $h), [System.Drawing.Drawing2D.CombineMode]::Intersect)
  $g.TranslateTransform($x, $y)
  $s = $w / 200
  $g.ScaleTransform($s, $s)
  & "Scene-$name"
  $g.Restore($state)
}

function Scene-Kyiv {
  Rect '#c6d3e1' 0 0 200 70
  Oval '#8d96a1' 108 2 40 22; Oval '#a7afb9' 128 -2 34 20; Oval '#7d8691' 96 10 26 16
  Rect '#9aa6b4' 6 26 22 34; Rect '#a9b4c1' 30 18 18 42; Rect '#93a0ae' 160 22 20 38; Rect '#a9b4c1' 182 30 16 30
  Rect '#4f5866' 56 30 92 30; Rect '#38404c' 52 25 100 7
  for ($c = 0; $c -lt 6; $c++) { Rect '#cfe3f5' (62 + $c * 14) 38 9 7; Rect '#cfe3f5' (62 + $c * 14) 49 9 7 }
  Rect '#d9b13b' 86 26 32 5
  Burst '#e8431f' 122 22 15 8; Burst '#f7b52c' 122 24 8 7
  Rect '#6d7480' 0 58 200 4
}

function Scene-Climate {
  Rect '#fde6cf' 0 0 200 70
  $cols = @('#f6d365','#f6c453','#f5b041','#f39c3d','#ef8a35','#ea7330','#e55a2b','#dd4127','#d42d25','#c41e24')
  for ($i = 0; $i -lt 10; $i++) {
    $hh = 8 + $i * 4.4
    Rect $cols[$i] (14 + $i * 15) (58 - $hh) 11 $hh
  }
  $g.DrawLine((DashP '#7a1f1f' 1.4), 8, 15, 162, 15)
  Text "2${deg}C line" (F 8 'Bold') '#7a1f1f' 22 4 60 12 | Out-Null
  FillRound '#ffffff' 176 6 12 40 6
  Rect '#d62f2f' 180 12 4 32
  Oval '#d62f2f' 173 40 18 18
}

function Scene-Houthi {
  Rect '#f2e2c2' 0 0 200 70
  Rect '#2f7bbf' 120 40 80 30
  Rect '#e2c58f' 0 40 124 30
  Rect '#cdb07a' 20 30 34 12; Rect '#bfa16b' 26 24 10 8
  $g.DrawArc((DashP '#6b5a3c' 1.4), -20, 6, 160, 70, 200, 95)
  Poly '#5b616c' @(150,42, 190,42, 186,50, 154,50)
  Rect '#7a808b' 160 35 14 7; Rect '#5b616c' 166 30 3 6
  Burst '#e8431f' 112 36 13 9; Burst '#f7c12c' 112 37 7 7
  Oval '#8f8578' 100 8 26 14
}

function Scene-Train {
  Rect '#dbe7f1' 0 0 200 70
  Poly '#a9c79a' @(0,46, 40,28, 80,44, 120,24, 170,44, 200,34, 200,60, 0,60)
  Rect '#6b5b4b' 0 52 200 3
  for ($i = 0; $i -lt 20; $i++) { Rect '#7d6c5a' ($i * 10) 55 5 3 }
  Rect '#1f4d3a' 30 34 40 17; Rect '#1f4d3a' 74 34 40 17; FillRound '#1f4d3a' 118 30 40 21 6
  Rect '#e8c547' 30 44 128 2
  for ($i = 0; $i -lt 6; $i++) { Rect '#cfe3f5' (36 + $i * 20) 37 9 5 }
  Pole 176 14 52
  FlagH 177 14 20 13 @('#de2910'); Star '#ffde00' 181 18 3
  Pole 168 22 52
  FlagH 169 22 16 11 @('#024fa2','#ffffff','#ed1c27','#ed1c27','#ffffff','#024fa2')
}

function Scene-India {
  Rect '#fbe9d0' 0 0 200 70
  for ($ring = 0; $ring -lt 4; $ring++) {
    $r = 14 + $ring * 7
    $n = 8 + $ring * 4
    for ($k = 0; $k -le $n; $k++) {
      $a = [Math]::PI + $k * [Math]::PI / $n
      $col = if ($k % 3 -eq 0) { '#138808' } elseif ($k % 3 -eq 1) { '#ff9933' } else { '#2c3e8f' }
      Oval $col (100 + $r * [Math]::Cos($a) - 2.2) (52 + $r * [Math]::Sin($a) - 2.2) 4.4 4.4
    }
  }
  Rect '#c9a46b' 70 52 60 6
  Text ('550 ' + [char]0x2192 + ' 850') (F 11 'Bold' 'Georgia') '#7a3a12' 124 6 76 16 | Out-Null
  Text 'seats' (F 8) '#7a3a12' 124 20 76 12 | Out-Null
}

function Scene-Nvidia {
  Rect '#e2eee5' 0 0 200 70
  Rect '#f4f4f0' 22 34 62 22; Rect '#e3e3dc' 18 52 70 6
  for ($i = 0; $i -lt 6; $i++) { Rect '#cfcfc6' (26 + $i * 10) 36 4 16 }
  Oval '#f4f4f0' 38 14 30 26; Rect '#f4f4f0' 51 6 4 10; Rect '#cfcfc6' 36 30 34 5
  $pin = P '#8c9a91' 2.4
  for ($i = 0; $i -lt 4; $i++) {
    $o = 120 + $i * 9
    $g.DrawLine($pin, $o, 4, $o, 12); $g.DrawLine($pin, $o, 50, $o, 58)
  }
  FillRound '#1d2a22' 112 10 42 42 4
  FillRound '#76b900' 120 18 26 26 3
  Text 'AI' (F 11 'Bold') '#10170f' 120 23 26 16 'Center' | Out-Null
  $g.DrawLine((DashP '#7a8a80' 1.2), 88, 32, 110, 32)
}

function Scene-Clipper {
  Rect '#0e1530' 0 0 200 70
  foreach ($s in @(@(12,8),@(40,18),@(70,6),@(95,26),@(150,10),@(176,22),@(190,6),@(60,30),@(128,4))) { Oval '#dfe6f5' $s[0] $s[1] 1.6 1.6 }
  Oval '#2f6fb7' -40 30 120 120
  Poly '#58a55c' @(0,44, 14,36, 30,40, 40,52, 26,60, 4,60)
  Oval '#f2f6fb' 4 34 20 6
  $g.DrawArc((DashP '#9fb2d6' 1.2), 30, -30, 200, 110, 100, 80)
  Rect '#c9a227' 120 24 18 10
  Rect '#3b5aa6' 82 26 36 6; Rect '#3b5aa6' 140 26 36 6
  $g.DrawLine((P '#c7ccd6' 1), 129, 24, 129, 12)
  Oval '#ffffff' 125 8 8 6
}

function Scene-Nepal {
  Rect '#dce6f0' 0 0 200 70
  Poly '#8597ab' @(0,48, 30,16, 52,36, 80,8, 112,40, 140,14, 172,38, 200,22, 200,60, 0,60)
  Poly '#ffffff' @(24,23, 30,16, 36,22); Poly '#ffffff' @(73,15, 80,8, 87,15); Poly '#ffffff' @(134,20, 140,14, 147,20)
  Poly '#4f86c6' @(0,52, 60,46, 120,52, 200,46, 200,60, 0,60)
  for ($i = 0; $i -lt 7; $i++) {
    $cx = 40 + $i * 20
    Rect '#efe3c8' ($cx - 3) 46 6 10
    Oval '#f7b52c' ($cx - 2.5) 39 5 8
  }
}

function Scene-Haiti {
  Rect '#d6ebf2' 0 0 200 70
  Rect '#2f7bbf' 0 44 200 26
  Rect '#8b8f98' 18 22 56 24; Rect '#6e737d' 28 6 8 18; Rect '#6e737d' 44 10 8 14
  Oval '#c3c7ce' 30 -2 12 9; Oval '#c3c7ce' 46 2 10 8
  Rect '#5b616c' 26 30 40 4
  Poly '#f2f2f2' @(110,46, 160,46, 154,54, 116,54); Rect '#f2f2f2' 124 38 18 8; Rect '#e04a2b' 116 50 38 2
  Pole 180 10 46
  FlagH 181 10 18 12 @('#00209f','#d21034')
  Text '2 sites' (F 8 'Bold') '#163b5c' 84 4 60 12 | Out-Null
}

function Scene-Denmark {
  Rect '#e6edf7' 0 0 200 70
  Pole 30 8 56
  Rect '#c8102e' 31 8 36 24; Rect '#ffffff' 31 18 36 4; Rect '#ffffff' 43 8 4 24
  Pole 170 8 56
  FlagV 133 8 36 24 @('#0055a4','#ffffff','#ef4135')
  Poly '#2c3e60' @(86,8, 114,8, 114,30, 100,48, 86,30)
  Oval '#f7c12c' 96 20 8 8
  $ring = P '#f7c12c' 1.4
  $g.DrawEllipse($ring, 89, 21, 22, 6)
  $state = $g.Save(); $g.TranslateTransform(100, 24); $g.RotateTransform(60); $g.DrawEllipse($ring, -11, -3, 22, 6); $g.RotateTransform(60); $g.DrawEllipse($ring, -11, -3, 22, 6); $g.Restore($state)
}

function Scene-Ethiopia {
  Rect '#f3ead6' 0 0 200 70
  Poly '#d9cdb2' @(40,20, 100,6, 160,20)
  Rect '#e9e0c9' 44 20 112 32
  for ($i = 0; $i -lt 7; $i++) { Rect '#cfc3a6' (52 + $i * 15) 24 6 26 }
  Rect '#bfb193' 38 52 124 6
  Pole 178 8 56
  FlagH 179 8 20 15 @('#078930','#fcdd09','#da121a')
  Oval '#0f47af' 185 12 7 7
}

function Scene-Venezuela {
  Rect '#e3eef8' 0 0 200 70
  $g.DrawArc((DashP '#5f7690' 1.3), 10, 14, 170, 70, 190, 160)
  Poly '#4c5a6e' @(96,22, 126,20, 130,22, 126,24, 96,24)
  Poly '#4c5a6e' @(108,22, 114,12, 118,12, 116,22)
  Poly '#4c5a6e' @(108,23, 116,32, 120,32, 116,23)
  Text 'Madrid' (F 8 'Bold') '#33465c' 4 44 60 12 | Out-Null
  Text 'Caracas' (F 8 'Bold') '#33465c' 140 44 56 12 'Far' | Out-Null
  FlagH 168 6 26 16 @('#ffcc00','#00247d','#cf142b')
  for ($k = 0; $k -lt 8; $k++) { Oval '#ffffff' (172 + $k * 2.4) (12.5 - [Math]::Sin($k * 0.45) * 1.6) 1.3 1.3 }
}

# A Regency country house beside a screen with a play button: a period drama arriving on streaming.
function Scene-Austen {
  Rect '#f6e4ea' 0 0 200 70
  Oval '#f3c9d4' 8 30 60 40; Oval '#f3c9d4' 150 34 70 40
  Rect '#b9cba2' 0 52 200 18
  # the house: wings, a centre block with a pediment, columns and windows
  Rect '#e3d3bb' 28 30 74 23
  Rect '#d6c3a6' 52 24 26 29
  Poly '#bfa988' @(49,24, 65,13, 81,24)
  Rect '#8c7a62' 26 28 78 3
  for ($i = 0; $i -lt 4; $i++) { Rect '#f7efe2' (54 + $i * 6.4) 27 2.4 26 }
  foreach ($wx in @(32, 41, 84, 93)) { Rect '#7d8fa3' $wx 35 5 7; Rect '#7d8fa3' $wx 45 5 6 }
  Rect '#6e5a44' 62 43 6 10
  # the screen
  Rect '#3b3f48' 143 40 8 5; Rect '#3b3f48' 134 45 26 2.5
  Rect '#1b1e25' 116 6 62 35
  Rect '#2b303b' 119 9 56 29
  Oval '#c2255c' 136 13 22 22
  Poly '#ffffff' @(143.5,18, 143.5,30, 153,24)
}

# ---------------------------------------------------------------- content

$dot = [string][char]0x00B7
$deg = [string][char]0x00B0
$arrow = [string][char]0x2192
$dash = [string][char]0x2014

$status = @{
  'CONFIRMED' = '#1e7a46'; 'REPORTED' = '#2f5f9e'; 'OFFICIAL' = '#6b3fa0'; 'SCHEDULED' = '#b5651d'
}

$top = @(
  @{ n = 1; scene = 'Kyiv'; tag = "UKRAINE $dot WAR"; color = '#b3261e'; badge = '4 KILLED'
     head = 'Russian missile hits Kyiv shopping centre'
     body = '4 dead, 26 hurt in Obolon on a third straight day of daytime raids. Kyiv says Wednesday''s strikes killed 24, at least 33 in three days.'
     src = "AP $dot ABC NEWS"; st = 'CONFIRMED' },
  @{ n = 2; scene = 'Climate'; tag = "WORLD $dot CLIMATE"; color = '#c0581a'; badge = "+2.05${deg}C"
     head = "November is first month above 2${deg}C"
     body = "Preliminary Copernicus data: 2.05${deg}C above 1850$([char]0x2013)1900; 28 Nov set a daily record, +2.30${deg}C. One month is not a Paris breach."
     src = "COPERNICUS $dot AFP"; st = 'OFFICIAL' },
  @{ n = 3; scene = 'Houthi'; tag = "MIDDLE EAST $dot WAR"; color = '#8a5a14'; badge = '4 OFFICERS'
     head = 'Houthi strike kills Syrian navy chief in Saudi base'
     body = 'Four senior Syrian officers dead, 7 hurt: first official word of Syrian troops in Saudi Arabia. Missile debris injures 4 in Riyadh.'
     src = "AP $dot REUTERS $dot AFP"; st = 'CONFIRMED' }
)

$small = @(
  @{ n = 4; scene = 'Train'; tag = "ASIA $dot DIPLOMACY"; color = '#1f5e4a'; badge = 'SINCE 1982'
     head = 'Kim Jong Un leaves China by train'; body = 'Ends first state visit by a North Korean leader since 1982; departs Tianjin.'
     src = "KCNA $dot REUTERS"; st = 'CONFIRMED' },
  @{ n = 5; scene = 'India'; tag = "INDIA $dot POLITICS"; color = '#b4621a'; badge = '850 SEATS'
     head = 'Upper house votes to enlarge Lok Sabha'; body = "Bill takes lower house from 550 to 850 seats; goes to state legislatures."
     src = "AP $dot REUTERS"; st = 'CONFIRMED' },
  @{ n = 6; scene = 'Nvidia'; tag = "US $dot TECH"; color = '#2b7a3d'; badge = '10:00 ET'
     head = "Nvidia's Huang before Senate on chips"; body = 'Banking Committee hearing on AI chips diverted to China; says Nvidia broke no laws.'
     src = "NPR $dot THE WRAP"; st = 'SCHEDULED' },
  @{ n = 7; scene = 'Clipper'; tag = "SPACE $dot SCIENCE"; color = '#27407a'; badge = '20:14 UTC'
     head = 'Europa Clipper swings past Earth'; body = 'About 3,200 km over the Atlantic west of Africa; gravity boost toward Jupiter.'
     src = 'NASA'; st = 'SCHEDULED' },
  @{ n = 8; scene = 'Nepal'; tag = "NEPAL $dot DISASTER"; color = '#3d5f86'; badge = '3,915'
     head = 'Nepal declares flood missing dead'; body = '3,292 Nepalis and 623 foreigners lost in August floods; families can claim aid.'
     src = 'ITV'; st = 'OFFICIAL' },
  @{ n = 9; scene = 'Haiti'; tag = "HAITI $dot SECURITY"; color = '#1d4f8f'; badge = 'CARREFOUR'
     head = 'Troops help retake Haiti power plant'; body = 'Police and Salvadoran soldiers seize plant and coast guard base from gangs.'
     src = "UPI $dot MIAMI HERALD"; st = 'CONFIRMED' },
  @{ n = 10; scene = 'Denmark'; tag = "EUROPE $dot DEFENCE"; color = '#2c3e60'; badge = 'NUCLEAR'
     head = "Denmark joins France's nuclear shield"; body = 'Agreement keeps French forces independent and Danish nuclear policy intact.'
     src = 'REUTERS'; st = 'REPORTED' },
  @{ n = 11; scene = 'Ethiopia'; tag = "AFRICA $dot POLITICS"; color = '#2f7d3a'; badge = 'APR 2027'
     head = 'Ethiopia votes to switch to presidency'; body = 'Parliament backs amendments; PM Abiy Ahmed plans to become president.'
     src = 'REUTERS'; st = 'REPORTED' },
  @{ n = 12; scene = 'Venezuela'; tag = "AMERICAS $dot POLITICS"; color = '#a3263a'; badge = 'EXILE'
     head = "Venezuela's Gonz$([char]0x00E1)lez says he is going home"; body = 'Opposition leader and disputed president announces return from Spain.'
     src = 'STRAITS TIMES'; st = 'REPORTED' },
  @{ n = 13; scene = 'Austen'; tag = "ENTERTAINMENT $dot TV"; color = '#b0306a'; badge = '6 EPISODES'
     head = 'Netflix premieres Pride and Prejudice'; body = 'Emma Corrin and Jack Lowden lead the six-part Austen series, out worldwide.'
     src = "VARIETY $dot TVLINE"; st = 'CONFIRMED' }
)

$also = @(
  @(14, 'RIYADH', 'Intercepted Houthi missile; debris hurts 4', 'AFP'),
  @(15, 'UKRAINE', 'Wednesday''s nationwide toll raised to 24', 'AP'),
  @(16, 'MEXICO', '4 State of Mexico mayors held in graft sweep', 'BLOOMBERG'),
  @(17, 'SERBIA', '2 Russians held in crypto laundering raid', 'AP'),
  @(18, 'FRANCE', "MPs back review of Haiti's 1825 debt, 134$([char]0x2013)0", 'HAITIAN TIMES'),
  @(19, 'CLIMATE', "28 Nov hottest daily anomaly: +2.30${deg}C", 'COPERNICUS'),
  @(20, 'STREAMING', "IShowSpeed posts 'The Return to Asia' trailer", 'ROLLING OUT'),
  @(21, 'IRAN', "Guards say oil tanker hit a sea mine in Hormuz", 'REUTERS')
)

$pins = @(
  @(1, 30.5, 50.4), @(3, 46.7, 24.7), @(4, 117.2, 39.1), @(5, 77.2, 28.6), @(6, -77.0, 38.9),
  @(7, -25.0, 10.0), @(8, 85.3, 27.7), @(9, -72.3, 18.5), @(10, 12.6, 55.7), @(11, 38.7, 9.0),
  @(12, -66.9, 10.5)
)

# ---------------------------------------------------------------- page

$ink = '#16181d'; $muted = '#5d6370'; $paper = '#f3efe6'; $card = '#fffdf8'; $navy = '#141c2e'
$g.Clear((C $paper))

# header
Rect $navy 0 0 $W 112
Text 'WORLD NEWS IN ONE PICTURE' (F 13 'Bold') '#f5c242' 14 10 400 18 | Out-Null
Text "21 STORIES $dot 20 COUNTRIES $dot EVERY STORY SOURCED AND DATED 3 DEC" (F 11 'Bold') '#9fb0cc' 500 12 512 16 'Far' | Out-Null
Text 'Thursday 3 December 2026' (F 50 'Bold' 'Georgia') '#ffffff' 10 26 1000 60 | Out-Null
Text "Missile kills 4 at Kyiv mall $dot November tops 2${deg}C $dot Houthis kill Syrian officers in Saudi Arabia $dot Kim leaves China $dot India backs an 850-seat house" (F 13.5) '#c9d2e3' 14 86 1000 20 | Out-Null

# numbers strip
Rect '#1f2a44' 0 112 $W 50
Text "THURSDAY`nIN NUMBERS" (F 11 'Bold') '#f5c242' 14 120 90 34 | Out-Null
$nums = @(
  @('4', 'killed at Kyiv mall, 26 hurt'),
  @('33+', 'civilians killed in 3 days'),
  @("2.05${deg}C", 'November vs pre-industrial'),
  @('3,915', 'flood missing declared dead'),
  @('850', 'Lok Sabha seats, up from 550'),
  @('20:14', 'UTC Clipper closest pass')
)
$cw = (1024 - 110) / 6
for ($i = 0; $i -lt 6; $i++) {
  $x = 110 + $i * $cw
  $g.DrawLine((P '#3a4766' 1), $x - 4, 118, $x - 4, 156)
  Text $nums[$i][0] (F 21 'Bold' 'Georgia') '#ffffff' $x 114 ($cw - 6) 28 | Out-Null
  Text $nums[$i][1] (F 10.5) '#b8c3d8' $x 141 ($cw - 6) 16 | Out-Null
}

function Pill([string]$label, [float]$x, [float]$y) {
  $f = F 8.5 'Bold'
  $wPill = (TextWidth $label $f) + 10
  FillRound $status[$label] ($x - $wPill) $y $wPill 13 6
  $g.DrawString($label, $f, (B '#ffffff'), ($x - $wPill + 5), ($y + 1.5), $typo)
}
function NumDot([int]$n, [float]$x, [float]$y, [float]$r, [string]$hex) {
  Oval $hex $x $y (2 * $r) (2 * $r)
  Text ([string]$n) (F ($r * 1.15) 'Bold') '#ffffff' ($x - 4) ($y + $r * 0.28) (2 * $r + 8) (2 * $r) 'Center' | Out-Null
}
function Badge([string]$s, [float]$right, [float]$bottom, [float]$size) {
  $f = F $size 'Bold'
  $bw = (TextWidth $s $f) + 10
  Rect '#141c2e' ($right - $bw) ($bottom - $size - 7) $bw ($size + 7)
  $g.DrawString($s, $f, (B '#ffffff'), ($right - $bw + 5), ($bottom - $size - 4.5), $typo)
}
function CardFrame([float]$x, [float]$y, [float]$w, [float]$h) {
  FillRound '#e2dccf' ($x + 1) ($y + 2) $w $h 8
  FillRound $card $x $y $w $h 8
}

# top three
$m = 12; $gap = 8
$bw3 = ($W - 2 * $m - 2 * $gap) / 3
$by = 170; $bh = 226; $imgH = 92
for ($i = 0; $i -lt 3; $i++) {
  $s = $top[$i]
  $x = $m + $i * ($bw3 + $gap)
  CardFrame $x $by $bw3 $bh
  Scene $s.scene $x $by $bw3 $imgH
  NumDot $s.n ($x + 7) ($by + 7) 10 $s.color
  Badge $s.badge ($x + $bw3 - 6) ($by + $imgH - 6) 10
  Text $s.tag (F 10 'Bold') $s.color ($x + 10) ($by + $imgH + 6) ($bw3 - 20) 14 | Out-Null
  Text $s.head (F 18.5 'Bold' 'Georgia') $ink ($x + 10) ($by + $imgH + 20) ($bw3 - 18) 46 | Out-Null
  Text $s.body (F 11.5) '#363b46' ($x + 10) ($by + $imgH + 67) ($bw3 - 18) 46 | Out-Null
  Text $s.src (F 9 'Bold') $muted ($x + 10) ($by + $bh - 18) ($bw3 - 90) 13 | Out-Null
  Pill $s.st ($x + $bw3 - 9) ($by + $bh - 19)
}

# ten smaller stories, two rows of five
$sw = ($W - 2 * $m - 4 * $gap) / 5
$sh = 178; $simg = 56
for ($i = 0; $i -lt 10; $i++) {
  $s = $small[$i]
  $col = $i % 5; $row = [Math]::Floor($i / 5)
  $x = $m + $col * ($sw + $gap)
  $y = $by + $bh + 8 + $row * ($sh + 8)
  CardFrame $x $y $sw $sh
  Scene $s.scene $x $y $sw $simg
  NumDot $s.n ($x + 5) ($y + 5) 8 $s.color
  Badge $s.badge ($x + $sw - 5) ($y + $simg - 4) 8.5
  Text $s.tag (F 8.5 'Bold') $s.color ($x + 8) ($y + $simg + 5) ($sw - 14) 12 | Out-Null
  Text $s.head (F 13.5 'Bold' 'Georgia') $ink ($x + 8) ($y + $simg + 17) ($sw - 12) 36 | Out-Null
  Text $s.body (F 10.5) '#3b404b' ($x + 8) ($y + $simg + 54) ($sw - 12) 44 | Out-Null
  Text $s.src (F 8 'Bold') $muted ($x + 8) ($y + $sh - 17) ($sw - 80) 12 | Out-Null
  Pill $s.st ($x + $sw - 6) ($y + $sh - 18)
}

# map
$my = $by + $bh + 8 + 2 * ($sh + 8)
$mh = 160
$mw = 330
CardFrame $m $my $mw $mh
Text 'WHERE IT HAPPENED' (F 10 'Bold') $ink ($m + 10) ($my + 6) 200 14 | Out-Null
Text 'pins = story numbers' (F 8.5) $muted ($m + 180) ($my + 7) 140 13 'Far' | Out-Null
$mx0 = $m + 8; $my0 = $my + 22; $mpw = $mw - 16; $mph = $mh - 28
FillRound '#dcE8f2' $mx0 $my0 $mpw $mph 6
function MapPt([float]$lon, [float]$lat) {
  return Pt ($mx0 + ($lon + 170) / 350 * $mpw) ($my0 + (80 - $lat) / 138 * $mph)
}
function Land([float[]]$ll) {
  $pts = @()
  for ($i = 0; $i -lt $ll.Count; $i += 2) { $pts += MapPt $ll[$i] $ll[$i + 1] }
  $g.FillPolygon((B '#c3cfb4'), [System.Drawing.PointF[]]$pts)
}
Land @(-168,66, -160,71, -140,70, -125,72, -95,73, -80,73, -65,62, -55,52, -66,45, -75,38, -81,31, -80,25, -90,29, -97,26, -97,20, -87,21, -83,15, -78,8, -82,8, -92,14, -105,20, -110,24, -117,32, -124,40, -124,48, -135,58, -150,60, -165,60)
Land @(-60,78, -20,78, -22,70, -43,60, -52,65, -58,75)
Land @(-78,8, -60,10, -50,0, -35,-6, -40,-22, -48,-28, -58,-38, -65,-42, -68,-55, -74,-50, -72,-30, -70,-18, -76,-14, -81,-5, -79,2)
Land @(-10,36, -9,43, -2,44, -4,48, 5,52, 8,57, 5,62, 15,69, 28,71, 40,67, 60,69, 80,73, 100,77, 130,72, 160,70, 180,68, 180,62, 160,60, 155,52, 142,47, 135,43, 129,35, 122,40, 121,31, 117,24, 108,21, 106,10, 100,13, 101,3, 98,8, 92,22, 80,15, 77,8, 72,20, 66,25, 57,25, 56,27, 50,30, 48,29, 52,24, 56,24, 59,22, 52,16, 43,13, 35,28, 34,31, 36,36, 28,37, 26,40, 23,36, 20,40, 13,45, 15,40, 9,44, 3,43, -5,36)
Land @(-17,21, -17,14, -12,8, -8,4, 5,5, 9,4, 9,-1, 13,-6, 12,-17, 15,-27, 19,-35, 26,-34, 33,-26, 35,-19, 40,-15, 40,-5, 43,0, 51,11, 43,12, 37,20, 33,28, 30,31, 20,32, 10,37, -1,36, -6,36, -10,30, -13,27)
Land @(114,-22, 122,-17, 130,-12, 137,-12, 142,-11, 146,-19, 153,-26, 150,-37, 140,-38, 132,-32, 115,-34)
Land @(-5,50, 1,51, -2,56, -5,58, -6,55)
Land @(44,-25, 50,-15, 49,-12, 44,-17)
Land @(130,31, 136,34, 141,38, 142,43, 140,41, 135,35, 130,33)
$offsets = @{ 1 = @(4, -3); 10 = @(-4, -6) }
foreach ($p in $pins) {
  $pt = MapPt $p[1] $p[2]
  $dx = 0; $dy = 0
  if ($offsets.ContainsKey($p[0])) { $dx = $offsets[$p[0]][0]; $dy = $offsets[$p[0]][1] }
  $colr = if ($p[0] -le 3) { '#b3261e' } else { '#141c2e' }
  NumDot $p[0] ($pt.X + $dx - 6) ($pt.Y + $dy - 6) 6 $colr
}
Text "#2 and #13 are worldwide: climate data, a streaming release." (F 8.5) $muted ($mx0 + 4) ($my0 + $mph - 14) ($mpw - 8) 12 | Out-Null

# also on Thursday
$ax = $m + $mw + $gap
$aw = $W - $m - $ax
CardFrame $ax $my $aw $mh
Text 'ALSO ON THURSDAY 3 DECEMBER' (F 10 'Bold') $ink ($ax + 10) ($my + 6) 300 14 | Out-Null
$colW = ($aw - 30) / 2
for ($i = 0; $i -lt $also.Count; $i++) {
  $a = $also[$i]
  $col = [Math]::Floor($i / 4); $row = $i % 4
  $lx = $ax + 10 + $col * ($colW + 10)
  $ly = $my + 26 + $row * 32
  NumDot $a[0] $lx ($ly + 1) 8 '#5d6370'
  Run ($lx + 21) $ly @(($a[1] + '  '), (F 10 'Bold'), '#b3261e', $a[3], (F 8.5 'Bold'), $muted) | Out-Null
  Text $a[2] (F 11.5) $ink ($lx + 21) ($ly + 13) ($colW - 22) 17 | Out-Null
}

# date check
$dy = $my + $mh + 8
FillRound '#f6dede' $m $dy ($W - 2 * $m) 32 6
Text 'NOT 3 DECEMBER, LEFT OUT' (F 9.5 'Bold') '#8f1d1d' ($m + 10) ($dy + 3) 300 13 | Out-Null
Text "Mauritania migrant boat, 224 dead (1 Dec) $dot Taybeh church fire, West Bank (1 Dec) $dot Kim${dash}Xi talks in Beijing (1 Dec) $dot Huang's closed-door House session (1 Dec) $dot Kyiv opera and German embassy hit (2 Dec)" (F 10) '#5a2a2a' ($m + 10) ($dy + 16) ($W - 2 * $m - 20) 14 | Out-Null

# footer legend
$fy = $dy + 38
$lx = Run 14 $fy @('CONFIRMED', (F 8.5 'Bold'), $status['CONFIRMED'], ' 2+ outlets  ', (F 8.5), $muted, 'OFFICIAL', (F 8.5 'Bold'), $status['OFFICIAL'], ' agency or government data  ', (F 8.5), $muted, 'REPORTED', (F 8.5 'Bold'), $status['REPORTED'], ' one named outlet  ', (F 8.5), $muted, 'SCHEDULED', (F 8.5 'Bold'), $status['SCHEDULED'], ' set for 3 Dec  ', (F 8.5), $muted)
Text 'Scenes are drawn, not photographs. Times UTC unless marked.' (F 8.5) $muted 600 $fy 410 13 'Far' | Out-Null

$g.Dispose()
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output ("wrote entry.png, {0} bytes" -f (Get-Item $out).Length)
