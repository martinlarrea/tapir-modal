param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("main.InvalidExample", "main.InvalidModalExample", "main.ValidExample")]
    [string]$MainClass,

    [switch]$WithAspects
)

$ErrorActionPreference = "Stop"

$projectRoot = $PSScriptRoot
$buildMode = if ($WithAspects) { "with-aspects" } else { "without-aspects" }
$outputDirectory = Join-Path $projectRoot ".build\$buildMode"

if (-not (Get-Command java -ErrorAction SilentlyContinue) -or
    -not (Get-Command javac -ErrorAction SilentlyContinue)) {
    throw "Se requieren java y javac en PATH. Instala un JDK y vuelve a intentarlo."
}

if (Test-Path $outputDirectory) {
    Remove-Item -LiteralPath $outputDirectory -Recurse -Force
}
New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null

if ($WithAspects) {
    $aspectJVersion = "1.9.25"
    $toolsDirectory = Join-Path $projectRoot ".build\tools"
    New-Item -ItemType Directory -Path $toolsDirectory -Force | Out-Null

    $aspectJTools = Join-Path $toolsDirectory "aspectjtools-$aspectJVersion.jar"
    $aspectJRuntime = Join-Path $toolsDirectory "aspectjrt-$aspectJVersion.jar"
    $mavenCentral = "https://repo.maven.apache.org/maven2/org/aspectj"

    if (-not (Test-Path $aspectJTools)) {
        Invoke-WebRequest `
            -Uri "$mavenCentral/aspectjtools/$aspectJVersion/aspectjtools-$aspectJVersion.jar" `
            -OutFile $aspectJTools
    }
    if (-not (Test-Path $aspectJRuntime)) {
        Invoke-WebRequest `
            -Uri "$mavenCentral/aspectjrt/$aspectJVersion/aspectjrt-$aspectJVersion.jar" `
            -OutFile $aspectJRuntime
    }

    $javaSources = @(Get-ChildItem (Join-Path $projectRoot "src") -Recurse -Filter "*.java" -File |
        ForEach-Object { $_.FullName })
    $aspectSources = @(Get-ChildItem (Join-Path $projectRoot "src") -Recurse -Filter "*.aj" -File |
        ForEach-Object { $_.FullName })

    & java -cp $aspectJTools org.aspectj.tools.ajc.Main `
        -1.8 `
        -encoding UTF-8 `
        -d $outputDirectory `
        -classpath $aspectJRuntime `
        @javaSources `
        @aspectSources
    if ($LASTEXITCODE -ne 0) {
        throw "Falló la compilación con AspectJ (código $LASTEXITCODE)."
    }

    $runtimeClasspath = "$outputDirectory;$aspectJRuntime"
} else {
    $mainSourceDirectory = Join-Path $projectRoot "src\main"
    $javaSources = @(Get-ChildItem $mainSourceDirectory -Filter "*.java" -File |
        ForEach-Object { $_.FullName })

    & javac --release 8 -Xlint:-options -encoding UTF-8 -d $outputDirectory @javaSources
    if ($LASTEXITCODE -ne 0) {
        throw "Falló la compilación Java (código $LASTEXITCODE)."
    }

    $runtimeClasspath = $outputDirectory
}

& java -cp $runtimeClasspath $MainClass
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
