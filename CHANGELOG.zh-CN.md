# 更新日志

本文记录项目面向使用者的重要变更，格式遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)。

## [Unreleased]

## [1.2.3] - 2026-12-03

### Added

- 准备父 POM、Annotations、Core 和 Processor 的 Maven 发布，并提供验证独立消费者的本地 staging 演练。GitHub Packages 发布仍待验证。

### Fixed

- 当 Windows 文件 URI 使用不同大小写或长短路径名且指向同一生成源码时，恢复保留 View 的归属。过期 schema 与外部类型检查继续生效。

### Changed

- 配置 Ubuntu 和 Windows 上的 Temurin JDK 17、21 验证组合，编译目标仍为 Java 17。每个任务使用独立的 Maven 仓库构建 EMG 并验证独立消费者。

## [1.2.2] - 2026-10-07

### Fixed

- 当 `CLASS_OUTPUT` 被替换，且生成源码仍位于当前编译器的 `SOURCE_OUTPUT` 目标时，恢复 View 归属。
- 校验保留的 View 后恢复 ownership receipt，保留过期 schema、外部类型冲突及无效 provenance 的诊断。

## [1.2.1] - 2026-10-07

### Added

- 引入内部 `@EmgGenerated` provenance 标记与编译输出的 ownership receipt，并增加 javac 增量回归测试。
- 提供普通 EMG 消费者以及与 Lombok、MapStruct 组合处理的独立 Maven fixture。

### Fixed

- 区分本地生成的 View、用户类型与依赖类型，并在复用生成物前诊断过期 schema。
- 保持已有公开注解。从 1.2.0 升级时，缺少 provenance 的 View 需要一次 clean regeneration。
