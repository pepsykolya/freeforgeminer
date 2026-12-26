# Build cmfd-miner.exe (FreeForgeMiner, Windows x64)
$ErrorActionPreference = 'Stop'
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -products * -latest -property installationPath
Import-Module "$vs\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
Enter-VsDevShell -VsInstallPath $vs -SkipAutomaticLocation -DevCmdArguments '-arch=x64 -host_arch=x64' | Out-Null
$env:PATH = "$env:USERPROFILE\.cargo\bin;C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.9\bin;$env:PATH"
$env:CUDA_PATH = 'C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.9'
Set-Location "$PSScriptRoot\CommonFoundry"
$env:CMFD_BUILD_SOURCE_COMMIT = (git rev-parse HEAD).Trim()
# 1.2.6: no local path of the build machine in the binary (cargo registry, toolchain, this tree, the user folder)
$cargoHome = if ($env:CARGO_HOME) { $env:CARGO_HOME } else { Join-Path $env:USERPROFILE '.cargo' }
$rustupHome = if ($env:RUSTUP_HOME) { $env:RUSTUP_HOME } else { Join-Path $env:USERPROFILE '.rustup' }
$src = (Get-Location).Path
$env:RUSTFLAGS = "-C target-feature=+crt-static --remap-path-prefix=$cargoHome=cargo --remap-path-prefix=$rustupHome=rustup --remap-path-prefix=$src=cmfd --remap-path-prefix=$env:USERPROFILE=home"
rustup show active-toolchain
cargo build --release --locked -p cmfd-miner --features production-mainnet 2>&1
if ($LASTEXITCODE -ne 0) { throw "cargo failed: $LASTEXITCODE" }
Get-Item target\release\cmfd-miner.exe | Select-Object Name, Length
