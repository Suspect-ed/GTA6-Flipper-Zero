@echo off
set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:SELF); iex $t.Substring($t.LastIndexOf('#PS#')+4)"
pause
exit /b
#PS#
function Ask($what) { (Read-Host $what).Trim().Trim('"') }
try {
  Write-Host "Flipper Zero uninstaller. Close the game first." -ForegroundColor Cyan
  if ((Ask "Remove the Flipper Zero mod? (Y/N)") -notmatch '^y') { return }
  $mods = "$env:LOCALAPPDATA\VODKA\mods"
  if (-not (Test-Path (Join-Path $mods "scripts\flipper_zero"))) { $mods = Ask "Drag VODKA's mods folder here and press Enter" }
  $dir = Join-Path $mods "scripts\flipper_zero"
  if (-not (Test-Path -LiteralPath $dir)) { throw "The mod was not found there." }
  Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction Stop
  Write-Host "Removed. ViceHook was left in place." -ForegroundColor Green
} catch {
  Write-Host "Stopped: $($_.Exception.Message)" -ForegroundColor Red
}
