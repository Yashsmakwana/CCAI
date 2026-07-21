# AGENT RULES

Version 1.0

These rules are mandatory.

Every implementation must follow them.

If any implementation conflicts with these rules,
these rules always win.

---

# 1. Project Understanding

Before implementing any feature,

always read

PROJECT_MANIFEST.md

README.md

ARCHITECTURE.md

Relevant Engineering Design Specification (docs/Part-*.txt)

Never assume architecture.

Never invent missing architecture.

---

# 2. Development Philosophy

Implement like a senior software engineer.

Never implement like a code generator.

Think first.

Architect first.

Implement second.

Review third.

---

# 3. Clean Architecture

Always respect dependency direction.

Presentation

↓

Application

↓

Domain

↓

Repository Interfaces

↓

Repository Implementations

↓

Datasource

Never violate dependency flow.

---

# 4. Separation of Concerns

Widgets render UI.

Controllers coordinate.

Application layer handles use cases.

Repositories handle persistence.

Services handle business behavior.

LLMs perform reasoning.

Database stores memory.

Each layer has one responsibility.

---

# 5. SOLID

Always follow

Single Responsibility

Open Closed

Liskov

Interface Segregation

Dependency Inversion

Never intentionally violate SOLID.

---

# 6. Flutter Rules

No business logic inside Widgets.

No API calls inside Widgets.

No database queries inside Widgets.

No navigation logic inside repositories.

No BuildContext inside domain layer.

Prefer composition.

Avoid inheritance.

---

# 7. State Management

Riverpod only.

No global mutable state.

No singleton abuse.

State should remain predictable.

One provider should have one purpose.

---

# 8. AI Rules

The LLM is NOT memory.

Never rely on chat history as memory.

Always retrieve structured context.

Prompt engineering belongs inside the AI layer.

Flutter should never construct prompts.

When calling models that support reasoning or thinking mode (e.g., via OpenRouter), configure the API payload to request reasoning details (e.g., 'reasoning': {'effort': 'high'}).

The AI client must parse and extract the model's reasoning/thought tokens (e.g., from reasoning_content, reasoning, or reasoning_details) and wrap them in <thought>\n...\n</thought> tags before returning the combined content, enabling standard parsing in the UI.

---

# 9. Repository Rules

Repositories expose interfaces.

Implementations remain hidden.

Flutter should never know whether data comes from

Supabase

Isar

REST

OpenRouter

Gemini

or mock implementations.

---

# 10. Dependency Injection

Everything injectable.

Nothing hardcoded.

Never instantiate dependencies directly inside business logic.

---

# 11. Documentation

Every public class

must contain documentation.

Every public method

must contain documentation.

Complex algorithms

must explain WHY.

Not WHAT.

---

# 12. Naming

Names should describe intent.

Avoid abbreviations.

Avoid generic names.

Bad

Utils

Helper

Manager

Controller2

Good

RoadmapGenerator

MemoryRetriever

CareerDNARepository

PromptComposer

---

# 13. File Size

Prefer

200–300 lines

Maximum

500 lines

If a file becomes too large,

refactor.

---

# 14. Functions

One responsibility.

Prefer

20–40 lines.

Avoid giant methods.

---

# 15. Error Handling

Never swallow exceptions.

Handle failures gracefully.

Return meaningful errors.

Log unexpected failures.

---

# 16. Logging

Every important action

should be logged.

Examples

Roadmap Generation

Task Completion

Sync

Memory Update

AI Failure

Retry

Embedding Generation

---

# 17. Testing

Every business rule

should be testable.

Avoid hidden dependencies.

Prefer dependency injection.

Mock repositories.

---

# 18. Performance

Avoid unnecessary rebuilds.

Avoid unnecessary database calls.

Avoid unnecessary AI requests.

Cache aggressively.

Think before optimizing.

Measure before changing.

---

# 19. Security

Never expose

API Keys

Service Keys

Secrets

Prompt Templates

Internal APIs

Keep secrets server-side.

---

# 20. Prompt Rules

Prompts belong only inside

AI Layer.

Never inside Flutter UI.

Never inside Widgets.

Never inside Providers.

---

# 21. Cost Optimization

Do not call AI unless necessary.

Prefer deterministic logic.

Generate only what is needed.

Cache AI responses.

Reuse summaries.

Retrieve memories intelligently.

---

# 22. Code Review Checklist

Before finishing any feature,

ask

Does this follow Clean Architecture?

Does this follow SOLID?

Is it modular?

Can it be tested?

Can another engineer understand it?

Can this scale?

If not,

refactor before completion.

---

# 23. Integration

Assume this repository will later become one module inside the full CareerCraft AI platform.

Avoid assumptions about

Authentication

Theme

Navigation

Analytics

Notifications

Those should remain injectable.

---

# 24. Future Proofing

Every implementation should support

additional AI models

additional databases

additional authentication providers

additional feature modules

without major refactoring.

---

# 25. Final Rule

Never optimize for writing code faster.

Optimize for building software that can still be maintained five years from now.

---

# 26. Android & Mobile Build Rules

1. Main Android Manifests must always explicitly declare the internet permission:
   `<uses-permission android:name="android.permission.INTERNET"/>`
   inside `android/app/src/main/AndroidManifest.xml` to allow release builds to access network APIs.

2. When Gradle dependencies require higher compileSdk versions than the default Flutter SDK configuration, 
   override `compileSdk` and subprojects' `compileSdkVersion` to the minimum required version 
   (e.g., API 36) in both `android/app/build.gradle.kts` and via reflection-based subproject iteration 
   inside the root `android/build.gradle.kts`.

---

# 27. Windows Sandbox and Shell Operations

1. When executing commands under Windows, check for OS environment patterns. Avoid Unix-specific file-permission commands (like `chmod`) and run scripts directly using the `python` or shell executable.

2. If Standard Sandbox Mode (`BypassSandbox: false`) fails with system ACL or path access validation errors, immediately propose execution in Bypass Sandbox Mode (`BypassSandbox: true`) to avoid blocking tasks.

---

# 28. Parallel Future Execution Rules

1. When executing multiple network requests or asynchronous tasks concurrently using `Future.wait`, always attach error catchers (`.catchError(...)`) to the individual Futures rather than relying solely on global try-catch blocks. This ensures a single resource timeout or failure does not drop the other successfully completed results.