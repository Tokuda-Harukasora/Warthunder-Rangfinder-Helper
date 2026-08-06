# 构建脚本：使用 Android SDK 命令行工具直接构建 APK（无需 Gradle）。
# 用法: powershell -ExecutionPolicy Bypass -File build.ps1
$ErrorActionPreference = "Stop"
# PowerShell 7.3+ 默认把原生命令的 stderr 当作错误，javac 的过时警告会误触发终止
$PSNativeCommandUseErrorActionPreference = $false

$sdk   = "$env:LOCALAPPDATA\Android\Sdk"
$bt    = "$sdk\build-tools\34.0.0"
$btD8  = "$sdk\build-tools\36.1.0"
$plat  = "$sdk\platforms\android-34\android.jar"
$java  = "C:\Program Files\Android\Android Studio\jbr\bin\java.exe"
$javac = "C:\Program Files\Android\Android Studio\jbr\bin\javac.exe"
$keytool = "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"

$root  = $PSScriptRoot
$build = "$root\build"
$dist  = "$root\dist"
$apk   = "$dist\Rangefinder-v1.0.apk"

foreach ($d in @($build, $dist)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }

Write-Host "== 1/7 aapt2 compile 资源 =="
& "$bt\aapt2.exe" compile --dir "$root\res" -o "$build\res.zip"
if ($LASTEXITCODE -ne 0) { throw "aapt2 compile 失败" }

Write-Host "== 2/7 aapt2 link 生成 base.apk 与 R.java =="
& "$bt\aapt2.exe" link -o "$build\base.apk" -I $plat `
    --manifest "$root\AndroidManifest.xml" `
    --java "$build\gen" `
    --min-sdk-version 24 --target-sdk-version 34 `
    "$build\res.zip"
if ($LASTEXITCODE -ne 0) { throw "aapt2 link 失败" }

Write-Host "== 3/7 javac 编译 =="
& $javac -source 8 -target 8 -encoding UTF-8 `
    -bootclasspath $plat `
    -d "$build\classes" `
    "$build\gen\com\example\rangefinder\R.java" `
    "$root\src\com\example\rangefinder\MainActivity.java"
if ($LASTEXITCODE -ne 0) { throw "javac 编译失败" }

Write-Host "== 4/7 d8 生成 classes.dex =="
New-Item -ItemType Directory -Force -Path "$build\dex" | Out-Null
$classFiles = @(Get-ChildItem "$build\classes" -Recurse -Filter *.class | ForEach-Object { $_.FullName })
if ($classFiles.Count -eq 0) { throw "未找到 class 文件" }
& $java -cp "$btD8\lib\d8.jar" com.android.tools.r8.D8 `
    --release --min-api 24 --lib $plat `
    --output "$build\dex" `
    $classFiles
if ($LASTEXITCODE -ne 0) { throw "d8 失败" }

Write-Host "== 5/7 将 dex 打包进 APK =="
python "$root\tools\package_apk.py" "$build" "$apk"
if ($LASTEXITCODE -ne 0) { throw "打包失败" }

Write-Host "== 6/7 zipalign 对齐 =="
& "$bt\zipalign.exe" -f 4 "$apk" "$build\aligned.apk"
if ($LASTEXITCODE -ne 0) { throw "zipalign 失败" }

Write-Host "== 7/7 生成密钥并签名 =="
$ks = "$build\debug.keystore"
if (-not (Test-Path $ks)) {
    & $keytool -genkeypair -keystore $ks -alias androiddebugkey `
        -storepass android -keypass android -keyalg RSA -keysize 2048 `
        -validity 10000 -dname "CN=Android Debug,O=Debug,C=CN"
    if ($LASTEXITCODE -ne 0) { throw "keytool 失败" }
}
& "$bt\apksigner.bat" sign --ks $ks --ks-pass pass:android --key-pass pass:android `
    --out "$apk" "$build\aligned.apk"
if ($LASTEXITCODE -ne 0) { throw "签名失败" }

Write-Host ""
Write-Host "构建完成: $apk"
& "$bt\apksigner.bat" verify --print-certs "$apk"
