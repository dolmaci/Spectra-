param(
    [switch]$exe,
    [switch]$dist
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
$src = "$root\spectra\src\main\java"
$res = "$root\spectra\src\main\resources"
$out = "$root\spectra\build\classes"
$deps = "$env:USERPROFILE\AppData\Local\Temp\spectra-deps"

$javac = if (Get-Command "javac" -ErrorAction SilentlyContinue) { "javac" } else { "${env:JAVA_HOME}\bin\javac" }

Write-Host "=== SPECTRA BUILD ===" -ForegroundColor Cyan
Write-Host ""

# 1. Clean + create output dirs
if (Test-Path $out) { Remove-Item -Recurse -Force $out }
New-Item -ItemType Directory -Path $out -Force | Out-Null

# 2. Build classpath
$cp = @(
    "$out"
    "$deps\cfr-0.152.jar"
    "$deps\asm-9.7.1.jar"
    "$deps\asm-tree-9.7.1.jar"
    "$deps\asm-commons-9.7.1.jar"
    "$deps\asm-util-9.7.1.jar"
    "$deps\asm-analysis-9.7.1.jar"
    "$deps\classgraph-4.8.179.jar"
    "$deps\jackson-core-2.18.3.jar"
    "$deps\jackson-databind-2.18.3.jar"
    "$deps\jackson-annotations-2.18.3.jar"
    "$deps\slf4j-api-2.0.17.jar"
    "$deps\logback-classic-1.5.17.jar"
    "$deps\logback-core-1.5.17.jar"
    "$deps\sqlite-jdbc-3.48.0.0.jar"
    "$deps\vineflower-1.10.1.jar"
    "$deps\javafx-base-24-win.jar"
    "$deps\javafx-controls-24-win.jar"
    "$deps\javafx-graphics-24-win.jar"
    "$deps\javafx-web-24-win.jar"
    "$deps\javafx-media-24-win.jar"
    "$deps\javafx-fxml-24-win.jar"
) -join ";"

# 3. Find all source files
$javaFiles = Get-ChildItem $src -Recurse -Filter "*.java" | Select-Object -ExpandProperty FullName

Write-Host "Derleniyor: $($javaFiles.Count) kaynak dosya..."
& $javac --release 21 -cp "$cp" -d "$out" $javaFiles 2>&1
if ($LASTEXITCODE -ne 0) { throw "Derleme hatasi" }
Write-Host "[OK] Derleme basarili" -ForegroundColor Green

# 4. Copy resources
Copy-Item "$res\logback.xml" "$out\logback.xml" -Force
if (Test-Path "$res\css") {
    New-Item -ItemType Directory -Path "$out\css" -Force | Out-Null
    Copy-Item "$res\css\*" "$out\css\" -Force
}
Write-Host "[OK] Kaynaklar kopyalandi" -ForegroundColor Green

# 5. Build fat JAR
Write-Host "Fat JAR olusturuluyor..."
$temp = "$env:TEMP\spectra-fat-jar"
if (Test-Path $temp) { Remove-Item -Recurse -Force $temp }
New-Item -ItemType Directory -Path $temp -Force | Out-Null
Copy-Item -Recurse "$out\*" $temp

Add-Type -AssemblyName System.IO.Compression.FileSystem
Get-ChildItem $deps -Filter "*.jar" | ForEach-Object {
    try {
        $zip = [System.IO.Compression.ZipFile]::OpenRead($_.FullName)
        foreach ($entry in $zip.Entries) {
            $fp = Join-Path $temp $entry.FullName
            if ($entry.FullName.EndsWith('/')) {
                if (!(Test-Path $fp)) { New-Item -ItemType Directory -Path $fp -Force | Out-Null }
            } else {
                $dir = [System.IO.Path]::GetDirectoryName($fp)
                if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
                [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $fp, $true)
            }
        }
        $zip.Dispose()
    } catch { Write-Warning "Atlanan JAR: $($_.Name)" }
}

Remove-Item -Recurse -Force "$temp\META-INF\maven" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$temp\META-INF\services" -ErrorAction SilentlyContinue

$jarFile = "$root\dist\spectra-fat.jar"
if (!(Test-Path "$root\dist")) { New-Item -ItemType Directory -Path "$root\dist" -Force | Out-Null }
& "jar" cfe "$jarFile" com.spectra.Launcher -C $temp . 2>&1
if ($LASTEXITCODE -ne 0) { throw "JAR olusturma hatasi" }
$size = (Get-Item $jarFile).Length
Write-Host "[OK] spectra-fat.jar: $($size / 1MB) MB" -ForegroundColor Green

# 6. Optional: Build EXE
if ($exe) {
    Write-Host "EXE olusturuluyor..."
    $inputDir = "$env:TEMP\spectra-jpackage-input"
    $exeOut = "$root\dist\Spectra"
    if (Test-Path $inputDir) { Remove-Item -Recurse -Force $inputDir }
    New-Item -ItemType Directory -Path $inputDir -Force | Out-Null
    Copy-Item $jarFile "$inputDir\spectra-fat.jar"

    if (Test-Path $exeOut) { Remove-Item -Recurse -Force $exeOut }

    $jpackage = if (Get-Command "jpackage" -ErrorAction SilentlyContinue) { "jpackage" } else { "${env:JAVA_HOME}\bin\jpackage" }
    $runtime = "$env:TEMP\spectra-runtime"

    if (Test-Path $runtime) {
        & $jpackage --type app-image --input "$inputDir" --dest "$root\dist" --name Spectra --main-jar spectra-fat.jar --main-class com.spectra.Launcher --runtime-image $runtime --java-options "--add-modules javafx.controls,javafx.fxml,javafx.web,javafx.graphics,javafx.media --enable-native-access=javafx.graphics,javafx.web,ALL-UNNAMED --add-opens java.base/java.lang=ALL-UNNAMED --add-opens java.base/java.util=ALL-UNNAMED" --description "Spectra JAR Analiz ve Duzenleme Platformu" --vendor "dolmaci" 2>&1
        if ($LASTEXITCODE -eq 0) {
            $exeSize = (Get-ChildItem -Recurse $exeOut | Measure-Object -Property Length -Sum).Sum
            Write-Host "[OK] EXE: $($exeSize / 1MB) MB" -ForegroundColor Green
        } else {
            Write-Warning "EXE olusturulamadi (jpackage)"
        }
    } else {
        Write-Warning "Runtime bulunamadi: $runtime"
    }
}

Write-Host ""
Write-Host "=== BUILD TAMAM ===" -ForegroundColor Cyan
