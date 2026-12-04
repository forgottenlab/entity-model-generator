<h1 align="center">Entity Model Generator (EMG)</h1>

<p align="center">A Java APT compile-time tool that generates standard models and grouped Views from entities, reducing predictable boilerplate.</p>

<p align="center">🌐 <strong>English</strong> · <a href="README.zh-CN.md">简体中文</a></p>

<p align="center">
  <a href="pom.xml"><img src="https://img.shields.io/badge/Java-17%20target-b95413?style=flat-square&amp;labelColor=555555" alt="Java 17 compilation target"></a>
  <a href="pom.xml"><img src="https://img.shields.io/badge/Maven-build-c71a36?style=flat-square&amp;labelColor=555555" alt="Maven project build"></a>
  <a href="https://github.com/forgottenlab/entity-model-generator/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/forgottenlab/entity-model-generator/ci.yml?branch=main&amp;style=flat-square&amp;label=CI" alt="CI status on main"></a>
  <a href="https://github.com/forgottenlab/entity-model-generator/releases"><img src="https://img.shields.io/github/v/release/forgottenlab/entity-model-generator?style=flat-square&amp;label=Release" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache%202.0-456e91?style=flat-square&amp;labelColor=555555" alt="License Apache 2.0"></a>
</p>

## ✨ Overview

Entity Model Generator (EMG) reads entity classes and annotations during `javac` compilation and writes real Java source files. Generated types are visible to IDEs, compilers, and static analysis tools. They require no runtime reflection and add no runtime overhead.

EMG currently provides two generation paths: V1 creates common DTO, Response, and Converter types; V2 creates custom single-table Views from field groups. The two paths can be used independently or triggered together by the same entity.

EMG is a focused entity-derived model generator with explicit rules and boundaries. It is not a general code generation platform that tries to infer every business concept. Requests, complex join results, and business-specific extension models should still be written by hand.

## 💡 Why EMG

A `UserEntity` often leads to `UserDTO`, `UserBaseResponse`, `UserListResponse`, and a field-copying Converter. These types are highly repetitive, yet field additions, exclusions, and renames are easy to miss across them.

EMG moves the predictable work to compile time:

- The entity remains the source of truth for fields.
- Annotations describe field rules for DTOs, Responses, and Views.
- The Processor writes visible, debuggable, statically checked Java source.
- Requests, aggregate models, and business-specific Responses remain handwritten.

This reduces boilerplate and lets code review focus on meaningful business differences. Convention over configuration. Common View generation requires only a group name after Maven setup.

## 🚀 Current Features

| Area | Current capability |
| --- | --- |
| V1 standard models | `@AutoModel` generates DTO, BaseResponse, ListResponse, and Converter types |
| V1 field rules | `@DtoIgnore`, `@ResponseIgnore`, `@ListIgnore`, and `@ResponseAlias` |
| V1 hardening | Primitives, arrays, generics, wildcards, nested types, simple-name conflicts, and boolean getter rules |
| V2 custom Views | `@AutoView`, repeatable container `@AutoViews`, and field groups with `@ViewGroups` |
| V2 composition | `@AutoView` works alone or together with `@AutoModel` |
| V2 defaults | `BaseName + CapitalizedGroup + View` in the `model.view` package |
| Compile safety | Full validation before source writes; failed rounds leave no partial generated output |
| Processor discovery | Handwritten `META-INF/services/javax.annotation.processing.Processor` SPI |
| Processor compatibility | Standalone fixtures compile EMG with Lombok 1.18.42 and MapStruct 1.6.3 in two processor-path orders |

Generated models contain regular fields, getters, and setters. V1 Converter generation includes single-object and list conversion methods. V2 does not currently generate a Converter.

## 🧱 Modules

| Module | Responsibility |
| --- | --- |
| [`emg-annotations`](emg-annotations/) | Eight lightweight public annotations with no extra dependencies |
| [`emg-core`](emg-core/) | Metadata, constants, naming, and type utilities |
| [`emg-processor`](emg-processor/) | Resolvers, Validators, Generators, the Processor, and the handwritten SPI |
| [`emg-demo`](emg-demo/) | V1/V2 usage and compilation examples in the same Maven reactor |

The project uses a multi-module Maven build. `emg-processor` sets `proc=none` while compiling itself to prevent self-processing. Consumers load the Processor explicitly through `annotationProcessorPaths`.

