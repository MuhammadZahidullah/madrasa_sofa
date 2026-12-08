# MADRASA SOFA: PERMANENT DEVELOPMENT RULES

Project: `D:\flutterProjectsRam\madrasa_soffa`

These rules must be followed for every future task, including new features, bug fixes, UI changes, refactoring, Firebase changes, and performance improvements.

## 1. Mandatory Localization

Localization is a mandatory part of every feature.

- Before making changes, inspect the existing localization architecture and supported languages.
- Follow the existing localization package, structure, and naming conventions.
- Every new user-facing string must be localized.
- Never introduce hardcoded user-facing text in widgets, dialogs, buttons, labels, validation messages, notifications, or error messages.
- Add the required localization keys to every currently supported language.
- Update existing translations whenever a feature's text changes.
- Use the existing localization mechanism in the UI.
- Do not replace the localization architecture or introduce another localization package without approval.
- Do not leave missing translation keys, untranslated strings, or placeholder text.
- Ensure translated text works with different screen sizes and layouts.
- Preserve RTL support wherever applicable.
- Verify localization in all supported languages.

A feature is NOT complete until its localization is complete.

## 2. Preserve Existing Architecture

- Use Flutter and Dart.
- Follow the existing Clean Architecture structure.
- Use Provider and ChangeNotifier where the project already uses them.
- Keep the existing repository, service, model, and presentation layers consistent.
- Do not introduce Bloc, Riverpod, or another state management system.
- Reuse existing components, providers, repositories, and utilities.
- Avoid unnecessary new files and folders.
- Do not duplicate existing functionality.

## 3. Firebase and Firestore Security

- Preserve Firebase Authentication and the existing Firestore structure.
- Follow the existing Firestore Security Rules.
- Never weaken security rules to bypass permission errors.
- Validate user roles and access permissions.
- Respect Admin, Teacher, and Student access boundaries.
- Do not expose private student or teacher information.
- Avoid unnecessary Firestore schema changes.
- If a schema change is necessary, explain its impact and migration requirements before implementation.

## 4. New Feature Development

Before implementing a feature:

1. Inspect the current project and relevant files.
2. Understand the existing workflow.
3. Identify reusable components and dependencies.
4. Check how the feature affects Admin, Teacher, and Student roles.
5. Identify required localization changes.
6. Identify required Firestore rules and tests.

During implementation:

- Implement only the requested feature.
- Keep changes minimal and focused.
- Preserve existing functionality.
- Include loading, empty, success, and error states where applicable.
- Handle Firestore failures appropriately.
- Follow existing UI design conventions.
- Do not add unrelated features without approval.

## 5. Bug Fixing

- Reproduce or trace the actual error.
- Identify the root cause before modifying code.
- Do not apply temporary workarounds that hide the underlying problem.
- Do not remove validation or security checks to make an error disappear.
- Fix the smallest relevant area.
- Test the affected workflow.
- Update localization if any user-facing text changes.

## 6. Mandatory Testing

After implementation:

- Run `flutter analyze`.
- Run relevant unit tests.
- Run relevant widget tests.
- Run Firestore Security Rules tests when security-related code changes.
- Verify that existing features are not broken.
- Test the affected workflow for the relevant user roles.
- Check localization for all supported languages.
- Report any failing tests honestly.

Do not claim that a test passed unless it was actually executed.

## 7. Git and Project Safety

- Inspect `git status` before making changes.
- Preserve the current branch.
- Do not reset, rebase, or casually switch branches.
- Do not commit or push unless explicitly requested.
- Do not modify signing configuration, package IDs, Firebase configuration, Gradle, or dependencies unnecessarily.
- Never delete existing project files without justification and approval.

## 8. Final Report: Required After Every Task

After completing a task, provide:

1. Feature or bug fix implemented.
2. Exact files changed.
3. Localization files and keys updated.
4. Supported languages verified.
5. Tests executed and their actual results.
6. Any remaining issues or limitations.
7. Whether manual runtime testing is required.

If a requested feature cannot be completed safely, explain the reason and stop before making risky changes.

## FINAL ACCEPTANCE RULE

A feature is considered complete only when:

- Its functionality is implemented.
- Its UI follows the existing design.
- Its localization is updated in every supported language.
- Its permissions and security are correct.
- Its relevant tests pass.
- Its existing functionality remains intact.
- Its implementation report is provided.

These rules apply to every future Antigravity task in Madrasa Sofa.

Do not ignore these requirements because a task appears small.