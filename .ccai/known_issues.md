# Known Issues

1. **Dependency Conflict: isar_generator vs injectable_generator**

Problem: `injectable_generator` requires the latest Dart analyzer, while `isar_generator` (3.x) is constrained to an older analyzer (<6.0.0).

Priority: High (Blocked initial setup)

Status: Resolved

Resolution: Adopted Option B. Removed `injectable` and `injectable_generator`. We are keeping `GetIt` for manual dependency injection and retaining `Isar`.

Lessons Learned: Always verify generator dependencies (especially analyzer constraints) when mixing heavily code-generated packages like Isar, Riverpod, and Injectable in a new Flutter project.