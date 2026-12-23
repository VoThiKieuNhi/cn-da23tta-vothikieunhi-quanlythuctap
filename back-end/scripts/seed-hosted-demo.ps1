$ErrorActionPreference = 'Stop'

function Read-SecureText([string]$Prompt) {
  $secure = Read-Host $Prompt -AsSecureString
  $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
  try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer) }
  finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer) }
}

$connectionString = Read-SecureText 'Supabase PostgreSQL connection string (input hidden)'
$storageKey = Read-SecureText 'Supabase service-role key (input hidden)'
$storageUrl = Read-Host 'Supabase project URL'
$databaseUri = [Uri]$connectionString
if ($databaseUri.Scheme -notin @('postgres', 'postgresql') -or $databaseUri.Host -in @('localhost', '127.0.0.1', '::1')) {
  throw 'Stopped: only a remote PostgreSQL URL is accepted; local databases are blocked.'
}
if ([string]::IsNullOrWhiteSpace($storageUrl) -or [string]::IsNullOrWhiteSpace($storageKey)) {
  throw 'Stopped: Supabase Storage URL and service key are required.'
}
$confirmation = Read-Host "Target host is $($databaseUri.Host). Type SEED-DEMO to add synthetic demo data"
if ($confirmation -cne 'SEED-DEMO') { throw 'Cancelled; no seed was run.' }

$env:DATABASE_URL = $connectionString
$env:DATABASE_SSL = 'true'
$env:HOSTED_DEMO_SEED = 'true'
$env:SUPABASE_URL = $storageUrl
$env:SUPABASE_SERVICE_ROLE_KEY = $storageKey
$env:SUPABASE_STORAGE_BUCKET = 'internship-files'
try {
  Push-Location $PSScriptRoot/..
  npm.cmd run seed:public-reference
  if ($LASTEXITCODE -ne 0) { throw 'Public reference seed failed.' }
  npm.cmd run seed:realistic-data
  if ($LASTEXITCODE -ne 0) { throw 'Synthetic hosted demo seed failed.' }
  npm.cmd run seed:reference-forms
  if ($LASTEXITCODE -ne 0) { throw 'Reference form seed failed.' }
}
finally {
  Pop-Location
  Remove-Item Env:DATABASE_URL,Env:DATABASE_SSL,Env:HOSTED_DEMO_SEED,Env:SUPABASE_URL,Env:SUPABASE_SERVICE_ROLE_KEY,Env:SUPABASE_STORAGE_BUCKET -ErrorAction SilentlyContinue
  $connectionString = $null
  $storageKey = $null
}
