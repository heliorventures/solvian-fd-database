@echo off
REM Kabinator Database Migration Script (Windows Batch)
REM This script runs Liquibase migrations

setlocal enabledelayedexpansion

echo Kabinator Database Migration Script
echo =====================================

REM Check if liquibase.properties exists
if not exist "liquibase.properties" (
    echo Error: liquibase.properties file not found!
    echo Please ensure you are running this script from the project root directory.
    pause
    exit /b 1
)

REM Check if lib directory exists
if not exist "lib" (
    echo Error: lib directory not found!
    echo Please run setup.ps1 first to create the lib directory.
    pause
    exit /b 1
)

REM Check if JDBC driver exists
set "driverFound=false"
for %%f in (lib\*.jar) do set "driverFound=true"

if "%driverFound%"=="false" (
    echo Error: No JDBC driver found in lib directory!
    echo Please download SQL Server JDBC driver and place it in the lib directory.
    pause
    exit /b 1
)

REM Get command line arguments
set "command=update"
set "dryRun=false"
set "verbose=false"

:parseArgs
if "%1"=="" goto :execute
if "%1"=="--dry-run" set "dryRun=true"
if "%1"=="--verbose" set "verbose=true"
if "%1"=="--command" (
    set "command=%2"
    shift
)
shift
goto :parseArgs

:execute
REM Determine the command to run
if "%dryRun%"=="true" (
    if "%command%"=="update" set "liquibaseCommand=updateSQL"
    echo Dry run mode: Will generate SQL without executing
) else (
    set "liquibaseCommand=%command%"
)

REM Build the full command
set "fullCommand=liquibase %liquibaseCommand%"
if "%verbose%"=="true" set "fullCommand=%fullCommand% --logLevel=DEBUG"

echo Executing: %fullCommand%
echo.

REM Execute the command
%fullCommand%

if %ERRORLEVEL% EQU 0 (
    echo.
    echo Migration completed successfully!
    if "%dryRun%"=="true" (
        echo SQL script generated. Review the output above before applying changes.
    )
) else (
    echo.
    echo Migration failed with exit code: %ERRORLEVEL%
    pause
    exit /b %ERRORLEVEL%
)

echo.
echo Migration script completed.
pause