`integration-fixtures/plain-emg` and `integration-fixtures/annotation-processors` are standalone consumers, not reactor modules. They resolve EMG only through Maven coordinates and verify plain EMG use plus EMG/Lombok/MapStruct interoperability.

## ✅ Requirements

- Java 17 compilation target (`--release 17`)
- Maven with JDK 17 as the reference build environment

The latest stable release is [v1.2.3](https://github.com/forgottenlab/entity-model-generator/releases/tag/v1.2.3). Its Maven artifacts are available from GitHub Packages. See [Testing](#-testing) for hosted CI and Windows remote consumer results.

## 📦 Quick Start

### 1. Authenticate to GitHub Packages

GitHub Packages requires authentication for Maven downloads, including public packages. Set `EMG_PACKAGES_USER` to your GitHub username and `EMG_PACKAGES_READ_TOKEN` to a classic personal access token with `read:packages` and access to the package. Add the server entry to `~/.m2/settings.xml` under `<servers>`. Its ID, `emg-github`, matches the repository ID in the consumer POM. [GitHub Maven registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-apache-maven-registry)

```xml
<settings xmlns="http://maven.apache.org/SETTINGS/1.2.0">
    <servers>
        <server>
            <id>emg-github</id>
            <username>${env.EMG_PACKAGES_USER}</username>
            <password>${env.EMG_PACKAGES_READ_TOKEN}</password>
        </server>
    </servers>
</settings>
```

### 2. Configure the consumer POM

This minimal consumer POM uses the published artifacts. `emg-annotations` is a regular compile dependency, and `emg-processor` goes in `annotationProcessorPaths`. Both use `emg.version`.

```xml
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>com.example</groupId>
    <artifactId>emg-consumer</artifactId>
    <version>1.0.0</version>

    <properties>
        <emg.version>1.2.3</emg.version>
        <maven.compiler.release>17</maven.compiler.release>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <repositories>
        <repository>
            <id>emg-github</id>
            <url>https://maven.pkg.github.com/forgottenlab/entity-model-generator</url>
            <snapshots>
                <enabled>false</enabled>
            </snapshots>
        </repository>
    </repositories>

    <dependencies>
        <dependency>
            <groupId>io.github.forgottenlab.emg</groupId>
            <artifactId>emg-annotations</artifactId>
            <version>${emg.version}</version>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.11.0</version>
                <configuration>
                    <release>17</release>
                    <annotationProcessorPaths>
                        <path>
                            <groupId>io.github.forgottenlab.emg</groupId>
                            <artifactId>emg-processor</artifactId>
                            <version>${emg.version}</version>
                        </path>
                    </annotationProcessorPaths>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
```

### 3. Declare a minimal View

```java
package com.example.product.entity;

import io.github.forgottenlab.emg.annotations.AutoView;
import io.github.forgottenlab.emg.annotations.ViewGroups;

@AutoView("basic")
public class ProductEntity {

    @ViewGroups("basic")
    private Long id;

    @ViewGroups("basic")
    private String name;
}
```

### 4. Compile the consumer project

```bash
mvn clean compile
```

The default generated-source directory is:

```text
target/generated-sources/annotations
```

This example generates `com.example.product.model.view.ProductBasicView`, whose simple class name is `ProductBasicView`.

Maven adds generated source to the same compilation automatically. No Spring, MyBatis, Lombok, runtime reflection, extra YAML, manual `-s`, or manual generated-sources registration is required.

<a name="1-install-emg-locally"></a>

### Install from the release tag

If you prefer a local source installation, build the stable tag and install it into your local Maven repository.

```bash
git clone --branch v1.2.3 --single-branch https://github.com/forgottenlab/entity-model-generator.git
cd entity-model-generator
mvn clean install
```

Keep the same consumer coordinates and `emg.version`. With the release installed in the Maven local repository used by the consumer, you can omit the `emg-github` repository and its credentials.

## ⚙️ Maven Configuration

The consumer declares `io.github.forgottenlab.emg:emg-annotations` under `dependencies` and `io.github.forgottenlab.emg:emg-processor` under `annotationProcessorPaths`. Maven resolves the `entity-model-generator` parent POM when reading EMG's artifact descriptors and resolves `emg-core` transitively through the processor. The processor's service descriptor registers `io.github.forgottenlab.emg.processor.AutoModelProcessor`.

A standard Maven build generates, registers, and compiles the source under `target/generated-sources/annotations`.

### Maven publication

The publication set under `io.github.forgottenlab.emg` consists of the `entity-model-generator` parent POM and three modules with a JAR and POM each. `emg-annotations` provides the public annotations, `emg-core` provides shared metadata and utilities, and `emg-processor` provides the compiler processor and its service descriptor. The Demo builds in the reactor and the standalone fixtures verify consumption. Deployment excludes both.

The release rehearsal uses a new build repository, a local `file:` staging repository, and fresh local repositories for three copied fixtures. Run it from the repository root with PowerShell 7.2 or newer and repeat with each JDK. Choose a new output path outside the checkout on each run. The results include Maven logs, the effective POM, a staging inventory, and consumer resolution records. Use the release tag in Quick Start for a normal local installation.

```ps1
./scripts/Test-MavenPublication.ps1 -OutputDirectory ../emg-staging-verification-jdk17
```

<a name="planned-github-packages-access"></a>

### GitHub Packages access in CI

A consumer workflow can use `GITHUB_TOKEN` with `packages: read` when the package grants read access to that workflow repository. Check package access before using this across repositories. Use the matching `emg-github` server ID from Quick Start. [GitHub Maven registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-apache-maven-registry)

The [publication workflow](.github/workflows/publish-maven.yml) is manually dispatched from `main`. The successful [v1.2.3 publication run](https://github.com/forgottenlab/entity-model-generator/actions/runs/47104477665) passed both validation and publishing.

If a version already exists or deployment stops partway, inspect every coordinate and the workflow logs with authorized read access. A failed upload can leave some files present. Automatic reruns are blocked. When any part of that version exists, preserve the uploaded files and prepare a new version for any correction. Submit a fresh dispatch only after confirming the chosen version is unused.

## 🧩 V1 Standard Model Generation

The shortest V1 source needs only `@AutoModel`. When Converter generation is enabled, participating entity fields must expose matching public, instance, zero-argument getters:

```java
package com.example.user.entity;

import io.github.forgottenlab.emg.annotations.AutoModel;

@AutoModel("User")
public class UserEntity {

    private Long id;

    public Long getId() {
        return id;
    }
}
```

Four types are generated by default:

- `UserDTO`
- `UserBaseResponse`
- `UserListResponse`
- `UserConverter`

The `@AutoModel` options `generateDto`, `generateBaseResponse`, `generateListResponse`, and `generateConverter` can disable individual outputs.

Field annotations have the following V1 responsibilities:

| Annotation | V1 behavior |
| --- | --- |
| `@DtoIgnore` | Excludes the field from the DTO |
| `@ResponseIgnore` | Excludes the field from both BaseResponse and ListResponse |
| `@ListIgnore` | Excludes the field from ListResponse only; BaseResponse retains it |
| `@ResponseAlias("name")` | Uses the alias in both Responses and their Converter mappings |

```java
@DtoIgnore
@ResponseIgnore
private String password;

@ResponseAlias("name")
private String nickname;

@ListIgnore
private String internalNote;
```

Depending on the enabled targets, the Converter generates `toDto`, `toBaseResponse`, `toListResponse`, and corresponding list methods. A `null` object input returns `null`; a `null` list input also returns `null`; a `null` element inside a list becomes a `null` output element.

Regular fields and boxed `Boolean` use `getXxx()`. A primitive `boolean` prefers `isXxx()` and falls back to `getXxx()`. A getter must be public, non-static, have no parameters, and return exactly the field type. Otherwise, the Processor reports a compilation error before writing any generated source.

## 🧭 V2 Grouped Custom Views

V2 declares field groups with `@ViewGroups` and requests Views with one or more `@AutoView` annotations. The `ProductEntity` in Quick Start demonstrates the shortest standalone path and does not need `@AutoModel`.

`@AutoView` is a Java repeatable annotation backed by the `@AutoViews` container. In normal source code, declare `@AutoView` more than once instead of writing the container directly.

A field can belong to one or more groups, `@AutoView` is repeatable, and `name` can override the final simple class name:

```java
package com.example.user.entity;

import io.github.forgottenlab.emg.annotations.AutoModel;
import io.github.forgottenlab.emg.annotations.AutoView;
import io.github.forgottenlab.emg.annotations.ViewGroups;

@AutoModel("User")
@AutoView("basic")
@AutoView(value = "detail", name = "UserProfileView")
public class UserEntity {

    @ViewGroups({"basic", "detail"})
    private Long id;

    @ViewGroups("basic")
    private String username;

    @ViewGroups("detail")
    private String phone;

    public Long getId() {
        return id;
    }

    public String getUsername() {
        return username;
    }

    public String getPhone() {
        return phone;
    }
}
```

This example generates the four V1 standard types plus `UserBasicView` and `UserProfileView`. With only `@AutoView`, EMG generates only Views. With only `@AutoModel`, V1 behavior is unchanged. When both are present, the two output sets share one source analysis.

View membership is controlled only by `@ViewGroups`. `@DtoIgnore`, `@ResponseIgnore`, `@ListIgnore`, and `@ResponseAlias` neither exclude nor rename View fields. `@ViewGroups` uses `RetentionPolicy.CLASS`, but reading that metadata from already compiled classes in another module has not yet been verified.

If `@AutoView("basic")` has no directly declared, non-`static` field in `basic`, compilation reports a missing-group diagnostic on the source class. All V1/V2 candidates complete full-round validation before any Filer write, so a failed round leaves no partial `.java` output.

A View currently contains only fields, getters, and setters. It does not include a Converter, constructor, builder, record, or Lombok code.

## 🏷️ Naming and Package Conventions

For a source type named `com.example.user.entity.UserEntity`:

| Output | Default class name | Default package |
| --- | --- | --- |
| DTO | `UserDTO` | `com.example.user.model.dto` |
| BaseResponse | `UserBaseResponse` | `com.example.user.model.response` |
| ListResponse | `UserListResponse` | `com.example.user.model.response` |
| Converter | `UserConverter` | `com.example.user.converter` |
| View for group `basic` | `UserBasicView` | `com.example.user.model.view` |

The V2 BaseName uses `@AutoModel.value()` when present. Otherwise, it uses the source simple name with a trailing `Entity` removed. The default View name is `BaseName + CapitalizedGroup + View`. `@AutoView.name()` is an optional complete simple-class-name override and cannot contain a package path.

When the source package ends in `.entity`, EMG replaces that suffix. Otherwise, it appends the target package segment to the source package. Group and name values must be legal Java identifiers, cannot be keywords, and are not trimmed. Field order and the order of multiple Views follow source declaration order.

## 🛡️ Compile-Time Validation

EMG follows this processing flow:

```text
Entity and annotations
  -> shared source metadata
  -> V1/V2 metadata
  -> full-round validation
  -> Java source generation
  -> compilation of generated sources
```

Before calling the Filer, the Processor validates non-class inputs, empty or illegal names, missing groups, duplicate target FQNs, conflicts with existing source types, unsupported types, and Converter getters. A failure in any candidate prevents all generation in that round, avoiding partial source output.

Type analysis is based on compile-time `TypeMirror` structures. It supports primitives, declared types, arrays, parameterized types, wildcards, and nested types. Simple-name conflicts fall back to fully qualified type names. Unsupported kinds such as `TYPEVAR`, `ERROR`, `INTERSECTION`, `UNION`, `NONE`, and `NULL` produce source-located diagnostics.

V1 and V2 read only directly declared, non-`static` fields from the source class; inherited fields are not collected. Do not edit generated source. Extend business behavior through inheritance, composition, or handwritten dedicated types.

View outputs carry an internal CLASS-retained `EmgGenerated` marker (generator, source entity, View identity, schema fingerprint) and an ownership receipt in the compiler's `CLASS_OUTPUT`. The marker uses the existing annotations artifact and adds no runtime dependency. A dependency's marker alone is insufficient for reuse. On a real non-clean javac invocation, a locally owned historical View is reused only when its fingerprint and actual fields/accessor signatures match the desired model. User/dependency target conflicts still fail.

If an incremental rebuild replaces `CLASS_OUTPUT` but retains generated source inputs, ownership can be recovered only when the marker matches and the compiler's source file identity exactly matches the target resource in its current `SOURCE_OUTPUT`. After schema and structure validation, EMG restores the class-output receipt. Copied markers in user sources, dependency classes, and corrupt receipts do not qualify. Class-only output without a receipt still requires clean regeneration; this recovery uses the JDK Trees API, with receipt-only behavior on unsupported compilers.

In v1.2.2, different Windows file URI spellings can cause a retained View to be reported as an existing type after `CLASS_OUTPUT` is replaced. Run `mvn clean compile` to regenerate it. The [v1.2.3 fix](CHANGELOG.md#123---2026-12-03) checks the actual source file against the Filer target, including case differences and Windows short and long names, while retaining the existing provenance checks.

Changing selected fields (adding, removing, changing types or order) fails with `EMG generated type is stale; clean regeneration is required`. Run `mvn clean compile` to regenerate. Existing outputs from 1.2.0 without provenance also require one clean build when upgrading; the Processor cannot safely infer their ownership. Keep `emg-annotations` and `emg-processor` versions aligned. This policy covers Views, not V1 Converter incremental regeneration. Removed or renamed View declarations can leave orphaned outputs until a clean build.

## 🎯 Demo

The [`emg-demo`](emg-demo/) [`UserEntity`](emg-demo/src/main/java/io/github/forgottenlab/emg/demo/user/entity/UserEntity.java) combines `@AutoModel`, two `@AutoView` declarations, ignore and alias rules, and fields assigned to multiple groups.

A full reactor compilation generates and compiles:

- `UserDTO`
- `UserBaseResponse`
- `UserListResponse`
- `UserConverter`
- `UserBasicView`
- `UserProfileView`

The Demo also shows generated types in service/controller-style code and extends the base Response with a handwritten `UserLoginResponse`. It does not depend on Spring or real MyBatis. Requests remain handwritten because endpoint parameters, validation, and business semantics cannot be reliably derived from an entity alone.

## 🧪 Testing

The [v1.2.3 hosted CI run](https://github.com/forgottenlab/entity-model-generator/actions/runs/47087921478) passed on Ubuntu and Windows with Temurin 17 and 21. Each of the four jobs passed 84 Processor tests, including 22 incremental tests, and built the three standalone consumer configurations using an isolated Maven repository.

Separate remote acceptance on Windows used JDK 17 and 21 with fresh consumer repositories. On each JDK, plain EMG, EMG-first, and Lombok-first all compiled against the published Maven artifacts. All seven POM/JAR files passed authenticated download and checksum verification. The [v1.2.3 Release](https://github.com/forgottenlab/entity-model-generator/releases/tag/v1.2.3) provides the checksum manifest.

For historical context, [v1.2.2 CI](https://github.com/forgottenlab/entity-model-generator/actions/runs/37617991169) passed on Ubuntu with Temurin 17. The [v1.2.2 release notes](https://github.com/forgottenlab/entity-model-generator/releases/tag/v1.2.2) record 81 Processor tests, including 19 incremental tests.

The development code was also built locally on Windows 11 with Oracle JDK 17.0.12 and 21.0.8 and Maven 3.9.11 in isolated repositories. The previous [hosted CI matrix at 4c84c88](https://github.com/forgottenlab/entity-model-generator/actions/runs/46870073506) passed the same four OS and JDK combinations.

| Test class | Count | Coverage |
| --- | ---: | --- |
| `AutoModelProcessorCompilationTest` | 14 | V1 generation, switches, ignores, aliases, multiple entities, and repeat compilation |
| `AutoModelProcessorHardeningTest` | 15 | Types, field boundaries, names, conflicts, and getters |
| `AutoModelProcessorSpiTest` | 3 | SPI, ServiceLoader, and supported annotation types |
| `AutoViewProcessorCompilationTest` | 20 | V2 success cases, composition, types, order, and retention |
| `AutoViewProcessorValidationTest` | 10 | V2 diagnostics, conflicts, and zero partial output |
| `AutoViewIncrementalCompilationTest` | 22 | Disk javac, retained source/class, changed class-output lifecycle, file identity, stale schema, external conflicts, and Filer experiments |

The Processor regression suite exercises real `javac`/APT/SPI paths, including non-clean compilations that explicitly invoke javac after touching an unchanged entity. Independent consumer and isolated Maven repository checks are also available.

Case-variant tests verify reuse and stale diagnostics when both spellings address the same file. On a case-sensitive filesystem, they create a distinct marked source and verify rejection.

The annotation-processor fixture uses a generic `ProductEntity` only to test interoperability; it does not represent any real application schema. In one `mvn clean compile`, Lombok supplies source accessors, EMG generates `ProductAiView`, and MapStruct generates and compiles `ProductMapperImpl`. Both the EMG-first and Lombok-first processor-path profiles are verified; correctness does not rely on either ordering. `lombok-mapstruct-binding` coordinates Lombok and MapStruct and does not control EMG execution order.

From the development checkout, build and install its artifacts into the local Maven repository.

```bash
mvn clean install
```

Use that same local Maven repository to reproduce the standalone consumer checks.

```bash
mvn -f integration-fixtures/plain-emg/pom.xml clean compile
mvn -f integration-fixtures/annotation-processors/pom.xml -Porder-emg-first clean compile
mvn -f integration-fixtures/annotation-processors/pom.xml -Porder-lombok-first clean compile
```

Each CI job uses a fresh isolated Maven repository. The reactor's `clean install` runs the tests, packages the artifacts, and installs them for the three standalone consumer compilations.

## 🛠️ Troubleshooting / FAQ

### No classes are generated

Confirm that both the regular annotations dependency and `annotationProcessorPaths` are present, check the Maven runtime with `mvn -version` against the build environments above, and run `mvn clean compile`. The source must be a class annotated with `@AutoModel` or `@AutoView`. A standalone `@ViewGroups` annotation does not trigger generation.

### A group is missing or invalid

`@AutoView("basic")` needs at least one directly declared, non-`static` field annotated with `@ViewGroups("basic")`. Group values are not trimmed, so `" basic"` and `"basic "` are invalid.

### The Converter reports a missing getter

When `generateConverter = true`, every field included in an enabled target needs a matching public, instance, zero-argument getter. Check visibility, parameters, the exact return type, and the naming difference between primitive `boolean` and boxed `Boolean`.

### IDEA cannot see a generated type yet

Use `mvn clean compile` as the source of truth, then inspect `target/generated-sources/annotations`. Some IDEA versions or import modes may require marking that directory as a Generated Sources Root; this does not affect Maven compilation.

### Why does `@ResponseAlias` not affect a View?

It controls only V1 Response names and Converter mappings. View members are independently selected by `@ViewGroups` and retain the original entity field names.

### Can EMG be downloaded directly from Maven Central?

EMG is distributed through GitHub Packages. Use the authenticated Maven configuration in [Quick Start](#-quick-start), or install `v1.2.3` locally from the release tag. Maven Central distribution is outside the verified scope of this release.

### GitHub Packages returns HTTP 401 or 403

Check that the POM repository ID and the Maven settings server ID are both `emg-github`. Verify that the configured username and token environment variables are available to Maven and that the token grants read access to the package.

## ⚠️ Current Limitations

- v1.2.3 has verified Maven distribution and independent consumer builds. Production readiness and regression testing in an application outside the standalone fixtures remain unverified.
- Gradle and JDK 25 remain unverified. Maven Central distribution is outside the verified scope of this release.
- JoinView, View Converter, and SQL parsing are not supported.
- Custom output packages are not configurable; Views use the fixed `model.view` convention.
- Only directly declared, non-`static` source fields are collected; inherited fields are excluded.
- Reading compiled `@ViewGroups` CLASS-retention metadata across modules has not been verified.
- Requests are not generated. Complex joins, aggregates, and complex projections remain handwritten.
- Views do not generate constructors, builders, records, or Lombok code.

## 🗺️ Roadmap

V1 standard models and V2 grouped single-table Views are implemented. v1.2.3 completes the verified GitHub Packages release and independent Maven consumer checks. Application-level regression testing with the published artifacts is still pending.

Java 25 compatibility remains unverified. Maven Central distribution remains outside the current delivery scope. JoinView, View Converter, SQL parsing, and custom output packages remain deferred. Gradle remains outside the current verification scope.

The roadmap describes future work. Release scope and timing are decided separately.

## 🤝 Contributing and Feedback

Use [GitHub Issues](https://github.com/forgottenlab/entity-model-generator/issues) for reproducible bug reports or focused proposals. Keep changes small, preserve the existing V1/V2 APIs, and update relevant tests plus both README languages together.

The project grew from the practical cost of repeatedly maintaining DTOs, Responses, and Converters. Thanks to everyone who has helped through learning, use, and feedback.

## 📜 License

Licensed under the [Apache License 2.0](LICENSE).



