# Project Architecture & Coding Standards

- **Tech Stack:** Flutter, Dart, Clean Architecture, `dartz` (`Either<Failure, T>`), `Equatable`, `flutter_bloc` / `Cubit`.
- **Testing Stack:** `flutter_test`, `mocktail`, `bloc_test`.

# Critical Safety Rules (Strict Read-Only Protection)

1. **NEVER modify `lib/` during testing:** When asked to write, generate, or fix tests, treat the entire `lib/` directory as 100% READ-ONLY. You are strictly forbidden from editing, refactoring, formatting, or deleting any file inside `lib/`.
2. **Write only in `test/`:** All generated test files must be placed strictly inside the `test/` directory.
3. **Do not invent classes:** Always read and import the exact `Failure` classes, Entities, Models, and Repository interfaces already defined in the project. Never invent fake error classes or methods.

# Unit Testing Conventions

1. **Folder Mirroring:** Mirror the exact folder structure and exact folder names of `lib/` inside `test/` (e.g., `lib/features/people/domain/usecases/` must map to `test/features/people/domain/usecases/` without adding or removing underscores).
2. **File Naming:** Every source file must have its own separate test file named `<original_file_name>_test.dart`.
3. **Test Structure:**
   - Use `setUp()` to initialize mocks, the System Under Test (SUT), and test fixtures.
   - Group tests logically using `group()` and `test()`.
   - Follow the **Arrange – Act – Assert** pattern.
   - Cover all execution branches: Happy paths (`Right`), edge cases (null, empty lists, `Right(false)` vs `Right(true)`), and all failure paths (`Left(Failure)`).
   - Always verify mock calls with `verify(() => ...).called(1)` and ensure no unexpected calls with `verifyNoMoreInteractions(...)`.
4. **Auto-Verification:** After generating any test file, always run `flutter test <test_file_path>` via the terminal to verify that all tests compile and pass before finishing.

# Flutter Rules & Quota Saving

- NO Browser Tools: Never use browser sub-agents or open web previews.
- Targeted Reading: Read ONLY files tagged with `@` or directly required.
- Ignore Folders: Never scan `/build`, `/.dart_tool`, `/android`, `/ios`, or `*.g.dart`.
- No Pub Commands: NEVER run `flutter pub get`, `flutter pub upgrade`, or edit `pubspec.yaml`.
