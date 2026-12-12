# Executes all EKEN DBMS SQL scripts sequentially against local MySQL 8.0
# and captures verified execution outputs into execution_output.txt

param(
  [string]$MysqlUser = "root",
  [string]$MysqlHost = "localhost",
  [int]$MysqlPort = 3306
)

$mysqlExe = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
if (-not (Test-Path $mysqlExe)) {
  Write-Error "mysql.exe not found at $mysqlExe"
  exit 1
}

$securePwd = Read-Host "Enter MySQL password for '$MysqlUser'" -AsSecureString
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePwd)
$plainPwd = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
[System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

$env:MYSQL_PWD = $plainPwd
$dbDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$outFile = Join-Path $dbDir "execution_output.txt"

"" | Out-File -FilePath $outFile -Encoding utf8

function Run-SqlFile($fileName, [switch]$Force) {
  $path = Join-Path $dbDir $fileName
  "============================================================================" | Out-File $outFile -Append -Encoding utf8
  "FILE: $fileName" | Out-File $outFile -Append -Encoding utf8
  "============================================================================" | Out-File $outFile -Append -Encoding utf8

  $argsList = @("-h", $MysqlHost, "-P", $MysqlPort, "-u", $MysqlUser, "--table")
  if ($Force) { $argsList += "--force" }

  Get-Content $path -Raw | & $mysqlExe @argsList 2>&1 | Out-File $outFile -Append -Encoding utf8
  if (-not $Force -and $LASTEXITCODE -ne 0) {
    Write-Error "Execution failed on $fileName (exit code $LASTEXITCODE). Check $outFile."
    $env:MYSQL_PWD = $null
    exit $LASTEXITCODE
  }
}

try {
  Write-Host "1/5 Running 01_schema.sql..."
  Run-SqlFile "01_schema.sql"

  Write-Host "2/5 Running 02_seed_data.sql..."
  Run-SqlFile "02_seed_data.sql"

  Write-Host "3/5 Running 03_procedural_sql.sql..."
  Run-SqlFile "03_procedural_sql.sql"

  Write-Host "4/5 Running 04_queries_usecases.sql..."
  Run-SqlFile "04_queries_usecases.sql"

  Write-Host "5/5 Running 05_trigger_exception_tests.sql (intentional error guard tests)..."
  Run-SqlFile "05_trigger_exception_tests.sql" -Force

  Write-Host "All scripts executed! Verified outputs saved to: $outFile"
}
finally {
  $env:MYSQL_PWD = $null
}
