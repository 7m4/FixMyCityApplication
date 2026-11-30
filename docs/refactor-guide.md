# Flutter refactor guide

This incremental refactor is on the `refactor/unify-ui-separate-logic` branch, not on `main`.

## Principles
- UI themes: `lib/core/theme/` is the design source of truth.
- Reusable presentation: `lib/core/widgets/` for shared components.
- Feature-owned widgets: `features/<feature>/presentation/widgets/`.
- Feature state and API orchestration: `features/<feature>/presentation/controllers/` (ChangeNotifier).
- API request and response code stays in existing `lib/core/network/` repositories until moved feature-by-feature.
- Screens compose widgets and handle navigation and transient UI feedback only.
- Preserve existing routes, endpoint contracts and public widget constructors while migrating.

## Implemented scope
- Unified global app bar, button, card, text, input and loading styles.
- Consolidated existing button variants on `AppButton` while preserving compatibility widgets.
- Login screen split into `LoginController`, `LoginHeader`, `LoginForm`, and route screen.
- Reports screen split into `ReportsController`, `ReportsList`, and shared `AppMessageState`.
- Existing reports pagination/refresh generation guard and server-side paging preserved.

## Follow-up (not completed by this PR)
- Apply the same screen/controller/widgets split to registration, report creation, employee and admin flows.
- Move feature API repositories to each feature's data folder after checking all call sites.
- Replace remaining inline presentation styles with tokens and shared widgets.
- Add widget tests and test controller errors/pagination with a mockable API boundary.
- Run `flutter pub get && dart format lib && flutter analyze && flutter test` in a Flutter SDK environment.

Do not delete legacy button adapters before all their imports have been migrated.
