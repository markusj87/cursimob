#!/usr/bin/env pwsh
# Applies the initial Postgres schema for local development.
param(
  [string]$DatabaseUrl = "postgresql://cursimob:cursimob@localhost:5432/cursimob"
)

$ErrorActionPreference = "Stop"
$sql = Join-Path $PSScriptRoot ".." ".." "apps" "api" "drizzle" "0000_init.sql"
Write-Host "Applying $sql to $DatabaseUrl"
psql $DatabaseUrl -f $sql
