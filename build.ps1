<#
.SYNOPSIS
Builds, tests and packs the SpecSync plugins.

.DESCRIPTION
For each selected plugin folder: builds its solution (*.slnx), runs its test projects (*.Tests.csproj) and
creates the NuGet package of the plugin into the output folder. Plugins that are provided as source code only
(IsPackable is false in the plugin project) are built and tested, but not packed.

.PARAMETER Plugin
The plugins to process, by folder name (e.g. mstest-test-source-plugin) or package ID (e.g. SpecSync.Plugin.MsTestTestSource).
All plugins when omitted.

.PARAMETER Configuration
The build configuration. Default: Release.

.PARAMETER VersionSuffix
The version suffix of the packages (e.g. 'local' or 'preview1'). Use an empty string for a release version.
When omitted, the version suffix of the plugin project applies ('local').

.PARAMETER OutputDir
The folder of the created NuGet packages. Default: artifacts in the repository root.

.PARAMETER SkipTests
Do not run the tests.

.PARAMETER SkipPack
Do not create the NuGet packages (the release pipeline packs the plugin itself, with its SBOM).

.EXAMPLE
./build.ps1 -Plugin mstest-test-source-plugin -VersionSuffix ''
#>
[CmdletBinding()]
param (
  [string[]]$Plugin,
  [string]$Configuration = 'Release',
  [AllowEmptyString()][string]$VersionSuffix,
  [string]$OutputDir = (Join-Path $PSScriptRoot 'artifacts'),
  [switch]$SkipTests,
  [switch]$SkipPack
)

$ErrorActionPreference = 'Stop'

function Invoke-DotNet([string]$description) {
  Write-Host "> dotnet $($args -join ' ')"
  & dotnet @args
  if ($LASTEXITCODE -ne 0) { throw "Failed: $description (exit code $LASTEXITCODE)" }
}

function Get-PluginInfo([IO.DirectoryInfo]$folder) {
  $projects = @(Get-ChildItem $folder.FullName -Recurse -Filter 'SpecSync.Plugin.*.csproj' |
    Where-Object { $_.Name -notlike '*.Tests.csproj' -and $_.FullName -notmatch '[\\/](bin|obj|SampleProject)[\\/]' })
  if ($projects.Count -ne 1) { return $null }
  [PSCustomObject]@{
    Folder       = $folder
    Solution     = Get-ChildItem $folder.FullName -Filter '*.slnx' | Select-Object -First 1
    Project      = $projects[0]
    PackageId    = $projects[0].BaseName
    TestProjects = @(Get-ChildItem $folder.FullName -Recurse -Filter '*.Tests.csproj' |
      Where-Object { $_.FullName -notmatch '[\\/](bin|obj|SampleProject)[\\/]' })
  }
}

$allPlugins = @(Get-ChildItem $PSScriptRoot -Directory | ForEach-Object { Get-PluginInfo $_ } | Where-Object { $_ })
$selected = if ($Plugin) {
  foreach ($name in $Plugin) {
    $match = $allPlugins | Where-Object { $_.Folder.Name -eq $name -or $_.PackageId -eq $name }
    if (-not $match) { throw "Unknown plugin: '$name'. Known plugins: $($allPlugins.Folder.Name -join ', ')" }
    $match
  }
} else { $allPlugins }

$buildProperties = @()
if ($PSBoundParameters.ContainsKey('VersionSuffix')) { $buildProperties += "-p:VersionSuffix=$VersionSuffix" }

New-Item -ItemType Directory -Force $OutputDir | Out-Null

foreach ($p in $selected) {
  Write-Host "*** $($p.PackageId) ($($p.Folder.Name))" -ForegroundColor Cyan

  $buildTarget = if ($p.Solution) { $p.Solution.FullName } else { $p.Project.FullName }
  Invoke-DotNet "building $($p.PackageId)" build $buildTarget -c $Configuration '-p:GeneratePackageOnBuild=false' @buildProperties

  if (-not $SkipTests) {
    foreach ($testProject in $p.TestProjects) {
      Invoke-DotNet "testing $($testProject.BaseName)" test $testProject.FullName -c $Configuration --no-build
    }
  }

  if ($SkipPack) { continue }
  $isPackable = & dotnet msbuild $p.Project.FullName '-getProperty:IsPackable' "-p:Configuration=$Configuration"
  if ($isPackable -eq 'false') {
    Write-Host "$($p.PackageId) is provided as source code only (IsPackable is false): no package created."
    continue
  }
  Invoke-DotNet "packing $($p.PackageId)" pack $p.Project.FullName -c $Configuration --no-build -o $OutputDir @buildProperties
}
