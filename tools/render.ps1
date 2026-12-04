# Renders entry.png: the world news of Friday 4 December 2026 in one picture.
# Usage (from the repository root):  powershell -ExecutionPolicy Bypass -File tools/render.ps1 [-Out entry.png] [-Preview preview300.png]
# Pure .NET System.Drawing, flat shapes only. Non-ASCII characters are built with [char] so the
# script reads the same under Windows PowerShell 5.1 whatever the file encoding.
param(
  [string]$Out = (Join-Path (Split-Path -Parent $PSScriptRoot) 'entry.png'),
  [string]$Preview = ''
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$W = 1024; $H = 1024
$dot   = [string][char]0x00B7      # middle dot
$iacute = [string][char]0x00ED     # i acute
$lq = [string][char]0x201C; $rq = [string][char]0x201D
$minus = [string][char]0x2212

function C([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }
function Br([string]$hex) { New-Object System.Drawing.SolidBrush (C $hex) }
function Pn([string]$hex, [float]$w) {
  $p = New-Object System.Drawing.Pen ((C $hex), $w)
  $p.StartCap = 'Round'; $p.EndCap = 'Round'; $p.LineJoin = 'Round'
  return $p
}
function F([float]$size, [string]$style = 'Regular', [string]$family = 'Segoe UI') {
  New-Object System.Drawing.Font ($family, $size, [System.Drawing.FontStyle]$style, [System.Drawing.GraphicsUnit]::Pixel)
}
function RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = 2 * $r
  $gp.AddArc($x, $y, $d, $d, 180, 90)
  $gp.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $gp.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $gp.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $gp.CloseFigure()
  return $gp
}
function TopRoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = 2 * $r
  $gp.AddArc($x, $y, $d, $d, 180, 90)
  $gp.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $gp.AddLine($x + $w, $y + $h, $x, $y + $h)
  $gp.CloseFigure()
  return $gp
}
function Pts([float[]]$xy) {
  $list = New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
  for ($i = 0; $i -lt $xy.Length; $i += 2) { $list.Add((New-Object System.Drawing.PointF ($xy[$i], $xy[$i + 1]))) }
  return $list.ToArray()
}
# Word-wraps text into a box; returns the height used. Throws if it does not fit, so nothing is ever clipped silently.
function Text([System.Drawing.Graphics]$g, [string]$s, $font, $brush, [float]$x, [float]$y, [float]$w, [float]$maxH, [string]$name) {
  $fmt = New-Object System.Drawing.StringFormat
  $fmt.Trimming = 'None'
  $size = $g.MeasureString($s, $font, [int]$w, $fmt)
  if ($size.Height -gt $maxH + 0.5) { throw "Text '$name' needs $([int]$size.Height)px but has $maxH px: $s" }
  $g.DrawString($s, $font, $brush, (New-Object System.Drawing.RectangleF ($x, $y, $w, $maxH)), $fmt)
  return $size.Height
}

