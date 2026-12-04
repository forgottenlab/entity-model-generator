<h1 align="center">Entity Model Generator (EMG)</h1>

<p align="center">基于 Java APT 的编译期工具，从 Entity 生成标准模型和字段分组 View，减少可预测的重复代码。</p>

<p align="center">🌐 <a href="README.md">English</a> · <strong>简体中文</strong></p>

<p align="center">
  <a href="pom.xml"><img src="https://img.shields.io/badge/Java-17%20target-b95413?style=flat-square&amp;labelColor=555555" alt="Java 17 编译目标"></a>
  <a href="pom.xml"><img src="https://img.shields.io/badge/Maven-build-c71a36?style=flat-square&amp;labelColor=555555" alt="Maven 项目构建"></a>
  <a href="https://github.com/forgottenlab/entity-model-generator/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/forgottenlab/entity-model-generator/ci.yml?branch=main&amp;style=flat-square&amp;label=CI" alt="main 分支 CI 状态"></a>
  <a href="https://github.com/forgottenlab/entity-model-generator/releases"><img src="https://img.shields.io/github/v/release/forgottenlab/entity-model-generator?style=flat-square&amp;label=Release" alt="最新发布版本"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache%202.0-456e91?style=flat-square&amp;labelColor=555555" alt="Apache 2.0 许可证"></a>
</p>

## ✨ 项目概览

Entity Model Generator（EMG）在 `javac` 编译阶段读取实体类和注解，并生成真实的 Java 源文件。生成结果可被 IDE、编译器和静态分析工具直接识别，不依赖运行时反射，也不会增加运行期开销。

EMG 当前包含两条生成路径：V1 负责常用的 DTO、Response 和 Converter；V2 根据字段分组生成自定义单表 View。两条路径可以独立使用，也可以由同一个 Entity 同时触发。

EMG 的定位是边界清晰、规则明确的实体派生模型生成器，而不是试图推断全部业务语义的通用代码生成平台。Request、复杂联表结果和业务专属扩展模型仍应由开发者手写。

## 💡 为什么需要 EMG

一个 `UserEntity` 经常会继续派生出 `UserDTO`、`UserBaseResponse`、`UserListResponse` 和字段拷贝 Converter。这些类型高度相似，却容易在字段新增、裁剪或重命名时漏改。

EMG 将可重复的部分交给编译期生成：

- Entity 继续作为字段事实来源。
- 注解描述 DTO、Response 和 View 的字段规则。
- Processor 生成可见、可调试、可静态检查的 Java 源码。
- 业务语义强的 Request、聚合模型和扩展 Response 保持手写。

这样可以减少样板代码，并让代码审查更聚焦于业务差异。约定优于配置。完成 Maven 配置后，常见 View 生成只需要一个 group 名称。

## 🚀 当前功能

| 范围 | 当前能力 |
| --- | --- |
| V1 标准模型 | `@AutoModel` 生成 DTO、BaseResponse、ListResponse 和 Converter |
| V1 字段规则 | `@DtoIgnore`、`@ResponseIgnore`、`@ListIgnore`、`@ResponseAlias` |
| V1 加固 | primitive、数组、泛型、通配符、嵌套类型、同简单名冲突及 boolean getter 规则 |
| V2 自定义 View | `@AutoView`、可重复容器 `@AutoViews`、字段分组 `@ViewGroups` |
| V2 组合方式 | `@AutoView` 可独立使用，也可与 `@AutoModel` 同时使用 |
| V2 默认规则 | `BaseName + CapitalizedGroup + View`，默认包为 `model.view` |
| 编译安全 | 在写入生成源码前统一校验；失败时不留下部分生成输出 |
| Processor 发现 | 手写 `META-INF/services/javax.annotation.processing.Processor` SPI |
| Processor 兼容性 | 独立 fixture 以两种 processor path 顺序编译 EMG、Lombok 1.18.42 与 MapStruct 1.6.3 |

生成模型包含普通字段、getter 和 setter。V1 Converter 生成单对象与列表转换方法；V2 当前不生成 Converter。

## 🧱 模块结构

