# Renders entry.png: the world news of Friday 4 December 2026 in one picture (version 5: 31 stories, 6 continents).
# Usage (from the repository root):  powershell -ExecutionPolicy Bypass -File tools/render.ps1 [-Out entry.png] [-Preview preview300.png]
# Pure .NET System.Drawing, flat shapes only. Non-ASCII characters are built with [char] so the
# script reads the same under Windows PowerShell 5.1 whatever the file encoding.
# Every text box is measured first: the script stops with an error rather than clip or overlap text.
param(
  [string]$Out = (Join-Path (Split-Path -Parent $PSScriptRoot) 'entry.png'),
  [string]$Preview = ''
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$W = 1024; $H = 1024
$script:fitErrors = @()
$dot   = [string][char]0x00B7      # middle dot
$minus = [string][char]0x2212      # minus sign
$ndash = [string][char]0x2013
$mdash = [string][char]0x2014
$times = [string][char]0x00D7      # multiplication sign
$iacute = [string][char]0x00ED
$aacute = [string][char]0x00E1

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
function Pts([float[]]$xy) {
  $list = New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
  for ($i = 0; $i -lt $xy.Length; $i += 2) { $list.Add((New-Object System.Drawing.PointF ($xy[$i], $xy[$i + 1]))) }
  return $list.ToArray()
}
# Word-wraps text into a box; returns the height used. Records an error if it does not fit, so nothing is clipped silently.
function Text([System.Drawing.Graphics]$g, [string]$s, $font, $brush, [float]$x, [float]$y, [float]$w, [float]$maxH, [string]$name) {
  $fmt = New-Object System.Drawing.StringFormat
  $fmt.Trimming = 'None'
  $size = $g.MeasureString($s, $font, [int]$w, $fmt)
  if ($size.Height -gt $maxH + 0.5) { $script:fitErrors += "Text '$name' needs $([int]$size.Height)px but has $maxH px: $s" }
  $g.DrawString($s, $font, $brush, (New-Object System.Drawing.RectangleF ($x, $y, $w, $maxH)), $fmt)
  return $size.Height
}
function TextW($g, [string]$s, $font) { $g.MeasureString($s, $font, 4000, [System.Drawing.StringFormat]::GenericTypographic).Width }
# One line of text that must fit in width $w; returns its width.
function Line([System.Drawing.Graphics]$g, [string]$s, $font, $brush, [float]$x, [float]$y, [float]$w, [string]$name) {
  $sw = TextW $g $s $font
  if ($sw -gt $w) { $script:fitErrors += "Line '$name' is $([int]$sw)px wide but has $([int]$w)px: $s" }
  $g.DrawString($s, $font, $brush, $x, $y, [System.Drawing.StringFormat]::GenericTypographic)
  return $sw
}

# ---------- status labels ----------
# CONFIRMED: 2+ independent outlets; OFFICIAL: an authority's data or ruling;
# REPORTED: one outlet's or an aid agency's report; CLAIM: one side's word, not verified.
$statusColor = @{ CONFIRMED = '#2FA86A'; OFFICIAL = '#3B8FE0'; REPORTED = '#A86BE0'; CLAIM = '#E8752A' }
$fChip = F 10 'Bold'
function ChipWidth($g, [string]$label) { (TextW $g $label $fChip) + 12 }
function Chip($g, [string]$label, [float]$x, [float]$y) {
  $chw = ChipWidth $g $label
  $g.FillPath((Br $statusColor[$label]), (RoundRect $x $y $chw 16 8))
  $g.DrawString($label, $fChip, (Br '#FFFFFF'), $x + 6, $y + 2.5, [System.Drawing.StringFormat]::GenericTypographic)
  return $chw
}
function Badge($g, [string]$n, [float]$x, [float]$y, [float]$d, [float]$fs) {
  $g.FillEllipse((Br '#F2B134'), $x, $y, $d, $d)
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
  $g.DrawString($n, (F $fs 'Bold'), (Br '#0E1726'), (New-Object System.Drawing.RectangleF ($x, ($y + 0.5), $d, $d)), $sf)
}

# ---------- icons (white glyphs in a 40 px circle) ----------
function Icon($g, [string]$kind, [float]$x, [float]$y) {
  $g.FillEllipse((Br '#24395A'), $x, $y, 40, 40)
  $cx = $x + 20; $cy = $y + 20
  $wb = Br '#FFFFFF'; $wp = Pn '#FFFFFF' 2.4; $dk = Br '#24395A'
  switch ($kind) {
    'alert' {   # warning triangle with "!"
      $g.FillPolygon($wb, (Pts @($cx, ($cy - 12), ($cx + 13), ($cy + 10), ($cx - 13), ($cy + 10))))
      $g.FillRectangle($dk, $cx - 1.6, $cy - 5, 3.2, 9)
      $g.FillEllipse($dk, $cx - 2, $cy + 5.5, 4, 4)
    }
    'jet' {     # fighter jet seen from above
      $g.FillPolygon($wb, (Pts @($cx, ($cy - 15), ($cx + 2.5), ($cy - 8), ($cx + 2.5), ($cy - 3), ($cx + 14), ($cy + 4), ($cx + 14), ($cy + 7),
        ($cx + 2.5), ($cy + 4), ($cx + 2), ($cy + 9), ($cx + 6.5), ($cy + 12.5), ($cx + 6.5), ($cy + 15), $cx, ($cy + 13),
        ($cx - 6.5), ($cy + 15), ($cx - 6.5), ($cy + 12.5), ($cx - 2), ($cy + 9), ($cx - 2.5), ($cy + 4), ($cx - 14), ($cy + 7),
        ($cx - 14), ($cy + 4), ($cx - 2.5), ($cy - 3), ($cx - 2.5), ($cy - 8))))
    }
    'vote' {    # ballot box with a slip going in
      $g.FillRectangle($wb, $cx - 12, $cy - 2, 24, 14)
      $g.FillRectangle($dk, $cx - 7, $cy + 1, 14, 2.5)
      $g.FillPolygon($wb, (Pts @(($cx - 5), ($cy - 4), ($cx - 2), ($cy - 14), ($cx + 8), ($cy - 11), ($cx + 5), ($cy - 4))))
    }
    'jobs' {    # briefcase
      $g.FillPath($wb, (RoundRect ($cx - 13) ($cy - 6) 26 17 3))
      $g.DrawPath($wp, (RoundRect ($cx - 5) ($cy - 12) 10 7 2))
      $g.FillRectangle($dk, $cx - 13, $cy + 1, 26, 2)
    }
    'down' {    # falling chart line with arrow head
      $g.DrawLines((Pn '#FFFFFF' 3), (Pts @(($cx - 13), ($cy - 9), ($cx - 4), ($cy - 1), ($cx + 1), ($cy - 5), ($cx + 11), ($cy + 7))))
      $g.FillPolygon($wb, (Pts @(($cx + 14), ($cy + 10), ($cx + 3), ($cy + 9), ($cx + 12), ($cy))))
    }
    'ship' {    # tanker hull on waves
      $g.FillPolygon($wb, (Pts @(($cx - 14), ($cy + 1), ($cx + 14), ($cy + 1), ($cx + 9), ($cy + 9), ($cx - 10), ($cy + 9))))
      $g.FillRectangle($wb, $cx + 3, $cy - 9, 7, 10)
      $g.FillRectangle($wb, $cx + 5, $cy - 13, 2.5, 5)
      $g.DrawLine((Pn '#FFFFFF' 1.6), $cx - 13, $cy + 12.5, $cx + 13, $cy + 12.5)
    }
  }
}

$bmp = New-Object System.Drawing.Bitmap ($W, $H, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'AntiAliasGridFit'
$g.InterpolationMode = 'HighQualityBicubic'
$g.PixelOffsetMode = 'HighQuality'

$M = 22; $CW = $W - 2 * $M
$card = Br '#18263D'; $white = Br '#FFFFFF'; $yellow = Br '#F2B134'
$soft = Br '#C9D3E3'; $grey = Br '#8D9BB3'

# ---------- header ----------
$g.Clear((C '#0E1726'))
$g.FillRectangle($yellow, $M, 16, 7, 88)
[void](Line $g "WORLD NEWS IN ONE PICTURE  $dot  31 STORIES  $dot  6 CONTINENTS" (F 17 'Bold') $yellow ($M + 18) 14 640 'kicker')
[void](Line $g 'Friday, 4 December 2026' (F 54 'Bold') $white ($M + 14) 29 636 'title')
[void](Line $g 'War and security, markets, government policy, disasters and health. Each story: status label and sources.' (F 13) $soft ($M + 18) 100 640 'sub')
# date-proof box
$bx = 676; $bw = $W - $M - $bx
$g.DrawPath((Pn '#F2B134' 2), (RoundRect $bx 14 $bw 96 10))
[void](Line $g 'DATE CHECK' (F 13 'Bold') $yellow ($bx + 12) 21 120 'dc1')
$utcW = TextW $g 'ALL TIMES UTC' (F 11 'Bold')
$g.FillPath($yellow, (RoundRect ($bx + $bw - 22 - $utcW) 20 ($utcW + 10) 17 8))
$g.DrawString('ALL TIMES UTC', (F 11 'Bold'), (Br '#0E1726'), $bx + $bw - 17 - $utcW, 21.5, [System.Drawing.StringFormat]::GenericTypographic)
[void](Text $g "All 31 events happened, or were first reported, on Friday 4 Dec 2026. Stories from other days are listed bottom right under EXCLUDED." (F 13) $white ($bx + 12) 41 ($bw - 24) 66 'dc2')

# ---------- in numbers (each with the number of its story) ----------
$ny = 120; $nh = 56
$g.FillPath($card, (RoundRect $M $ny $CW $nh 10))
[void](Text $g "IN`nNUMBERS" (F 13 'Bold') $yellow ($M + 12) ($ny + 11) 80 40 'numsTitle')
$nums = @(
  @("${minus}6,000", 'US jobs in November', '4'),
  @('62', 'dead in Papua unrest', '1'),
  @("${minus}2.4%", 'Nasdaq, AI sell-off', '5'),
  @('~40', 'nations vs shadow fleet', '6'),
  @('2,514', 'cholera cases in a week', '28'),
  @('23', "years: Yoon's new term", '20')
)
$tx0 = $M + 96; $tw = ($M + $CW - $tx0) / 6
for ($i = 0; $i -lt 6; $i++) {
  $x = $tx0 + $i * $tw
  $g.FillRectangle((Br '#2A3B57'), $x - 4, $ny + 9, 1.5, $nh - 18)
  [void](Line $g $nums[$i][0] (F 24 'Bold') $white ($x + 6) ($ny + 4) ($tw - 10) "num$i")
  Badge $g $nums[$i][2] ($x + 6) ($ny + 35) 15 8.5
  [void](Line $g $nums[$i][1] (F 11) $soft ($x + 24) ($ny + 35) ($tw - 28) "numlbl$i")
}

# ---------- six lead stories (1-6) ----------
$leads = @(
  @{ n = '1'; ic = 'alert'; tag = "ASIA $dot INDONESIA"; st = 'OFFICIAL'
     head = 'Papua unrest: police counted 62 dead, 11,111 displaced'
     why = 'Why it matters: police said a false post that 18 Papuan students died in Kendari fuelled the riots; 2 who spread it were named suspects.'
     src = 'Polri via Kompas, kumparan, CNN Indonesia, Okezone' },
  @{ n = '2'; ic = 'jet'; tag = "MIDDLE EAST $dot IRAN WAR"; st = 'CONFIRMED'
     head = 'US F-16 went down near Hormuz; pilot rescued'
     why = "Why it matters: it was a US warplane lost over the route for about a fifth of the world's oil. Officials had not said if it was shot down."
     src = 'Military Times, Axios, The Hill, ABC News' },
  @{ n = '3'; ic = 'vote'; tag = "MIDDLE EAST $dot ISRAEL"; st = 'CONFIRMED'
     head = 'Eisenkot vowed a new cabinet without Netanyahu'
     why = "Why it matters: he rejected Netanyahu's offer and said he would unveil the government next week, or call a vote if he lacks support."
     src = 'Euronews, Al Jazeera' },
  @{ n = '4'; ic = 'jobs'; tag = "NORTH AMERICA $dot US ECONOMY"; st = 'OFFICIAL'
     head = 'US lost 6,000 jobs in November; jobless rate 4.0%'
     why = 'Why it matters: forecasters had expected a gain of about 86,000, so the report missed by roughly 92,000 jobs.'
     src = 'US Labor Department via NBC News, Al Jazeera' },
  @{ n = '5'; ic = 'down'; tag = "NORTH AMERICA $dot MARKETS"; st = 'CONFIRMED'
     head = "AI sell-off: Nasdaq fell 2.4%, Nvidia about 8%"
     why = 'Why it matters: a WSJ report that OpenAI trailed its revenue goal by about 20% revived doubts that AI spending pays. Bitcoin fell below $50,000.'
     src = 'AP via BNN Bloomberg, Yahoo Finance' },
  @{ n = '6'; ic = 'ship'; tag = "EUROPE $dot UKRAINE WAR"; st = 'CONFIRMED'
     head = "About 40 nations vowed curbs on Russia's shadow fleet"
     why = "Why it matters: these tankers carry Russian oil around Western sanctions, and oil money helps pay for Russia's war."
     src = 'Paris talks; Al Jazeera, France 24, Euronews' }
)
$ly = $ny + $nh + 8; $lw = ($CW - 20) / 3; $lh = 140
for ($i = 0; $i -lt 6; $i++) {
  $s = $leads[$i]
  $x = $M + ($i % 3) * ($lw + 10); $y = $ly + [math]::Floor($i / 3) * ($lh + 8)
  $g.FillPath($card, (RoundRect $x $y $lw $lh 12))
  $g.FillRectangle((Br $statusColor[$s.st]), $x, $y + 12, 4, $lh - 24)
  Icon $g $s.ic ($x + 12) ($y + 12)
  Badge $g $s.n ($x + 36) ($y + 36) 20 11.5
  $chw = ChipWidth $g $s.st
  [void](Chip $g $s.st ($x + $lw - 10 - $chw) ($y + 10))
  [void](Line $g $s.tag (F 11.5 'Bold') $yellow ($x + 62) ($y + 11) ($lw - 78 - $chw) "ltag$i")
  [void](Text $g $s.head (F 16.5 'Bold') $white ($x + 60) ($y + 28) ($lw - 68) 46 "lhead$i")
  [void](Text $g $s.why (F 11.5) $soft ($x + 12) ($y + 75) ($lw - 22) 47 "lwhy$i")
  [void](Line $g $s.src (F 10) $grey ($x + 13) ($y + 124) ($lw - 24) "lsrc$i")
}

# ---------- compact rows (7-31), two columns grouped by continent ----------
# each row: number, place, status dot, one-line headline (past tense), sources on the right
$groups = @(
  @{ col = 0; name = 'EUROPE'; count = '8 stories incl. no. 6'; rows = @(
    @('7', 'RUSSIA', 'OFFICIAL', 'Blast at Sarov nuclear arms centre killed 5', 'Reuters, NBC'),
    @('8', 'UKRAINE', 'OFFICIAL', 'Drones hit grid in 3 regions; Kyiv mourned 13+', 'Ukrinform, UNN'),
    @('9', 'UK / FRANCE', 'CONFIRMED', "Both said Kremlin 'call transcript' was fake", 'Euronews, NBC'),
    @('10', 'FRANCE', 'CONFIRMED', 'State tribute held for Trappes attack victims', 'Euronews, Infos Yvelines'),
    @('11', 'SWITZERLAND', 'OFFICIAL', 'WEF board picked ECB chief Lagarde as chair', 'WEF, Reuters'),
    @('12', 'UK', 'CONFIRMED', 'King Charles, AI firms set 10 AI-safety rules', 'NBC, TNW'),
    @('13', 'AUSTRIA', 'REPORTED', '9-month military service plan got 2/3 backing', 'Reuters, Defense News')) },
  @{ col = 0; name = 'NORTH AMERICA'; count = '4 stories incl. nos. 4-5'; rows = @(
    @('14', 'USA', 'CONFIRMED', 'Ex-security adviser John Bolton got 6 months', 'NBC, Al Jazeera'),
    @('15', 'CUBA', 'CONFIRMED', 'Leaflets dropped on Havana; Cuba scrambled jets', 'AP, Al Jazeera')) },
  @{ col = 0; name = 'SOUTH AMERICA'; count = '2 stories'; rows = @(
    @('16', 'MERCOSUR', 'CONFIRMED', "Lula warned solo trade deals cross a 'red line'", 'Reuters, AP, Euronews'),
    @('17', 'BRAZIL', 'OFFICIAL', 'Top court began vote on law to cut Bolsonaro term', "A Cr${iacute}tica, Folha PE")) },
  @{ col = 0; name = 'WORLD'; count = '1 story'; rows = @(,
    @('18', 'GLOBAL', 'OFFICIAL', "WHO agency: smoking cannabis 'probably' carcinogenic", 'IARC, Reuters')) },
  @{ col = 1; name = 'ASIA & MIDDLE EAST'; count = '12 stories incl. nos. 1-3'; rows = @(
    @('19', 'IRAN', 'CLAIM', "Guards said 3 tankers hit sea mines in Hormuz", 'Al Jazeera, Al Arabiya'),
    @('20', 'S. KOREA', 'CONFIRMED', "Court cut ex-president Yoon's term to 23 years", 'Yonhap, Korea Times'),
    @('21', 'UZBEKISTAN', 'CONFIRMED', "President's daughter elected ruling-party leader", 'Al Jazeera, Gazeta.uz'),
    @('22', 'HONG KONG', 'CONFIRMED', '3 men got life terms for Abby Choi murder', 'Al Jazeera, NBC'),
    @('23', 'IRAQ', 'CONFIRMED', "Baghdad crowd prayed for reform at Sadr's call", 'Al Jazeera, Arab News'),
    @('24', 'PHILIPPINES', 'CONFIRMED', 'VP Sara Duterte testified at impeachment trial', 'Al Jazeera, Rappler'),
    @('25', 'MYANMAR', 'CONFIRMED', 'Crowds rallied against ICJ Rohingya ruling', 'Al Jazeera, Arab News'),
    @('26', 'IRAN', 'CONFIRMED', "Tehran hosted ECO regional summit", 'Al Jazeera, Bus. Recorder'),
    @('27', 'GAZA', 'OFFICIAL', "UN: storms hit Gaza; suspected meningitis up ${times}4", 'UN News, Euronews')) },
  @{ col = 1; name = 'AFRICA'; count = '3 stories'; rows = @(
    @('28', 'SOMALIA', 'OFFICIAL', 'Cholera: 2,514 cases in a week, most this year', 'WHO via UN News'),
    @('29', 'MADAGASCAR', 'OFFICIAL', 'Warrants out for ex-president Rajoelina', 'Africanews, Citizen Digital'),
    @('30', 'SENEGAL', 'REPORTED', 'TikTok began removing migrant-boat videos', 'Reuters via Africanews')) },
  @{ col = 1; name = 'OCEANIA'; count = '1 story'; rows = @(,
    @('31', 'AUSTRALIA', 'CONFIRMED', '6,000+ handmade lights honoured Bondi victims', 'AFP, Reuters')) }
)
$ry0 = $ly + 2 * $lh + 8 + 10
$colW = ($CW - 12) / 2
$rowH = 20; $grpH = 17
$fTag = F 10 'Bold'; $fHead = F 12; $fSrc = F 10
$colY = @($ry0, $ry0)
foreach ($grp in $groups) {
  $c = $grp.col; $x = $M + $c * ($colW + 12); $y = $colY[$c]
  $g.FillRectangle((Br '#2A3B57'), $x, $y + 13, $colW, 1)
  $nw = Line $g $grp.name (F 11.5 'Bold') $yellow $x ($y) 200 "grp$($grp.name)"
  [void](Line $g $grp.count (F 10) $grey ($x + $nw + 8) ($y + 1.5) 200 "grpc$($grp.name)")
  if ($y -eq $ry0) { [void](Line $g 'SOURCES' (F 9 'Bold') $grey ($x + $colW - (TextW $g 'SOURCES' (F 9 'Bold'))) ($y + 2.5) 60 'srchdr') }
  $y += $grpH
  foreach ($r in $grp.rows) {
    Badge $g $r[0] $x ($y + 1) 17 9.5
    [void](Line $g $r[1] $fTag $yellow ($x + 22) ($y + 3) 78 "rtag$($r[0])")
    $g.FillEllipse((Br $statusColor[$r[2]]), $x + 103, $y + 5.5, 9, 9)
    $sw = TextW $g $r[4] $fSrc
    $sx = $x + $colW - $sw
    $g.DrawString($r[4], $fSrc, $grey, $sx, $y + 3.5, [System.Drawing.StringFormat]::GenericTypographic)
    [void](Line $g $r[3] $fHead $white ($x + 117) ($y + 1.5) ($sx - 8 - ($x + 117)) "rhead$($r[0])")
    $y += $rowH
  }
  $y += 5
  $colY[$c] = $y
}

# ---------- bottom band: coverage map (left), excluded list and legend (right) ----------
$by = [math]::Max($colY[0], $colY[1]) + 2
$mapX = $M; $mapW = 400; $mapY = $by + 16; $mapH = $H - 12 - $mapY
[void](Line $g "COVERAGE  $dot  stories per region" (F 11.5 'Bold') $yellow ($M + 2) $by 390 'mapTitle')
$g.FillPath((Br '#13233D'), (RoundRect $mapX $mapY $mapW $mapH 10))
$lon0 = -130; $lon1 = 160; $lat0 = 74; $lat1 = -42
function MX([float]$lon) { $script:mapX + ($lon - $script:lon0) / ($script:lon1 - $script:lon0) * $script:mapW }
function MY([float]$lat) { $script:mapY + ($script:lat0 - $lat) / ($script:lat0 - $script:lat1) * $script:mapH }
function Land([float[]]$ll) {
  $xy = @()
  for ($i = 0; $i -lt $ll.Length; $i += 2) { $xy += (MX $ll[$i]); $xy += (MY $ll[$i + 1]) }
  $g.FillPolygon((Br '#2C4166'), (Pts $xy))
}
$g.SetClip((RoundRect $mapX $mapY $mapW $mapH 10))
Land @(-168,66, -160,71, -140,70, -120,72, -95,74, -80,73, -62,60, -55,52, -66,45, -75,38, -81,31, -80,25, -82,29, -90,30, -97,26, -97,21, -90,21, -87,15, -83,9, -78,8, -85,12, -92,15, -105,20, -110,24, -117,33, -124,40, -125,48, -135,58, -150,60, -165,60)
Land @(-55,82, -25,83, -20,72, -40,62, -52,65, -58,76)
Land @(-78,8, -60,10, -50,0, -35,-6, -40,-22, -48,-28, -58,-38, -65,-48, -70,-55, -75,-50, -72,-30, -70,-18, -80,-5, -80,2)
Land @(-84,22, -78,23, -74,20, -80,21)
Land @(-10,36, -9,43, -2,44, -5,48, 2,51, 8,54, 10,58, 5,62, 15,69, 28,71, 40,67, 60,68, 60,50, 50,45, 40,41, 28,41, 26,38, 22,37, 18,40, 12,44, 8,44, 3,42, -5,36)
Land @(-6,50, 2,51, -2,56, -5,58, -3,55)
Land @(60,68, 80,73, 105,78, 140,72, 170,70, 180,66, 170,60, 160,52, 140,55, 135,43, 128,35, 122,40, 120,30, 110,20, 108,11, 104,2, 100,8, 98,16, 92,22, 80,8, 72,20, 66,25, 57,25, 52,28, 48,30, 56,24, 58,20, 52,15, 44,12, 40,20, 35,28, 35,33, 36,36, 28,41, 40,41, 50,45, 60,50)
Land @(-17,21, -10,30, -5,36, 10,37, 20,32, 32,31, 35,28, 43,12, 51,12, 45,2, 40,-10, 40,-15, 35,-25, 20,-35, 15,-28, 12,-15, 13,-5, 9,4, -5,5, -15,10, -17,15)
Land @(44,-25, 50,-15, 48,-25)
Land @(114,-22, 122,-17, 130,-12, 137,-12, 142,-11, 146,-19, 153,-26, 150,-37, 140,-38, 132,-32, 118,-35, 115,-34)
Land @(95,5, 106,-6, 100,-1)
Land @(109,1, 117,7, 119,0, 116,-4, 110,-3)
Land @(131,-1, 141,-3, 150,-10, 141,-9, 137,-5)
Land @(105,-6, 114,-8, 106,-7)
Land @(130,31, 136,34, 141,36, 142,43, 140,41, 135,35)
Land @(120,18, 122,18, 124,12, 126,7, 122,8)
# story locations
$spots = @(@(138.9,-4.1), @(56.3,26.6), @(35,31.8), @(-77,38.9), @(-74,40.7), @(2.3,48.9), @(43.3,54.9), @(30.5,50.4),
  @(6.1,46.2), @(-0.1,51.5), @(16.4,48.2), @(127,37.5), @(69.2,41.3), @(114.2,22.3), @(44.4,33.3), @(121,14.6), @(96.2,16.8),
  @(51.4,35.7), @(34.4,31.5), @(-82.4,23.1), @(-56.2,-34.9), @(-47.9,-15.8), @(45.3,2.0), @(47.5,-18.9), @(-17.4,14.7),
  @(151.2,-33.9), @(4.8,45.7))
foreach ($p in $spots) { $g.FillEllipse($yellow, (MX $p[0]) - 3, (MY $p[1]) - 3, 6, 6) }
# region count labels
$fReg = F 10.5 'Bold'
foreach ($c in @(@('N. AMERICA  4', -128, 58), @('EUROPE  8', -26, 70), @('ASIA & MIDEAST  12', 66, 66), @('AFRICA  3', -2, 6),
                 @('S. AMERICA  2', -112, -12), @('OCEANIA  1', 106, -24))) {
  $tw2 = TextW $g $c[0] $fReg
  $lx = MX $c[1]; $lyy = MY $c[2]
  $g.FillPath((Br '#0E1726'), (RoundRect ($lx - 4) ($lyy - 2) ($tw2 + 8) 16 7))
  $g.DrawString($c[0], $fReg, $white, $lx, $lyy, [System.Drawing.StringFormat]::GenericTypographic)
}
$g.ResetClip()

# right: excluded stories with their real dates
$rx = $M + $mapW + 14; $rw = $W - $M - $rx
$oy = $by; $rowE = 15.5
$left = @(
  "Kendari hoax arrests $ndash Thu 3 Dec", "Kyiv strikes, 13 killed $ndash 2-3 Dec",
  "Gonz${aacute}lez back in Venezuela $ndash Thu 3 Dec", "Argentina chemical plant fire $ndash Wed 2 Dec",
  "UBS: 3,302 billionaires $ndash Thu 3 Dec", "Canada fast-track bill passed $ndash Thu 3 Dec",
  "WMO record El Ni$([char]0x00F1)o warning $ndash Thu 3 Dec", "Russia summoned UK, French envoys $ndash Thu 3",
  "UNESCO listed Algeria's zellige $ndash Thu 3 Dec", "Japan overseas gay-marriage ruling $ndash Tue 1",
  "Ethiopia presidency vote $ndash Thu 3 Dec", "Gambia presidential vote $ndash Sat 5 Dec"
)
$rowsE = [math]::Ceiling($left.Count / 2)
$oh = 26 + $rowsE * $rowE + 4
$g.DrawPath((Pn '#E8752A' 1.5), (RoundRect $rx $oy $rw $oh 8))
[void](Line $g "EXCLUDED $mdash NOT 4 DEC (real date shown)" (F 11.5 'Bold') (Br '#F5A25D') ($rx + 10) ($oy + 6) ($rw - 20) 'loTitle')
$lcw = ($rw - 20) / 2
for ($i = 0; $i -lt $left.Count; $i++) {
  $x = $rx + 10 + ($i % 2) * $lcw; $yy = $oy + 25 + [math]::Floor($i / 2) * $rowE
  [void](Line $g $left[$i] (F 10.5) $soft $x $yy ($lcw - 4) "lo$i")
}
# legend
$gy = $oy + $oh + 8
[void](Line $g "STATUS LABELS  $dot  every story is past tense: what happened, or was first reported, on 4 Dec" (F 10.5 'Bold') $yellow $rx $gy $rw 'legTitle')
$legend = @(@('CONFIRMED', 'reported as fact by 2+ outlets'), @('OFFICIAL', "an authority's data or ruling"),
            @('REPORTED', 'one outlet or aid agency report'), @('CLAIM', "one side's word, not verified"))
for ($i = 0; $i -lt 4; $i++) {
  $x = $rx + ($i % 2) * ($rw / 2); $y = $gy + 19 + [math]::Floor($i / 2) * 19
  $cw2 = Chip $g $legend[$i][0] $x $y
  [void](Line $g $legend[$i][1] (F 10.5) $soft ($x + $cw2 + 6) ($y + 1.5) ($rw / 2 - $cw2 - 10) "leg$i")
}
$fy = $gy + 19 + 2 * 19 + 6

$g.Dispose()
# Refuse to write an image in which any text did not fit (all problems listed at once).
if ($script:fitErrors.Count -gt 0) { throw ("Text does not fit:`n" + ($script:fitErrors -join "`n")) }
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
