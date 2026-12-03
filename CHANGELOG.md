# Changelog

All notable changes to this project will be documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.2.3] - 2026-12-03

### Added

- Prepare Maven publication of the parent POM, annotations, core, and processor, with a local staging rehearsal that verifies standalone consumers. GitHub Packages publication is pending.

### Fixed

- Recover ownership of a retained View when Windows file URIs use different casing or short and long names for the same generated source. Stale schema and external type checks still apply.

### Changed

- Configure Ubuntu and Windows verification with Temurin JDK 17 and 21, keeping Java 17 as the compilation target. Each job builds EMG and checks the standalone consumers in an isolated Maven repository.

## [1.2.2] - 2026-10-07

### Fixed

- Recover View ownership when `CLASS_OUTPUT` is replaced but the generated source remains at the current compiler `SOURCE_OUTPUT` target.
- Restore the ownership receipt after validating the retained View. Preserve stale schema, external type conflict, and invalid provenance diagnostics.

## [1.2.1] - 2026-10-07

### Added

- Introduce the internal `@EmgGenerated` provenance marker and compiler-output ownership receipts, with incremental javac regression tests.
- Include standalone Maven fixtures for plain EMG and combined Lombok and MapStruct processing.

### Fixed

- Distinguish locally owned generated Views from user and dependency types, and diagnose stale schemas before reusing outputs.
- Preserve existing public annotations. Upgrading from 1.2.0 requires one clean regeneration of Views created without provenance.
