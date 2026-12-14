# fix-icons.ps1
# Replaces every emoji in index.html with a professional SVG icon.
# Run from the folder that contains index.html:
#   powershell -ExecutionPolicy Bypass -File fix-icons.ps1

$file = "portfolio.html"

if (-not (Test-Path $file)) {
    Write-Host "Cannot find $file in this folder. Open the terminal in your project folder first." -ForegroundColor Red
    exit 1
}

$path = (Resolve-Path $file).Path
Copy-Item $path "$path.bak" -Force
$utf8 = New-Object System.Text.UTF8Encoding $false
$html = [System.IO.File]::ReadAllText($path, $utf8)

function E($cp) { [char]::ConvertFromUtf32($cp) }

# ---------------------------------------------------------
# 1. SVG sprite (added once, right after <body>)
# ---------------------------------------------------------
$sprite = @'
    <svg xmlns="http://www.w3.org/2000/svg" style="display: none">
      <symbol id="i-trash" viewBox="0 0 24 24"><polyline points="3 6 5 6 21 6"/><path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/><path d="M10 11v6M14 11v6"/><path d="M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2"/></symbol>
      <symbol id="i-tv" viewBox="0 0 24 24"><rect x="2" y="7" width="20" height="13" rx="2"/><polyline points="8 2 12 6 16 2"/></symbol>
      <symbol id="i-globe" viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/></symbol>
      <symbol id="i-cap" viewBox="0 0 24 24"><path d="M22 10L12 5 2 10l10 5 10-5z"/><path d="M6 12v5c0 1.5 3 3 6 3s6-1.5 6-3v-5"/><path d="M22 10v6"/></symbol>
      <symbol id="i-book" viewBox="0 0 24 24"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></symbol>
      <symbol id="i-school" viewBox="0 0 24 24"><path d="M3 21h18"/><path d="M5 21V8l7-5 7 5v13"/><path d="M9 21v-6h6v6"/></symbol>
      <symbol id="i-trophy" viewBox="0 0 24 24"><path d="M8 21h8"/><path d="M12 17v4"/><path d="M7 4h10v5a5 5 0 0 1-10 0V4z"/><path d="M17 5h3v2a3 3 0 0 1-3 3"/><path d="M7 5H4v2a3 3 0 0 0 3 3"/></symbol>
      <symbol id="i-award" viewBox="0 0 24 24"><circle cx="12" cy="8" r="7"/><polyline points="8.21 13.89 7 23 12 20 17 23 15.79 13.88"/></symbol>
      <symbol id="i-terminal" viewBox="0 0 24 24"><polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/></symbol>
      <symbol id="i-code" viewBox="0 0 24 24"><polyline points="16 18 22 12 16 6"/><polyline points="8 6 2 12 8 18"/></symbol>
      <symbol id="i-phone" viewBox="0 0 24 24"><rect x="5" y="2" width="14" height="20" rx="2"/><line x1="12" y1="18" x2="12.01" y2="18"/></symbol>
      <symbol id="i-chart" viewBox="0 0 24 24"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></symbol>
      <symbol id="i-mail" viewBox="0 0 24 24"><path d="M4 4h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2z"/><polyline points="22,6 12,13 2,6"/></symbol>
      <symbol id="i-pin" viewBox="0 0 24 24"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></symbol>
      <symbol id="i-github" viewBox="0 0 24 24"><path d="M9 19c-5 1.5-5-2.5-7-3m14 6v-3.87a3.37 3.37 0 0 0-.94-2.61c3.14-.35 6.44-1.54 6.44-7A5.44 5.44 0 0 0 20 4.77 5.07 5.07 0 0 0 19.91 1S18.73.65 16 2.48a13.38 13.38 0 0 0-7 0C6.27.65 5.09 1 5.09 1A5.07 5.07 0 0 0 5 4.77a5.44 5.44 0 0 0-1.5 3.78c0 5.42 3.3 6.61 6.44 7A3.37 3.37 0 0 0 9 18.13V22"/></symbol>
    </svg>
'@

if (-not $html.Contains('id="i-code"')) {
    $html = $html.Replace('<body>', "<body>`r`n" + $sprite)
    Write-Host "Added SVG sprite." -ForegroundColor Green
} else {
    Write-Host "SVG sprite already present, skipped." -ForegroundColor Yellow
}

