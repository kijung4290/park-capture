$ErrorActionPreference = 'Stop'
$version = (Get-Item -LiteralPath (Join-Path $PSScriptRoot 'bin\ParkCapture.exe')).VersionInfo.FileVersion -replace '\.0$', ''
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid app version.' }

$compilerDir = Join-Path $PSScriptRoot 'obj\inno-setup-6.7.4'
$compiler = Join-Path $compilerDir 'ISCC.exe'
if (-not (Test-Path -LiteralPath $compiler)) {
    New-Item -ItemType Directory -Path $compilerDir -Force | Out-Null
    $bootstrap = Join-Path $compilerDir 'innosetup-6.7.4.exe'
    Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/jrsoftware/issrc/releases/download/is-6_7_4/innosetup-6.7.4.exe' -OutFile $bootstrap
    $expectedHash = 'a549929319f9120716677c685535ca4671e4b937b5fdc87e2585f32d8eb30e8c'
    if ((Get-FileHash -LiteralPath $bootstrap -Algorithm SHA256).Hash -ne $expectedHash) { throw 'Unexpected Inno Setup download hash.' }
    $compilerProcess = Start-Process -FilePath $bootstrap -ArgumentList (
        '/PORTABLE=1 /CURRENTUSER /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /DIR="' + $compilerDir + '"'
    ) -Wait -PassThru
    if ($compilerProcess.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $compiler)) { throw 'Could not install the Inno Setup compiler.' }
}

& $compiler /Qp "/DAppVersion=$version" (Join-Path $PSScriptRoot 'installer\ParkCapture.iss')
if ($LASTEXITCODE -ne 0) { throw 'Installer build failed.' }
$installer = Join-Path $PSScriptRoot "dist\ParkCapture-$version-setup.exe"
if (-not (Test-Path -LiteralPath $installer)) { throw 'Installer output is missing.' }
Write-Output "Windows installer: $installer"
