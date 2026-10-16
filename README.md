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
