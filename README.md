# Tapirus

## Ejecutar los ejemplos

Desde la carpeta raíz del proyecto, con un JDK instalado:

```powershell
powershell -ExecutionPolicy Bypass -File .\run.ps1 -MainClass main.ValidExample
```

Para incluir los aspectos de AspectJ:

```powershell
powershell -ExecutionPolicy Bypass -File .\run.ps1 -MainClass main.ValidExample -WithAspects
```

Reemplaza `main.ValidExample` por `main.InvalidExample` o
`main.InvalidModalExample` para ejecutar otro ejemplo. La primera ejecución con
`-WithAspects` descarga AspectJ 1.9.25 desde Maven Central. Los archivos
compilados y las herramientas descargadas se guardan en `.build/`.

## Spring Batch con Tapirus

Spring Batch 6.0.5 se incluye como submódulo oficial en `spring-batch/`.
Después de clonar este proyecto, inicializa el submódulo y ejecuta el ejemplo
integrado desde PowerShell:

```powershell
git submodule update --init --recursive
powershell -ExecutionPolicy Bypass -File .\run-spring-batch.ps1
```

El lanzador compila un pequeño job de demostración contra Spring Batch, aplica
weaving en tiempo de carga de AspectJ y permite a Tapirus observar el ciclo de
vida de `JobExecution`. Usa el repositorio en memoria de Spring Batch; no requiere
una base de datos. La primera ejecución descarga las herramientas AspectJ y las
dependencias Maven. No ejecuta ni genera pruebas.
