# TAPIR Modal — Class-Level Modal Testing Framework in Java

> **Companion repository for the publication:**
>
> ## Class Level Testing in the Object-Oriented Paradigm through a Modal Strategy in Java
> ### *Testing a Nivel de Clase en el Paradigma Orientado a Objetos a través de una Estrategia Modal en Java*
>
> **Authors:**
> Tomas Felipe<sup>1</sup>, Dana K. Urribarri<sup>1,2,3</sup> ([ORCID: 0000-0001-5446-7077](https://orcid.org/0000-0001-5446-7077)), M. Laura Cobo<sup>1,2</sup>, and Martín L. Larrea<sup>1,2,3</sup> ([ORCID: 0000-0003-3067-464X](https://orcid.org/0000-0003-3067-464X))
>
> **Affiliations:**
> 1. Department of Computer Science and Engineering, Universidad Nacional del Sur (UNS), Bahía Blanca, Argentina (`tomasfelipe911@gmail.com`, `{dku, lc, mll}@cs.uns.edu.ar`)
> 2. Institute for Computer Science and Engineering (UNS–CONICET)
> 3. Visualization and Computer Graphics R&D Laboratory (UNS–CICPBA)

---

## Overview

This repository contains the source code of the modal extension of **TAPIR** (*Testing framework based on Message Sequence Specification and Aspect-Oriented Programming*) for Java, along with the case studies presented in the article.

TAPIR enables non-invasive, white-box **runtime verification** of object-oriented classes without modifying the source code under test. By extending Message Sequence Specification (MSS) regular expressions with precondition and postcondition constraints over internal object attributes, TAPIR verifies both the permissible order of method calls and the internal state invariants of each object instance using **AspectJ**, **Java Reflection**, and transparent precompilation into standard `java.util.regex` patterns.

## Repository Structure

```text
.
├── src/
│   ├── tapir/                    # Core TAPIR modal testing framework
│   │   ├── TestingCore.aj        # AspectJ aspect intercepting constructors and methods
│   │   ├── TestingSetup.java     # Class, method/attribute mappings, and regex definitions
│   │   ├── TestingInformation.java
│   │   ├── ModalPattern.java     # Decorator precompiling modal regex patterns
│   │   └── RegularExpressionHelper.java
│   └── main/                     # Bank Account case study (unimodal & modal examples)
│       ├── Account.java
│       ├── CheckAccount.java
│       ├── ModalAccount.java
│       ├── ValidExample.java
│       ├── InvalidExample.java
│       └── InvalidModalExample.java
├── spring-batch/                 # Official Spring Batch 6.0.5 git submodule
├── spring-batch-demo/            # Spring Batch modal case study (AspectJ load-time weaving)
├── run.ps1                       # PowerShell launcher for the Bank Account examples
└── run-spring-batch.ps1          # PowerShell launcher for the Spring Batch case study
```

---

## Case Study 1: Bank Account (`src/main/`)

### Prerequisites
- A Java Development Kit (JDK 8 or later) available on `PATH` (`java` and `javac`).

### Running the Examples

From the repository root in PowerShell, run an example without AspectJ instrumentation:

```powershell
powershell -ExecutionPolicy Bypass -File .\run.ps1 -MainClass main.ValidExample
```

To enable TAPIR verification with AspectJ:

```powershell
powershell -ExecutionPolicy Bypass -File .\run.ps1 -MainClass main.ValidExample -WithAspects
```

Replace `main.ValidExample` with `main.InvalidExample` (unimodal violations) or `main.InvalidModalExample` (modal state-dependent violations on `ModalAccount`) to observe error detection in action.

On the first run with `-WithAspects`, the script downloads AspectJ `1.9.25` from Maven Central into `.build/tools/`. Compiled classes are stored under `.build/`.

---

## Case Study 2: Spring Batch (`spring-batch-demo/`)

This case study demonstrates TAPIR's modal verification on a real-world enterprise framework by monitoring the `org.springframework.batch.core.job.JobExecution` lifecycle via **AspectJ load-time weaving (LTW)** under the modal regular expression:

```text
c-:'b=STARTING';st-:'b=STARTED';(u|x)*:'b=COMPLETED';-e
```

where `b` maps to the internal `status` (`BatchStatus`) attribute. The demo executes both a valid Spring Batch job and an invalid `JobExecution` instance that invokes `setEndTime` while its internal status is still `STARTED`, showcasing a state-dependent defect that a purely unimodal sequence check cannot detect.

### Prerequisites
- `JAVA_HOME` configured to point to **JDK 17 or later** (required by Spring Batch 6).
- Git (to initialize the official Spring Batch 6.0.5 submodule).

### Running the Spring Batch Demo

From the repository root in PowerShell:

```powershell
git submodule update --init --recursive
powershell -ExecutionPolicy Bypass -File .\run-spring-batch.ps1
```

The launcher compiles TAPIR, builds `spring-batch-demo` using the Spring Batch Maven Wrapper, attaches the AspectJ load-time weaver agent (`META-INF/aop.xml`), and runs `integration.SpringBatchDemo` with Spring Batch's in-memory job repository (no external database required). On the first run, Maven dependencies and AspectJ tools are downloaded automatically.
