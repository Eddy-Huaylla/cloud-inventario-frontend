# Contributing to UPN Inventario Frontend

This document outlines the workflow, architecture standards, branching strategy, and release guidelines for contributing to the **UPN Inventario Frontend** (Flutter & Dart).

---

## 🌿 Branching Strategy

This repository follows the **GitFlow** branching model:

- `main` — Production-ready application code. Every release is marked with a semantic versioning tag (`*.*.*`).
- `develop` — Active integration branch for development.
- `feature/*` — Feature branches cut from `develop` and merged back into `develop` via pull/merge request.
- `release/*` — Release preparation branches for version bumps, changelog updates, and stabilization.
- `hotfix/*` — Urgent production fixes branched directly from `main`.

---

## 🏷️ Release & Deployment Workflow (Semantic Versioning)

Production releases follow Semantic Versioning (`*.*.*`, e.g., `0.1.0`, `1.0.0`):

1. Create a release branch from `develop`:
   ```bash
   git checkout develop
   git checkout -b release/0.1.0
   ```
2. Update the application version in [`pubspec.yaml`](./pubspec.yaml) (e.g., `version: 0.1.0+1`).
3. Update [`CHANGELOG.md`](./CHANGELOG.md), moving entries from `[Unreleased]` to the new release section `[X.Y.Z] - YYYY-MM-DD`.
4. Commit the release preparation:
   ```bash
   git commit -m "chore(release): 0.1.0"
   ```
5. Merge `release/0.1.0` into `main` and back into `develop`.
6. Create an annotated, signed tag on `main`:
   ```bash
   git tag -s 0.1.0 -m "Release version 0.1.0"
   git push origin 0.1.0
   ```
7. Pushing tags to GitHub triggers the automated deployment pipeline to Azure Storage Static Website.

---

## 🏛️ Architecture & Coding Standards

This project enforces strict **MVVM (Model-View-ViewModel)** architecture:

```text
lib/
├── models/       # Pure Dart classes with fromJson / toJson serialization
├── services/     # Stateless HTTP clients communicating with Azure REST API
├── viewmodels/   # Business logic and state management using ChangeNotifier
├── views/        # Flutter UI widgets listening to ViewModels via ListenableBuilder
└── theme/        # Centralized theme definitions (AppColors, AppTextStyles, AppTheme)
```

- **Views** must NEVER call `http` services directly; all actions flow through a `ViewModel`.
- **ViewModels** do not contain `BuildContext` references or UI widgets.
- Use [`AppColors`](file:///home/web/sites/cloud/UPN-INVENTARIO2/lib/theme/app_colors.dart) and [`AppTheme`](file:///home/web/sites/cloud/UPN-INVENTARIO2/lib/theme/app_theme.dart) for all styling instead of hardcoded colors.

---

## 🛠️ Development & Quality Checks

Run the following checks before committing code:

1. **Static Analysis:**
   ```bash
   flutter analyze
   ```
2. **Format Code:**
   ```bash
   dart format lib/ test/
   ```
3. **Run Unit & Widget Tests:**
   ```bash
   flutter test
   ```
4. **Verify Web Release Build:**
   ```bash
   flutter build web --release
   ```

---

## 📝 Commit Style

Commit messages must adhere strictly to the **Conventional Commits** specification (v1.0.0):

```text
<type>(<scope>): <description>

[optional body]
```

- **Types:** `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`.
- Keep the subject line imperative, concise, and under 72 characters.
- Sign all commits using GPG (`git commit -S` or `commit.gpgsign = true`).

---

## 📋 Changelog Maintenance

This project follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
- Every functional change must include a bullet point under `## [Unreleased]` in [`CHANGELOG.md`](./CHANGELOG.md).
- Use standard sections: `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed`, `### Security`.
