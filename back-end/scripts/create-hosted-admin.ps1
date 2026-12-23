$ErrorActionPreference = 'Stop'

function Read-SecureText([string]$Prompt) {
  $secure = Read-Host $Prompt -AsSecureString
  $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
  try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer) }
  finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer) }
}

$connectionString = Read-SecureText 'Supabase PostgreSQL connection string (input hidden)'
$adminPassword = Read-SecureText 'New cloud demo Admin password (input hidden)'
$databaseUri = [Uri]$connectionString
if ($databaseUri.Scheme -notin @('postgres', 'postgresql') -or $databaseUri.Host -in @('localhost', '127.0.0.1', '::1')) {
  throw 'Stopped: only a remote PostgreSQL URL is accepted; local databases are blocked.'
}
$adminEmail = Read-Host 'Cloud demo Admin email (@tvu.edu.vn)'
if ($adminEmail -notmatch '^[^@\s]+@tvu\.edu\.vn$') { throw 'Admin email must use @tvu.edu.vn.' }
if ($adminPassword.Length -lt 8) { throw 'Admin password must have at least 8 characters.' }
$confirmation = Read-Host "Target host is $($databaseUri.Host). Type CREATE-CLOUD-ADMIN"
if ($confirmation -cne 'CREATE-CLOUD-ADMIN') { throw 'Cancelled; no account was created.' }

$env:DATABASE_URL = $connectionString
$env:DATABASE_SSL = 'true'
$env:ADMIN_EMAIL = $adminEmail
$env:ADMIN_PASSWORD = $adminPassword
try {
  Push-Location $PSScriptRoot/..
  npm.cmd run tao-admin
  if ($LASTEXITCODE -ne 0) { throw 'Cloud Admin creation failed.' }
}
finally {
  Pop-Location
  Remove-Item Env:DATABASE_URL,Env:DATABASE_SSL,Env:ADMIN_EMAIL,Env:ADMIN_PASSWORD -ErrorAction SilentlyContinue
  $connectionString = $null
  $adminPassword = $null
}
