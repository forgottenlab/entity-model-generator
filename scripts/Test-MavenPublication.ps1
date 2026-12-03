#Requires -Version 7.2
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $OutputDirectory
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$root = Split-Path -Parent $PSScriptRoot
$output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
$rootPrefix = $root + [IO.Path]::DirectorySeparatorChar
if (([uri] $output).IsUnc -or (Test-Path -LiteralPath $output) -or
    $output.StartsWith($rootPrefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Use a new output directory outside the EMG checkout.'
}
$rootPom = Join-Path $root 'pom.xml'
$version = ([xml] (Get-Content -Raw -LiteralPath $rootPom)).project.version
if ($version -cnotmatch '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$') {
    throw 'Use a stable Maven version in the form MAJOR.MINOR.PATCH for this rehearsal.'
}
New-Item -ItemType Directory -Path $output | Out-Null

$logs = Join-Path $output 'logs'
$buildRepo = Join-Path $output 'build-m2'
$staging = Join-Path $output 'staging'
New-Item -ItemType Directory -Path $logs, $staging | Out-Null
# Maven's file wagon can misdecode escaped Unicode paths on Windows.
$stagingUri = ([uri] $staging).GetComponents([UriComponents]::AbsoluteUri, [UriFormat]::SafeUnescaped)
if ($stagingUri -notlike 'file://*') { throw 'Staging must use a file: repository.' }

# Isolate both settings files as well as all local repositories.
$emptySettings = Join-Path $output 'empty-settings.xml'
$consumerSettings = Join-Path $output 'consumer-settings.xml'
'<settings/>' | Set-Content -LiteralPath $emptySettings -Encoding utf8NoBOM
@"
<settings>
  <profiles>
    <profile>
      <id>emg-staging</id>
      <repositories>
        <repository>
          <id>emg-staging</id>
          <url>$([Security.SecurityElement]::Escape($stagingUri))</url>
        </repository>
      </repositories>
    </profile>
  </profiles>
  <activeProfiles><activeProfile>emg-staging</activeProfile></activeProfiles>
</settings>
"@ | Set-Content -LiteralPath $consumerSettings -Encoding utf8NoBOM

function Invoke-LoggedMaven {
    param([string] $Name, [string[]] $Arguments)

    $log = Join-Path $logs "$Name.log"
    $display = 'mvn ' + (($Arguments | ForEach-Object { '"' + $_ + '"' }) -join ' ')
    $display | Set-Content -LiteralPath $log -Encoding utf8NoBOM
    Write-Host "$Name — $display"
    & mvn @Arguments *>> $log
    $code = $LASTEXITCODE
    "exit=$code" | Add-Content -LiteralPath $log -Encoding utf8NoBOM
    if ($code -ne 0) { throw "Maven exited with $code. See $log" }
}

Push-Location $root
try {
    $buildArgs = @('-B', '-ntp', '-gs', $emptySettings, '-s', $emptySettings,
        '-f', $rootPom, "-Dmaven.repo.local=$buildRepo")
    Invoke-LoggedMaven 'toolchain' @('--version')
    Invoke-LoggedMaven 'reactor-deploy' ($buildArgs + @('clean', 'deploy',
        "-DaltReleaseDeploymentRepository=emg-staging::$stagingUri",
        "-DaltSnapshotDeploymentRepository=emg-staging::$stagingUri"))
    Invoke-LoggedMaven 'effective-pom' ($buildArgs + @('help:effective-pom',
        "-Doutput=$(Join-Path $output 'effective-pom.xml')"))

    $groupPath = 'io/github/forgottenlab/emg'
    $published = @("$groupPath/entity-model-generator/$version/entity-model-generator-$version.pom")
    foreach ($module in 'emg-annotations', 'emg-core', 'emg-processor') {
        foreach ($extension in 'pom', 'jar') {
            $published += "$groupPath/$module/$version/$module-$version.$extension"
        }
    }

    $actual = Get-ChildItem -LiteralPath $staging -File -Recurse |
        Where-Object Extension -in '.pom', '.jar' |
        ForEach-Object { [IO.Path]::GetRelativePath($staging, $_.FullName).Replace('\', '/') }
    if (Compare-Object ($published | Sort-Object) ($actual | Sort-Object)) {
        throw "Unexpected staging contents: $($actual -join ', ')"
    }
    $published | Set-Content -LiteralPath (Join-Path $output 'staging-artifacts.txt')

    foreach ($case in 'plain-emg', 'order-emg-first', 'order-lombok-first') {
        $fixture = Join-Path $root "integration-fixtures/$case"
        $profile = @()
        if ($case -ne 'plain-emg') {
            $fixture = Join-Path $root 'integration-fixtures/annotation-processors'
            $profile = @("-P$case")
        }

        $consumer = Join-Path $output $case
        New-Item -ItemType Directory -Path $consumer | Out-Null
        Copy-Item -LiteralPath (Join-Path $fixture 'pom.xml'), (Join-Path $fixture 'src') -Destination $consumer -Recurse
        $consumerPom = Join-Path $consumer 'pom.xml'
        $model = ([xml] (Get-Content -Raw -LiteralPath $consumerPom)).project
        if ($model.parent -or $model.properties.'emg.version' -ne $version) {
            throw "Fixture $case must be standalone and use EMG $version."
        }
        $consumerRepo = Join-Path $consumer 'm2'
        Push-Location $consumer
        try {
            Invoke-LoggedMaven $case (@('-B', '-gs', $emptySettings, '-s', $consumerSettings,
                '-f', $consumerPom, "-Dmaven.repo.local=$consumerRepo", 'clean', 'compile') + $profile)
        } finally {
            Pop-Location
        }

        foreach ($artifact in $published) {
            $cached = Join-Path $consumerRepo $artifact
            $marker = Join-Path (Split-Path -Parent $cached) '_remote.repositories'
            $entry = "$(Split-Path -Leaf $cached)>emg-staging="
            if ((Select-String -LiteralPath $marker -SimpleMatch $entry -Quiet) -ne $true) {
                throw "Fixture $case did not resolve $artifact from $stagingUri."
            }
            $hash = (Get-FileHash -LiteralPath $cached -Algorithm SHA256).Hash
            if ($hash -ne (Get-FileHash -LiteralPath (Join-Path $staging $artifact) -Algorithm SHA256).Hash) {
                throw "Fixture $case did not receive the staged bytes for $artifact."
            }
            "$case $entry $hash" | Add-Content -LiteralPath (Join-Path $output 'consumer-provenance.txt')
        }
    }
} finally {
    Pop-Location
}

Write-Host "Local Maven publication rehearsal passed. Evidence: $output"
