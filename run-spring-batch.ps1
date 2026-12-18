$ErrorActionPreference = "Stop"

$projectRoot = $PSScriptRoot
$submodulePath = Join-Path $projectRoot "spring-batch"
$wrapper = Join-Path $submodulePath "mvnw.cmd"
$demoPom = Join-Path $projectRoot "spring-batch-demo\pom.xml"
$demoTarget = Join-Path $projectRoot "spring-batch-demo\target"
$demoClasses = Join-Path $demoTarget "classes"
$dependencyClasspathFile = Join-Path $demoTarget "dependency-classpath.txt"
$tapirusOutput = Join-Path $projectRoot ".build\spring-batch-tapirus"
$aspectJVersion = "1.9.25.1"
$aspectJTools = Join-Path $projectRoot ".build\tools\aspectjtools-$aspectJVersion.jar"
$aspectJRuntime = Join-Path $projectRoot ".build\tools\aspectjrt-$aspectJVersion.jar"
$mavenCentral = "https://repo.maven.apache.org/maven2/org/aspectj"

$javaHome = $env:JAVA_HOME
if (-not $javaHome) {
    throw "Configura JAVA_HOME para apuntar a un JDK 17 o posterior."
}
$javaExecutable = Join-Path $javaHome "bin\java.exe"
$javacExecutable = Join-Path $javaHome "bin\javac.exe"
if (-not (Test-Path $javaExecutable) -or -not (Test-Path $javacExecutable)) {
    throw "Configura JAVA_HOME para apuntar a un JDK 17 o posterior."
}

$javaVersion = & $javaExecutable --version | Out-String
if ($javaVersion -notmatch 'java (\d+)') {
    throw "No se pudo determinar la versión del JDK configurado en JAVA_HOME."
}
if ([int]$Matches[1] -lt 17) {
    throw "Spring Batch 6 requiere Java 17 o posterior. JAVA_HOME apunta a una versión anterior."
}

if (-not (Test-Path $wrapper)) {
    & git -C $projectRoot submodule update --init --recursive
    if ($LASTEXITCODE -ne 0) {
        throw "No se pudo inicializar el submódulo oficial de Spring Batch."
    }
}
if (-not (Test-Path $wrapper)) {
    throw "No se encontró el Maven Wrapper de Spring Batch en '$wrapper'."
}

New-Item -ItemType Directory -Path (Split-Path $aspectJTools) -Force | Out-Null
New-Item -ItemType Directory -Path $tapirusOutput -Force | Out-Null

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

& $javaExecutable -cp $aspectJTools org.aspectj.tools.ajc.Main `
    -1.8 `
    -encoding UTF-8 `
    -d $tapirusOutput `
    -classpath $aspectJRuntime `
    @javaSources `
    @aspectSources
if ($LASTEXITCODE -ne 0) {
    throw "Falló la compilación del framework Tapirus (código $LASTEXITCODE)."
}

$mavenExitCode = 0
Push-Location $submodulePath
try {
    & $wrapper `
        -f $demoPom `
        "-Dmaven.test.skip=true" `
        compile `
        dependency:build-classpath `
        "-Dmdep.outputFile=$dependencyClasspathFile"
    $mavenExitCode = $LASTEXITCODE
}
finally {
    Pop-Location
}
if ($mavenExitCode -ne 0) {
    throw "Falló la compilación de la aplicación Spring Batch (código $mavenExitCode)."
}
if (-not (Test-Path $dependencyClasspathFile)) {
    throw "Maven no generó el classpath de dependencias esperado."
}

$dependencyClasspath = (Get-Content -Raw $dependencyClasspathFile).Trim()
$agentJar = $dependencyClasspath.Split(';') |
    Where-Object { $_ -match "aspectjweaver-$([regex]::Escape($aspectJVersion))\.jar$" } |
    Select-Object -First 1
if (-not $agentJar -or -not (Test-Path $agentJar)) {
    throw "No se encontró aspectjweaver $aspectJVersion en el classpath Maven."
}

$runtimeClasspath = "$demoClasses;$tapirusOutput;$dependencyClasspath"
& $javaExecutable "-javaagent:$agentJar" -cp $runtimeClasspath integration.SpringBatchDemo
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
