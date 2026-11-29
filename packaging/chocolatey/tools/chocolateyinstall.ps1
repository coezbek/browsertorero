$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'msi'
  url64bit       = 'https://github.com/coezbek/browsertorero/releases/download/7.0.1/BrowserTorero-7.0.1-win64.msi'
  checksum64     = '193f4a9d6ee473303e5547cf49c1374a259a6da51d0e7c21269088898daffd0e'
  checksumType64 = 'sha256'
  softwareName   = 'Browser Torero*'
  silentArgs     = "/qn /norestart /l*v `"$($env:TEMP)\$($env:ChocolateyPackageName).$($env:ChocolateyPackageVersion).MsiInstall.log`""
  validExitCodes = @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
