# Database Foundation (Phase 1)

This folder contains the first development artifact for the Student Attendance Monitoring System: the baseline relational schema for Phase 1 foundation modules.

## Included tables

- `roles`
- `users`
- `user_roles`
- `semesters`
- `students`
- `instructors`
- `subjects`
- `sections`
- `enrollments`
- `class_schedules`

## Apply the schema (SQLite)

```bash
sqlite3 /tmp/cic_attendance.db ".read database/schema.sql"
```

## Notes

- Semester reporting is modeled around `semesters` and `class_schedules`.
- `enrollments` links students to sections per semester.
- Attendance-specific tables (class sessions, attendance logs, audit trail) are planned for the next implementation phase.
