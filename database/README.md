# Database Foundation (Phase 1 + Phase 2)

This folder contains the baseline relational schema for the Student Attendance Monitoring System, covering Phase 1 foundation and Phase 2 core attendance modules.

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
- `class_sessions`
- `attendance_records`
- `attendance_audit_logs`

## Apply the schema (SQLite)

```bash
sqlite3 /tmp/cic_attendance.db ".read database/schema.sql"
```

## Notes

- Semester reporting is modeled around `semesters`, `class_schedules`, and `class_sessions`.
- `enrollments` links students to sections per semester.
- `class_sessions` supports automatic or manual class session entries.
- `attendance_records` stores attendance status per student per class session.
- `attendance_audit_logs` keeps an audit trail for insert, update, and delete actions on attendance.