# ---------------------------------------------------------
# 2. Icon CSS (added once, right before </style>)
# ---------------------------------------------------------
$css = @'

      /* =========================================================
           SVG ICONS
        ========================================================== */

      .icon {
        width: 1em;
        height: 1em;
        display: block;
        fill: none;
        stroke: currentColor;
        stroke-width: 1.8;
        stroke-linecap: round;
        stroke-linejoin: round;
      }

      .project-symbol {
        display: flex;
        align-items: center;
        justify-content: center;
      }
      .project-symbol .icon { width: 55px; height: 55px; }

      .education-icon { color: #a5b4fc; }
      .education-icon .icon { width: 30px; height: 30px; }

      .certificate-icon { color: #a5b4fc; }
      .certificate-icon .icon { width: 32px; height: 32px; }

      .cert-badge { color: #a5b4fc; }
      .cert-badge .icon { width: 22px; height: 22px; }

      .service-icon { display: flex; justify-content: center; color: #818cf8; }
      .service-icon .icon { width: 38px; height: 38px; }

      .contact-icon .icon { width: 20px; height: 20px; }
      .social-links a .icon { width: 18px; height: 18px; }
'@

if (-not [regex]::IsMatch($html, '\.icon\s*\{')) {
    $html = $html.Replace('</style>', $css + "`r`n    </style>")
    Write-Host "Added icon CSS." -ForegroundColor Green
} else {
    Write-Host "Icon CSS already present, skipped." -ForegroundColor Yellow
}

# ---------------------------------------------------------
# 3. Replace each emoji (class, emoji code point, icon id)
# ---------------------------------------------------------
$map = @(
    @("project-symbol",   0x1F5D1, "i-trash"),
    @("project-symbol",   0x1F4FA, "i-tv"),
    @("project-symbol",   0x1F310, "i-globe"),
    @("education-icon",   0x1F393, "i-cap"),
    @("education-icon",   0x1F4D8, "i-book"),
    @("education-icon",   0x1F3EB, "i-school"),
    @("certificate-icon", 0x1F3C6, "i-trophy"),
    @("cert-badge",       0x1F3C5, "i-award"),
    @("cert-badge",       0x1F427, "i-terminal"),
    @("service-icon",     0x1F4BB, "i-code"),
    @("service-icon",     0x1F4F1, "i-phone"),
    @("service-icon",     0x1F4CA, "i-chart"),
    @("service-icon",     0x1F310, "i-globe"),
    @("contact-icon",     0x2709,  "i-mail"),
    @("contact-icon",     0x1F4CD, "i-pin")
)

foreach ($m in $map) {
    $emoji = [regex]::Escape((E $m[1]))
    $pattern = '(<div class="' + $m[0] + '">)\s*' + $emoji + '\uFE0F?\s*(</div>)'
    $replacement = '$1<svg class="icon"><use href="#' + $m[2] + '"/></svg>$2'
    $html = [regex]::Replace($html, $pattern, $replacement)
}

# GitHub "GH" text -> GitHub icon (contact section and footer)
$gh = '$1<svg class="icon"><use href="#i-github"/></svg>$2'
$html = [regex]::Replace($html, '(<div class="contact-icon">)\s*GH\s*(</div>)', $gh)
$html = [regex]::Replace($html, '(aria-label="GitHub"\s*>)\s*GH\s*(</a>)', $gh)

# Footer email envelope -> mail icon
$envelope = [regex]::Escape((E 0x2709))
$html = [regex]::Replace(
    $html,
    '(aria-label="Email"\s*>)\s*' + $envelope + '\uFE0F?\s*(</a>)',
    '$1<svg class="icon"><use href="#i-mail"/></svg>$2'
)

[System.IO.File]::WriteAllText($path, $html, $utf8)

# ---------------------------------------------------------
# 4. Report anything that is still an emoji
# ---------------------------------------------------------
$left = [regex]::Matches($html, '[\uD800-\uDBFF][\uDC00-\uDFFF]')
Write-Host ""
if ($left.Count -eq 0) {
    Write-Host "Done. No emojis left in $file. A backup was saved as $file.bak" -ForegroundColor Green
} else {
    Write-Host "Done, but $($left.Count) emoji(s) are still in the file:" -ForegroundColor Yellow
    $left | ForEach-Object { Write-Host "  " $_.Value }
    Write-Host "Tell me which sections they are in and I will fix them."
}