$bmp = New-Object System.Drawing.Bitmap ($W, $H, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'AntiAliasGridFit'
$g.InterpolationMode = 'HighQualityBicubic'
$g.PixelOffsetMode = 'HighQuality'

# ---------- background and title block ----------
$g.Clear((C '#0E1726'))
$g.FillRectangle((Br '#F2B134'), 28, 30, 8, 112)
$g.DrawString('WORLD NEWS IN ONE PICTURE', (F 20 'Bold'), (Br '#F2B134'), 48, 26)
$g.DrawString('Friday, 4 December 2026', (F 62 'Bold'), (Br '#FFFFFF'), 42, 46)
$g.DrawString("Six of the day's top stories, at a glance", (F 24), (Br '#B9C4D6'), 48, 120)

# ---------- icons (each drawn in a 112 x 112 box at x,y) ----------
function Icon-Tanker($g, [float]$x, [float]$y) {
  # sea
  $g.FillEllipse((Br '#D6E9F8'), $x + 2, $y + 6, 108, 104)
  $wave = Pn '#2E86C1' 4
  $g.DrawBezier($wave, $x + 8, $y + 86, $x + 22, $y + 78, $x + 34, $y + 94, $x + 50, $y + 86)
  $g.DrawBezier($wave, $x + 50, $y + 86, $x + 64, $y + 78, $x + 78, $y + 94, $x + 104, $y + 86)
  # hull and deckhouse
  $g.FillPolygon((Br '#2C3E50'), (Pts @(($x + 10), ($y + 62), ($x + 102), ($y + 62), ($x + 92), ($y + 82), ($x + 20), ($y + 82))))
  $g.FillRectangle((Br '#C0392B'), $x + 14, $y + 62, 84, 6)
  $g.FillRectangle((Br '#ECF0F1'), $x + 74, $y + 42, 18, 20)
  $g.FillRectangle((Br '#2C3E50'), $x + 82, $y + 32, 5, 10)
  # explosion on the bow
  $star = @()
  for ($i = 0; $i -lt 16; $i++) {
    $a = [math]::PI * 2 * $i / 16
    $r = if ($i % 2 -eq 0) { 24 } else { 12 }
    $star += ($x + 32 + $r * [math]::Cos($a)); $star += ($y + 50 + $r * [math]::Sin($a))
  }
  $g.FillPolygon((Br '#F39C12'), (Pts $star))
  $g.FillEllipse((Br '#F7DC6F'), $x + 24, $y + 42, 16, 16)
  # naval mine in the water
  $mx = $x + 60; $my = $y + 98
  $spike = Pn '#1B2631' 3
  for ($i = 0; $i -lt 8; $i++) {
    $a = [math]::PI * 2 * $i / 8
    $g.DrawLine($spike, $mx, $my, $mx + 12 * [math]::Cos($a), $my + 12 * [math]::Sin($a))
  }
  $g.FillEllipse((Br '#1B2631'), $mx - 8, $my - 8, 16, 16)
}
function Icon-Jobs($g, [float]$x, [float]$y) {
  $g.FillEllipse((Br '#DCE9F7'), $x + 2, $y + 2, 108, 108)
  $g.DrawLine((Pn '#34495E' 3), $x + 18, $y + 88, $x + 96, $y + 88)
  $g.FillRectangle((Br '#1F6FB2'), $x + 22, $y + 44, 14, 44)
  $g.FillRectangle((Br '#1F6FB2'), $x + 42, $y + 36, 14, 52)
  $g.FillRectangle((Br '#1F6FB2'), $x + 62, $y + 50, 14, 38)
  $g.FillRectangle((Br '#C0392B'), $x + 82, $y + 84, 14, 4)
  $arrow = Pn '#C0392B' 6
  $g.DrawLine($arrow, $x + 24, $y + 26, $x + 84, $y + 64)
  $g.FillPolygon((Br '#C0392B'), (Pts @(($x + 94), ($y + 72), ($x + 72), ($y + 70), ($x + 86), ($y + 52))))
}
function Icon-Fire($g, [float]$x, [float]$y) {
  $g.FillEllipse((Br '#FBE5D6'), $x + 2, $y + 2, 108, 108)
  # house
  $g.FillPolygon((Br '#5D4037'), (Pts @(($x + 22), ($y + 58), ($x + 56), ($y + 30), ($x + 90), ($y + 58))))
  $g.FillRectangle((Br '#8D6E63'), $x + 28, $y + 58, 56, 36)
  $g.FillRectangle((Br '#3E2723'), $x + 50, $y + 72, 12, 22)
  # flames
  $g.FillPolygon((Br '#E74C3C'), (Pts @(($x + 60), ($y + 60), ($x + 66), ($y + 30), ($x + 74), ($y + 44), ($x + 80), ($y + 16), ($x + 92), ($y + 46), ($x + 96), ($y + 34), ($x + 100), ($y + 62))))
  $g.FillPolygon((Br '#F5B041'), (Pts @(($x + 68), ($y + 62), ($x + 74), ($y + 46), ($x + 80), ($y + 52), ($x + 84), ($y + 34), ($x + 92), ($y + 54), ($x + 94), ($y + 62))))
  $g.FillRectangle((Br '#2C3E50'), $x + 14, $y + 94, 84, 4)
}
function Icon-Atom($g, [float]$x, [float]$y) {
  $g.FillEllipse((Br '#EBDEF0'), $x + 2, $y + 2, 108, 108)
  $cx = $x + 56; $cy = $y + 56
  $orbit = Pn '#7D3C98' 4
  foreach ($ang in 0, 60, 120) {
    $st = $g.Save()
    $g.TranslateTransform($cx, $cy); $g.RotateTransform($ang)
    $g.DrawEllipse($orbit, -42, -15, 84, 30)
    $g.Restore($st)
  }
  $g.FillEllipse((Br '#7D3C98'), $cx - 8, $cy - 8, 16, 16)
  # warning badge
  $g.FillPolygon((Br '#F1C40F'), (Pts @(($x + 84), ($y + 70), ($x + 108), ($y + 110), ($x + 60), ($y + 110))))
  $g.DrawPolygon((Pn '#1B2631' 2), (Pts @(($x + 84), ($y + 70), ($x + 108), ($y + 110), ($x + 60), ($y + 110))))
  $g.FillRectangle((Br '#1B2631'), $x + 82, $y + 82, 4, 16)
  $g.FillEllipse((Br '#1B2631'), $x + 81.5, $y + 101, 5, 5)
}
function Icon-Plane($g, [float]$x, [float]$y) {
  $g.FillEllipse((Br '#D4EFDF'), $x + 2, $y + 2, 108, 108)
  $st = $g.Save()
  $g.TranslateTransform($x + 58, $y + 38); $g.RotateTransform(-12)
  $body = Br '#566573'
  $g.FillEllipse($body, -40, -7, 80, 14)
  $g.FillPolygon($body, (Pts @(-6, -4, 10, -4, -8, -34, -18, -34)))
  $g.FillPolygon($body, (Pts @(-6, 4, 10, 4, -8, 34, -18, 34)))
  $g.FillPolygon($body, (Pts @(-34, -2, -28, -2, -36, -18, -42, -18)))
  $g.FillEllipse((Br '#AED6F1'), 24, -4, 10, 6)
  $g.Restore($st)
  # leaflets falling
  $leaf = Br '#FFFFFF'; $edge = Pn '#138D75' 2
  foreach ($p in @(@(22, 64, 20), @(48, 78, -25), @(74, 70, 35), @(36, 92, -10), @(64, 96, 15), @(88, 90, -30))) {
    $st = $g.Save()
    $g.TranslateTransform($x + $p[0], $y + $p[1]); $g.RotateTransform($p[2])
    $g.FillRectangle($leaf, -7, -9, 14, 18); $g.DrawRectangle($edge, -7, -9, 14, 18)
    $g.Restore($st)
  }
}
function Icon-Cannabis($g, [float]$x, [float]$y) {
  $g.FillEllipse((Br '#D5F5E3'), $x + 2, $y + 2, 108, 108)
  $cx = $x + 50; $cy = $y + 74
  $leafBr = Br '#1E8449'
  foreach ($l in @(@(0, 52), @(-32, 44), @(32, 44), @(-64, 34), @(64, 34), @(-96, 20), @(96, 20))) {
    $st = $g.Save()
    $g.TranslateTransform($cx, $cy); $g.RotateTransform($l[0])
    $len = $l[1]
    $g.FillPolygon($leafBr, (Pts @(0, 0, (-0.16 * $len), (-0.55 * $len), 0, (-$len), (0.16 * $len), (-0.55 * $len))))
    $g.Restore($st)
  }
  $g.DrawLine((Pn '#145A32' 3), $cx, $cy, $cx, $cy + 24)
  # "2A" badge
  $g.FillEllipse((Br '#C0392B'), $x + 72, $y + 70, 38, 38)
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
  $g.DrawString('2A', (F 17 'Bold'), (Br '#FFFFFF'), (New-Object System.Drawing.RectangleF (($x + 72), ($y + 70), 38, 38)), $sf)
}

# ---------- the six stories ----------
$stories = @(
  @{ tag = "MIDDLE EAST $dot WAR"; color = '#C0392B'; icon = 'Icon-Tanker'
     head = 'Iran says 3 tankers hit sea mines in the Strait of Hormuz'
     body = 'Revolutionary Guards report blasts and fires since Thursday night; two more tankers turned back. Claim not independently verified.' },
  @{ tag = "USA $dot ECONOMY"; color = '#1F6FB2'; icon = 'Icon-Jobs'
     head = 'US economy unexpectedly lost 6,000 jobs in November'
     body = 'Monthly Labor Dept report: economists had expected about +86,000. Unemployment rate edged down to 4.0%.' },
  @{ tag = "INDONESIA $dot UNREST"; color = '#D35400'; icon = 'Icon-Fire'
     head = 'Papua riots: police raise the death toll to 62'
     body = '69 injured and more than 11,000 evacuated since Tuesday; 1,900 extra police sent to restore order.' },
  @{ tag = "RUSSIA $dot NUCLEAR SITE"; color = '#7D3C98'; icon = 'Icon-Atom'
     head = "Blast at Russia's top nuclear research centre kills 5"
     body = 'A gunpowder charge exploded in a non-nuclear unit in Sarov; officials say radiation levels are normal.' },
  @{ tag = "CUBA $dot POLITICS"; color = '#138D75'; icon = 'Icon-Plane'
     head = 'Plane drops pro-democracy leaflets over Havana'
     body = "Leaflets call for free elections; President D${iacute}az-Canel calls it a ${lq}flagrant violation${rq} of Cuban airspace." },
  @{ tag = "WORLD $dot HEALTH"; color = '#1E8449'; icon = 'Icon-Cannabis'
     head = "WHO cancer agency: smoking cannabis ${lq}probably${rq} causes cancer"
     body = "In its first review of cannabis, IARC puts smoking it in Group 2A; smoked with tobacco it is Group 1." }
)

$mx = 28; $gap = 20; $top = 170
$pw = ($W - 2 * $mx - $gap) / 2
$ph = 250; $vgap = 16
$white = Br '#FFFFFF'; $ink = Br '#14202E'; $grey = Br '#2E3A4B'
$fTag = F 18 'Bold'; $fHead = F 25 'Bold'; $fBody = F 19
for ($i = 0; $i -lt 6; $i++) {
  $s = $stories[$i]
  $col = $i % 2; $row = [math]::Floor($i / 2)
  $px = $mx + $col * ($pw + $gap); $py = $top + $row * ($ph + $vgap)
  $g.FillPath($white, (RoundRect $px $py $pw $ph 14))
  $g.FillPath((Br $s.color), (TopRoundRect $px $py $pw 38 14))
  $g.DrawString($s.tag, $fTag, $white, $px + 16, $py + 7)
  $used = Text $g $s.head $fHead $ink ($px + 16) ($py + 46) ($pw - 28) 70 "head$i"
  $iy = $py + 124
  & $s.icon $g ($px + 14) $iy
  [void](Text $g $s.body $fBody $grey ($px + 138) ($iy + 2) ($pw - 152) 112 "body$i")
}

# ---------- footer ----------
$fy = $top + 3 * $ph + 2 * $vgap + 18
$g.DrawString("Sources: Al Jazeera $dot NBC News $dot Reuters $dot AP $dot France 24 $dot IARC", (F 17), (Br '#B9C4D6'), 30, $fy)
$pill = 'Events of Fri 4 Dec 2026'
$fPill = F 17 'Bold'
$pwid = $g.MeasureString($pill, $fPill).Width + 22
$g.FillPath((Br '#F2B134'), (RoundRect ($W - 28 - $pwid) ($fy - 4) $pwid 32 16))
$g.DrawString($pill, $fPill, (Br '#0E1726'), $W - 28 - $pwid + 11, $fy + 1)

$g.Dispose()
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
Write-Output "wrote $Out"
if ($Preview) {
  $small = New-Object System.Drawing.Bitmap (300, 300)
  $sg = [System.Drawing.Graphics]::FromImage($small)
  $sg.InterpolationMode = 'HighQualityBicubic'
  $sg.DrawImage($bmp, 0, 0, 300, 300)
  $sg.Dispose()
  $small.Save($Preview, [System.Drawing.Imaging.ImageFormat]::Png)
  $small.Dispose()
  Write-Output "wrote $Preview"
}
$bmp.Dispose()
