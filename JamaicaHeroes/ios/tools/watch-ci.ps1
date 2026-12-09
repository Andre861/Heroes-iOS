$ErrorActionPreference = "Continue"
$runId = "48385141813"
$deadline = (Get-Date).AddMinutes(55)
while ((Get-Date) -lt $deadline) {
  $j = gh run view $runId --repo Andre861/Heroes-iOS --json status,conclusion 2>$null | ConvertFrom-Json
  if ($j.status -eq "completed") { break }
  Start-Sleep -Seconds 45
}
if ($j.conclusion -ne "success") { Write-Output "CI concluded: $($j.conclusion)"; exit 1 }
$dest = "C:\Users\Admin\Projects\Heroes\JamaicaHeroes\ios\dist"
New-Item -ItemType Directory -Force $dest | Out-Null
gh run download $runId --repo Andre861/Heroes-iOS -n JamaicaHeroes-unsigned-ipa -D $dest
Get-ChildItem $dest | ForEach-Object { Write-Output "ARTIFACT $($_.FullName) $($_.Length)" }
Write-Output "IPA_READY"




