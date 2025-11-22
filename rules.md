# PartTimePal Project Rules and Guidelines

## 1. Architecture Principles

* Use feature-first Clean Architecture.
* Separate layers into **data**, **domain**, and **presentation**.
* Keep UI logic inside **presentation** and business logic inside **domain**.
* Use **BLoC** for state management.
* Implement **get_it + injectable** for dependency inversion.
* All Firebase and external logic stays in **data**.

## 2. Folder Structure Rules

```
lib/
  core/
  config/
    di/
  features/
    auth/
      data/
      domain/
      presentation/
    location/
    talents/
    jobs/
    chat/
    confirmation/
```

* Each feature must follow the same pattern.
* Never import `data` into `presentation` directly.
* Only usecases are allowed to be called from BLoC.

## 3. Firebase Rules

* Always create Firestore models with `.toMap()` and `.fromMap()`.
* Every user must have a Firestore document created at sign-up.
* Collections must follow:

  * `users/`
  * `talents/`
  * `jobs/`
  * `chats/`
  * `confirmations/`

## 4. Dependency Injection Rules

* All services, repositories, and datasources must be registered in `injectable`.
* Use `@LazySingleton` for long-lived dependencies.
* Use `@factoryMethod` for BLoC instances.

## 5. BLoC Rules

* Keep events and states clean and minimal.
* Do not perform async logic in the UI layer.
* BLoC must call usecases only.
* Use `equatable` for all events and states.

## 6. Code Style Rules

* Use lowerCamelCase for variables.
* Use UpperCamelCase for classes.
* Every file must have a clear purpose.
* Avoid God-classes or mixed responsibility.

## 7. Commit Rules

* Use clear commit messages:

  * `feat(auth): add sign-in usecase`
  * `fix(chat): resolve message stream issue`
  * `refactor(di): cleanup injectable config`
* Do not commit debug or temporary files.

## 8. Testing & Validation Rules

* Each feature must contain basic unit tests for:

  * Usecases
  * BLoC logic
* Authentication must handle:

  * email formatting
  * password errors

## 9. Scalability Guidelines

* Do not nest collections unnecessarily.
* Keep queries light (under 10 fields when possible).
* Place long-running logic in Cloud Functions.

## 10. Security Rules

* Firestore must enforce user-level read/write permissions.
* Chat must only be accessible by two involved users.
* Jobs can only be edited by the creator.
* Talents can only be edited by their owner.

## 11. UI Rules

* Keep UI logic declarative.
* Use Flutter widgets with minimal logic.
* Use responsive sizing for mobile.

## 12. Documentation Rules

* Each feature must include:

  * README.md explaining flow
  * API notes (if using cloud functions)
  * Data model description

## 13. Deployment Rules

* Firebase keys must stay out of GitHub.
* Use `.env` for API-sensitive data.
* Staging and production environments must be separate.

---

## Flutter Official Guidelines (Integrated)

* Follow Flutter's modern best practices for clean, maintainable code.
* Apply SOLID principles and prefer composition over inheritance.
* Keep widgets immutable; use `StatelessWidget` wherever possible.
* Structure code feature-wise using presentation, domain, and data layers.
* Use `go_router` for navigation following declarative patterns.
* Apply Dart's Effective guidelines for naming, organization, null safety, and async operations.
* Ensure concise and declarative UI with reusable small widgets.
* Use `json_serializable` for JSON parsing and `build_runner` for code generation.
* Enforce lint rules using `analysis_options.yaml` with Flutter lints.
* Prefer Streams and Futures for async patterns; avoid heavy logic in build methods.
* Use isolates via `compute()` for heavy tasks (parsing, processing).
* Apply structured logging using `dart:developer` instead of print.
* Build responsive UIs using `LayoutBuilder`, `MediaQuery`, and builder patterns.
* Use Material 3 theming with centralized `ThemeData` and custom extensions.
* Store assets properly and provide loading/error builders for images.
* Ensure accessibility: contrast ratios, dynamic text scaling, semantic labels.
* Write tests (unit, widget, integration) following Arrange-Act-Assert.
* Document public APIs using `dartdoc` and avoid redundant comments.
  This ruleset ensures the PartTimePal project remains scalable, clean, and easy to maintain.