| 模块 | 职责 |
| --- | --- |
| [`emg-annotations`](emg-annotations/) | 八个公开注解，保持轻量且无额外依赖 |
| [`emg-core`](emg-core/) | 元数据、常量、命名和类型工具 |
| [`emg-processor`](emg-processor/) | Resolver、Validator、Generator、Processor 和手写 SPI |
| [`emg-demo`](emg-demo/) | 同一 Maven reactor 中的 V1/V2 使用与编译示例 |

项目使用 Maven 多模块构建。`emg-processor` 编译自身时设置 `proc=none`，避免 Processor 自处理；消费者通过 `annotationProcessorPaths` 显式加载 Processor。

`integration-fixtures/plain-emg` 与 `integration-fixtures/annotation-processors` 是独立消费者，不属于 reactor 模块。它们只通过 Maven 坐标解析 EMG，分别验证普通 EMG 接入以及 EMG/Lombok/MapStruct 协作。

## ✅ 环境要求

- Java 17 编译目标（`--release 17`）
- Maven，参考构建环境使用 JDK 17

最新稳定发布为 [v1.2.3](https://github.com/forgottenlab/entity-model-generator/releases/tag/v1.2.3)。Maven 构件已通过 GitHub Packages 分发。[测试](#-测试)记录 hosted CI 和 Windows 远程消费者验收结果。

## 📦 快速开始

### 1. 配置 GitHub Packages 下载认证

GitHub Packages 的 Maven 下载需要认证，公开软件包也适用。将 `EMG_PACKAGES_USER` 设为 GitHub 用户名，通过 `EMG_PACKAGES_READ_TOKEN` 提供具有 `read:packages` 和软件包访问权限的 classic PAT。在 `~/.m2/settings.xml` 的 `<servers>` 中添加下列服务器。服务器和消费者 POM 仓库使用相同的 `emg-github` ID。[GitHub Maven registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-apache-maven-registry)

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

### 2. 配置消费者 POM

下面是使用已发布构件的最小消费者 POM。`emg-annotations` 是普通编译依赖，`emg-processor` 放在 `annotationProcessorPaths` 中。两者统一使用 `emg.version`。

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

### 3. 声明最小 View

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

### 4. 编译消费者项目

```bash
mvn clean compile
```

默认生成源码目录为：

```text
target/generated-sources/annotations
```

上例会生成 `com.example.product.model.view.ProductBasicView`，类简单名为 `ProductBasicView`。

Maven 会自动把生成源码加入同一次编译。不需要 Spring、MyBatis、Lombok、运行时反射、额外 YAML、手工 `-s` 或手工注册 generated-sources。

<a name="1-在本地安装-emg"></a>

### 从发布标签安装到本地

如需从源码安装，构建稳定标签并将构件安装到本地 Maven 仓库。

```bash
git clone --branch v1.2.3 --single-branch https://github.com/forgottenlab/entity-model-generator.git
cd entity-model-generator
mvn clean install
```

消费者继续使用相同坐标和 `emg.version`。若已将发布版安装到消费者使用的本地 Maven 仓库，可以省略 `emg-github` 仓库和对应凭据。

## ⚙️ Maven 配置

消费者在 `dependencies` 中声明 `io.github.forgottenlab.emg:emg-annotations`，在 `annotationProcessorPaths` 中声明 `io.github.forgottenlab.emg:emg-processor`。Maven 读取 EMG 构件描述符时会解析 `entity-model-generator` 父 POM，并通过 Processor 的传递依赖解析 `emg-core`。处理器的服务描述文件注册了 `io.github.forgottenlab.emg.processor.AutoModelProcessor`。

标准 Maven 构建会生成、注册并编译 `target/generated-sources/annotations` 中的源码。

### Maven 发布构件

`io.github.forgottenlab.emg` 下的发布集合包含 `entity-model-generator` 父 POM，以及各自包含 JAR 和 POM 的三个模块。`emg-annotations` 提供公开注解，`emg-core` 提供共享元数据和工具，`emg-processor` 提供编译期处理器及服务描述文件。Demo 在 reactor 中构建，独立 fixture 验证消费。两者均排除在部署范围外。

发布演练使用隔离的构建仓库、本地 `file:` staging 仓库，以及三个复制后的 fixture 各自使用的全新本地 Maven 仓库。在仓库根目录用 PowerShell 7.2 或更新版本运行，并切换 JDK 重复演练。每次选择检出目录以外的新输出路径。结果包括 Maven 日志、effective POM、staging 清单和消费者解析记录。日常本地安装请使用快速开始中的 Release 标签。

```ps1
./scripts/Test-MavenPublication.ps1 -OutputDirectory ../emg-staging-verification-jdk17
```

<a name="计划中的-github-packages-访问方式"></a>

### 在 CI 中访问 GitHub Packages

当软件包授予消费者工作流所在仓库读取权限时，工作流可以使用带 `packages: read` 的 `GITHUB_TOKEN`。跨仓库使用前请核对软件包访问权限。服务器 ID 继续使用快速开始中的 `emg-github`。[GitHub Maven registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-apache-maven-registry)

[发布 workflow](.github/workflows/publish-maven.yml) 从 `main` 手动触发。[v1.2.3 发布运行](https://github.com/forgottenlab/entity-model-generator/actions/runs/47104477665) 的验证和发布阶段均已通过。

若版本已存在或部署中途失败，请用已授权的读取权限检查每个坐标和工作流日志。上传失败时可能已有部分文件入库。工作流禁止自动重跑。如果该版本已有任何部分入库，保留现有文件，修正面向新版本准备。核实所选版本尚未使用后，再发起新的手动运行。

## 🧩 V1 标准模型生成

最短的 V1 来源只需要 `@AutoModel`。当启用 Converter 时，参与转换的实体字段必须提供匹配的 public 实例零参 getter：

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

默认生成四个类型：

- `UserDTO`
- `UserBaseResponse`
- `UserListResponse`
- `UserConverter`

`@AutoModel` 的 `generateDto`、`generateBaseResponse`、`generateListResponse` 和 `generateConverter` 可分别关闭对应输出。

字段注解职责如下：

| 注解 | V1 行为 |
| --- | --- |
| `@DtoIgnore` | 从 DTO 中排除字段 |
| `@ResponseIgnore` | 从 BaseResponse 和 ListResponse 中排除字段 |
| `@ListIgnore` | 只从 ListResponse 中排除字段，BaseResponse 保留 |
| `@ResponseAlias("name")` | 在两个 Response 及对应 Converter 映射中使用别名 |

```java
@DtoIgnore
@ResponseIgnore
private String password;

@ResponseAlias("name")
private String nickname;

@ListIgnore
private String internalNote;
```

根据启用的目标，Converter 生成 `toDto`、`toBaseResponse`、`toListResponse` 及对应的列表方法。单对象输入为 `null` 时返回 `null`；列表输入为 `null` 时也返回 `null`；列表中的 `null` 元素会转换为 `null` 元素。

普通字段和包装 `Boolean` 使用 `getXxx()`。primitive `boolean` 优先使用 `isXxx()`，不存在时再使用 `getXxx()`。Getter 必须为 public、实例、零参，且返回类型与字段完全匹配；否则 Processor 在生成任何源码前报告编译错误。

## 🧭 V2 字段分组与自定义 View

V2 通过 `@ViewGroups` 声明字段分组，通过一个或多个 `@AutoView` 请求生成 View。快速开始中的 `ProductEntity` 展示了可独立使用的最短路径，无需附加 `@AutoModel`。

`@AutoView` 是由 `@AutoViews` 容器支持的 Java 可重复注解。通常直接重复书写 `@AutoView`，无需手工使用容器。

字段可以属于一个或多个 group，`@AutoView` 可重复使用，`name` 可覆盖最终类简单名：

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

该示例同时生成 V1 四个标准类型，以及 `UserBasicView` 和 `UserProfileView`。只有 `@AutoView` 时只生成 View；只有 `@AutoModel` 时保持 V1 行为；两者同时存在时共享同一次来源解析并生成两组输出。

View 是否包含字段只由 `@ViewGroups` 决定。`@DtoIgnore`、`@ResponseIgnore`、`@ListIgnore` 和 `@ResponseAlias` 不排除或重命名 View 字段。`@ViewGroups` 使用 `RetentionPolicy.CLASS`，但当前尚未验证从其他模块已编译 class 中读取这些元数据。

如果 `@AutoView("basic")` 没有任何直接声明的非 `static` 字段属于 `basic`，编译会给出指向来源类的缺失 group 诊断。所有 V1/V2 候选都在写入 Filer 前完成整轮预检，因此失败时不会留下部分 `.java` 输出。

View 当前只生成字段、getter 和 setter，不生成 Converter、构造器、builder、record 或 Lombok 代码。

## 🏷️ 命名与包约定

假设来源类型为 `com.example.user.entity.UserEntity`：

| 输出 | 默认类名 | 默认包 |
| --- | --- | --- |
| DTO | `UserDTO` | `com.example.user.model.dto` |
| BaseResponse | `UserBaseResponse` | `com.example.user.model.response` |
| ListResponse | `UserListResponse` | `com.example.user.model.response` |
| Converter | `UserConverter` | `com.example.user.converter` |
| group 为 `basic` 的 View | `UserBasicView` | `com.example.user.model.view` |

V2 BaseName 优先使用 `@AutoModel.value()`；没有 `@AutoModel` 时使用来源类简单名，并移除末尾 `Entity`。默认 View 名为 `BaseName + CapitalizedGroup + View`。`@AutoView.name()` 是可选的完整类简单名覆盖，不能包含包路径。

如果来源包以 `.entity` 结尾，EMG 会替换该后缀；否则在来源包后追加目标包段。group 和 name 必须是合法 Java 标识符且不能是关键字，不会自动 trim。字段和多个 View 的输出顺序保持源码声明顺序。

## 🛡️ 编译期校验

EMG 的处理流程为：

```text
Entity and annotations
  -> shared source metadata
  -> V1/V2 metadata
  -> full-round validation
  -> Java source generation
  -> compilation of generated sources
```

Processor 会在调用 Filer 前校验非 class 输入、非法或空名称、缺失 group、重复目标 FQN、已有源码目标冲突、不支持类型和 Converter getter。任一候选失败都会阻止该轮全部生成，避免只留下部分源码。

类型解析基于编译期 `TypeMirror`，支持 primitive、声明类型、数组、参数化类型、通配符和嵌套类型。同简单名类型冲突时会回退到完整限定名。`TYPEVAR`、`ERROR`、`INTERSECTION`、`UNION`、`NONE` 和 `NULL` 等不支持类型会产生可定位的编译诊断。

V1 和 V2 都只读取来源类直接声明的非 `static` 字段，不收集继承字段。不要手改生成源码。业务扩展应使用继承、组合或手写专属类型。

View 输出带有内部 CLASS retention 的 `EmgGenerated` 标记（generator、source entity、View identity、schema fingerprint），并在编译器 `CLASS_OUTPUT` 中保存 ownership receipt。标记使用已有 annotations 构件，不增加运行时依赖。仅有 dependency 内的标记不能获得复用权限。真实非 clean javac 执行时，只有本地历史 View 的 fingerprint 和实际字段/accessor 签名均匹配当前模型，才允许复用；用户/dependency 同名冲突仍会失败。

增量重建替换 `CLASS_OUTPUT` 但保留生成源码输入时，只有 marker 匹配且编译器给出的源码文件身份与当前 `SOURCE_OUTPUT` 的目标资源完全一致，才允许恢复归属。通过 schema 与结构校验后，EMG 重建 class-output receipt。用户源码中复制的 marker、dependency class 和损坏 receipt 均不满足条件。只有 class 且缺少 receipt 时仍需 clean regeneration；此恢复依赖 JDK Trees API，不支持该 API 的编译器保持 receipt-only 策略。

在 v1.2.2 中，更换 `CLASS_OUTPUT` 后，Windows 文件 URI 的不同拼写可能使保留的 View 被报为已有类型。可执行 `mvn clean compile` 重新生成。[v1.2.3 中的修复](CHANGELOG.zh-CN.md#123---2026-12-03) 对照 Filer 目标核验实际源码，覆盖大小写差异及 Windows 长短路径名，并保留既有 provenance 校验。

所选字段新增、删除、类型或顺序变化时，编译报告 `EMG generated type is stale; clean regeneration is required`。执行 `mvn clean compile` 后重新生成。从 1.2.0 升级时，没有 provenance 的历史输出也需要一次 clean 构建；Processor 不能安全猜测其归属。`emg-annotations` 与 `emg-processor` 版本应保持一致。该策略覆盖 View，不承诺 V1 Converter 增量再生成。删除或重命名 View 声明后，旧输出可能残留到下一次 clean 构建。

## 🎯 Demo 示例

[`emg-demo`](emg-demo/) 中的 [`UserEntity`](emg-demo/src/main/java/io/github/forgottenlab/emg/demo/user/entity/UserEntity.java) 同时使用 `@AutoModel`、两个 `@AutoView`、ignore、alias 和多 group 字段。

完整 reactor 编译会生成并编译：

- `UserDTO`
- `UserBaseResponse`
- `UserListResponse`
- `UserConverter`
- `UserBasicView`
- `UserProfileView`

Demo 还展示了在 service/controller 风格代码中使用生成类型，以及通过手写 `UserLoginResponse` 扩展基础 Response。它不依赖 Spring 或真实 MyBatis。Request 仍然手写，因为接口参数、校验和业务语义不能可靠地仅从 Entity 推导。

## 🧪 测试

[v1.2.3 的 hosted CI](https://github.com/forgottenlab/entity-model-generator/actions/runs/47087921478) 在 Ubuntu 和 Windows 上均通过 Temurin 17、21 验证。四组各通过 84 项 Processor 测试，其中 22 项为增量测试，并使用独立 Maven 仓库构建三种独立消费者配置。

Windows 远程验收使用 JDK 17、21 和全新的消费者本地仓库。在每个 JDK 上，普通 EMG、EMG-first 和 Lombok-first 三组均使用已发布的 Maven 构件成功编译。七个 POM/JAR 均通过认证下载与校验和核对。[v1.2.3 Release](https://github.com/forgottenlab/entity-model-generator/releases/tag/v1.2.3) 提供校验和清单。

历史验证中，[v1.2.2 CI](https://github.com/forgottenlab/entity-model-generator/actions/runs/37617991169) 在 Ubuntu 和 Temurin 17 下通过。[v1.2.2 发布说明](https://github.com/forgottenlab/entity-model-generator/releases/tag/v1.2.2) 记录了 81 项 Processor 测试，其中 19 项为增量测试。

此前也在 Windows 11 上使用 Oracle JDK 17.0.12、21.0.8 和 Maven 3.9.11 在隔离仓库中完成了本地开发版构建。[4c84c88 的 hosted CI 矩阵](https://github.com/forgottenlab/entity-model-generator/actions/runs/46870073506)通过了相同的四组操作系统与 JDK 组合。

| 测试类 | 数量 | 范围 |
| --- | ---: | --- |
| `AutoModelProcessorCompilationTest` | 14 | V1 生成、开关、ignore、alias、多实体与重复编译 |
| `AutoModelProcessorHardeningTest` | 15 | 类型、字段边界、命名、冲突和 getter |
| `AutoModelProcessorSpiTest` | 3 | SPI、ServiceLoader 和 supported annotation types |
| `AutoViewProcessorCompilationTest` | 20 | V2 成功场景、组合、类型、顺序和 retention |
| `AutoViewProcessorValidationTest` | 10 | V2 诊断、冲突与零部分输出 |
| `AutoViewIncrementalCompilationTest` | 22 | 磁盘 javac、保留源码/class、更换 class-output 生命周期、文件身份、过期 schema、外部冲突与 Filer 实验 |

Processor 回归使用真实 `javac`/APT/SPI 路径，包含 touch 未变化 Entity 后显式调用 javac 的非 clean 场景。项目也提供独立消费者和隔离 Maven repository 核验方式。

当不同大小写指向同一文件时，回归检查复用及 stale 诊断。在大小写敏感的文件系统上，回归创建另一个带 marker 的源码并验证它会被拒绝。

annotation processor fixture 使用通用 `ProductEntity`，仅用于验证协作能力，不代表任何真实应用的字段模型。一次 `mvn clean compile` 中，Lombok 提供源类型 accessor，EMG 生成 `ProductAiView`，MapStruct 生成并编译 `ProductMapperImpl`。EMG-first 与 Lombok-first 两个 processor path profile 均已验证，正确性不依赖其中任何顺序。`lombok-mapstruct-binding` 只协调 Lombok 与 MapStruct，不控制 EMG 执行顺序。

从开发版检出目录构建，并将该检出的构件安装到本地 Maven 仓库。

```bash
mvn clean install
```

使用同一个本地 Maven 仓库复现独立消费者检查。

```bash
mvn -f integration-fixtures/plain-emg/pom.xml clean compile
mvn -f integration-fixtures/annotation-processors/pom.xml -Porder-emg-first clean compile
mvn -f integration-fixtures/annotation-processors/pom.xml -Porder-lombok-first clean compile
```

每个 CI 任务使用全新的隔离 Maven 仓库。Reactor 的 `clean install` 执行测试和打包，并安装构件供三个独立消费者命令使用。

## 🛠️ 常见问题与排查

### 没有生成任何类

检查普通 annotations 依赖和 `annotationProcessorPaths` 是否都存在，通过 `mvn -version` 对照上文的构建环境，然后执行 `mvn clean compile`。来源必须是 class，并带有 `@AutoModel` 或 `@AutoView`。仅声明 `@ViewGroups` 不会触发生成。

### 提示 group 不存在或无效

`@AutoView("basic")` 至少需要一个直接声明的非 `static` 字段带有 `@ViewGroups("basic")`。group 不自动 trim，因此 `" basic"` 和 `"basic "` 都是非法值。

### Converter 报告 getter 缺失

当 `generateConverter = true` 时，每个进入已启用目标的字段都需要匹配的 public 实例零参 getter。检查访问级别、参数、返回类型，以及 primitive `boolean` 与包装 `Boolean` 的命名差异。

### IDEA 暂时看不到生成类型

先以 `mvn clean compile` 结果为准，再检查 `target/generated-sources/annotations`。部分 IDEA 版本或导入方式可能需要将该目录标记为 Generated Sources Root；这不影响 Maven 构建。

### `@ResponseAlias` 为什么不影响 View

它只控制 V1 Response 和 Converter 映射。View 成员由 `@ViewGroups` 独立决定，并保留实体原字段名。

### 能否从 Maven Central 直接下载

EMG 通过 GitHub Packages 分发。请使用[快速开始](#-快速开始)中的 Maven 认证配置，或从 `v1.2.3` 标签安装到本地。Maven Central 分发不在本次发布的已验证范围内。

### GitHub Packages 返回 HTTP 401 或 403

确认 POM 中的仓库 ID 与 Maven settings 中的服务器 ID 都是 `emg-github`。检查 Maven 进程能否读取用户名和 token 环境变量，并确认 token 有权读取软件包。

## ⚠️ 当前限制

- v1.2.3 已验证 Maven 分发和独立消费者构建。生产环境就绪性及独立 fixture 之外的应用回归尚未验证。
- Gradle、JDK 25 尚未验证，Maven Central 分发不在本次发布的已验证范围内。
- 不支持 JoinView、View Converter 或 SQL 解析。
- 不支持配置自定义输出包；View 固定使用 `model.view` 约定。
- 只收集来源类直接声明的非 `static` 字段，不收集继承字段。
- 尚未验证跨模块读取已编译 `@ViewGroups` CLASS retention 元数据。
- Request 不自动生成；复杂联表、聚合结果和复杂 Projection 仍应手写。
- View 不生成构造器、builder、record 或 Lombok 代码。

## 🗺️ 路线图

V1 标准模型和 V2 字段分组单表 View 已实现。v1.2.3 已完成 GitHub Packages 正式发布及独立 Maven 消费者验收。使用正式构件的真实应用回归仍待执行。

Java 25 兼容性尚未验证。Maven Central 分发仍不在当前交付范围内。JoinView、View Converter、SQL 解析和自定义输出包继续延期。Gradle 仍在当前验证范围之外。

路线图记录后续方向。具体发布范围和时间另行确认。

## 🤝 贡献与反馈

欢迎通过 [GitHub Issues](https://github.com/forgottenlab/entity-model-generator/issues) 报告可复现问题或提出聚焦建议。提交修改时，请保持范围小、兼容现有 V1/V2 API，并同步相关测试和中英文 README。

项目源于实际业务中反复维护 DTO、Response 和 Converter 的痛点，也感谢在学习、使用和反馈过程中提供帮助的人。

## 📜 许可证

本项目采用 [Apache License 2.0](LICENSE)。



