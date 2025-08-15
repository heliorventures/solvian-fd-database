# Kabinator Database Liquibase Setup Script
# This script helps set up the Liquibase project environment

param(
    [string]$LiquibaseVersion = "4.20.0",
    [string]$DriverVersion = "12.4.0"
)

Write-Host "Setting up Kabinator Database Liquibase Project..." -ForegroundColor Green

# Create lib directory if it doesn't exist
if (!(Test-Path "lib")) {
    New-Item -ItemType Directory -Path "lib"
    Write-Host "Created lib directory" -ForegroundColor Yellow
}

# Check if JDBC driver exists
$driverPath = "lib/mssql-jdbc-$DriverVersion.jre11.jar"
if (!(Test-Path $driverPath)) {
    Write-Host "SQL Server JDBC driver not found at $driverPath" -ForegroundColor Yellow
    Write-Host "Please download the driver from: https://docs.microsoft.com/en-us/sql/connect/jdbc/download-microsoft-jdbc-driver-for-sql-server" -ForegroundColor Cyan
    Write-Host "And place it in the lib directory with the name: mssql-jdbc-$DriverVersion.jre11.jar" -ForegroundColor Cyan
} else {
    Write-Host "SQL Server JDBC driver found" -ForegroundColor Green
}

# Check if Liquibase is installed
try {
    $liquibaseVersion = liquibase --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Liquibase is installed: $liquibaseVersion" -ForegroundColor Green
    } else {
        Write-Host "Liquibase is not installed or not in PATH" -ForegroundColor Red
        Write-Host "Please install Liquibase from: https://www.liquibase.org/download" -ForegroundColor Cyan
    }
} catch {
    Write-Host "Liquibase is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Liquibase from: https://www.liquibase.org/download" -ForegroundColor Cyan
}

# Check Java installation
try {
    $javaVersion = java -version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Java is installed" -ForegroundColor Green
    } else {
        Write-Host "Java is not installed or not in PATH" -ForegroundColor Red
        Write-Host "Please install Java 8 or higher" -ForegroundColor Cyan
    }
} catch {
    Write-Host "Java is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Java 8 or higher" -ForegroundColor Cyan
}

Write-Host "`nSetup complete!" -ForegroundColor Green
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Ensure SQL Server JDBC driver is in lib directory" -ForegroundColor White
Write-Host "2. Install Liquibase if not already installed" -ForegroundColor White
Write-Host "3. Test connection with: liquibase status" -ForegroundColor White
Write-Host "4. Apply changes with: liquibase update" -ForegroundColor White
