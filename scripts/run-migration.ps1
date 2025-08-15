# Kabinator Database Migration Script
# This script runs Liquibase migrations with proper error handling

param(
    [string]$Command = "update",
    [switch]$DryRun = $false,
    [switch]$Verbose = $false
)

Write-Host "Kabinator Database Migration Script" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green

# Check if liquibase.properties exists
if (!(Test-Path "liquibase.properties")) {
    Write-Host "Error: liquibase.properties file not found!" -ForegroundColor Red
    Write-Host "Please ensure you are running this script from the project root directory." -ForegroundColor Yellow
    exit 1
}

# Check if lib directory exists
if (!(Test-Path "lib")) {
    Write-Host "Error: lib directory not found!" -ForegroundColor Red
    Write-Host "Please run setup.ps1 first to create the lib directory." -ForegroundColor Yellow
    exit 1
}

# Check if JDBC driver exists
$driverFiles = Get-ChildItem "lib" -Filter "*.jar"
if ($driverFiles.Count -eq 0) {
    Write-Host "Error: No JDBC driver found in lib directory!" -ForegroundColor Red
    Write-Host "Please download SQL Server JDBC driver and place it in the lib directory." -ForegroundColor Yellow
    exit 1
}

# Determine the command to run
$liquibaseCommand = $Command
if ($DryRun -and $Command -eq "update") {
    $liquibaseCommand = "updateSQL"
    Write-Host "Dry run mode: Will generate SQL without executing" -ForegroundColor Yellow
}

# Build the full command
$fullCommand = "liquibase $liquibaseCommand"
if ($Verbose) {
    $fullCommand += " --logLevel=DEBUG"
}

Write-Host "Executing: $fullCommand" -ForegroundColor Cyan
Write-Host ""

# Execute the command
try {
    $result = Invoke-Expression $fullCommand 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "`nMigration completed successfully!" -ForegroundColor Green
        
        if ($DryRun) {
            Write-Host "SQL script generated. Review the output above before applying changes." -ForegroundColor Yellow
        }
    } else {
        Write-Host "`nMigration failed with exit code: $LASTEXITCODE" -ForegroundColor Red
        Write-Host "Error output:" -ForegroundColor Red
        Write-Host $result -ForegroundColor Red
        exit $LASTEXITCODE
    }
} catch {
    Write-Host "`nError executing Liquibase command:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

Write-Host "`nMigration script completed." -ForegroundColor Green
