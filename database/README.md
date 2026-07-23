# Database Foundation (Phase 1 to Phase 4)

This folder contains the relational schema for the Student Attendance Monitoring System, covering Phase 1 foundation, Phase 2 core attendance, Phase 3 reporting, and Phase 4 administration.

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
- `system_settings`
- `semester_archives`

## Included views (Phase 3 reporting)

- `vw_semester_attendance_sheet`
- `vw_student_attendance_summary`
- `vw_class_attendance_summary`
- `vw_attendance_dashboard_stats`

## Apply the schema (SQLite)

```bash
sqlite3 /tmp/cic_attendance.db ".read database/schema.sql"
```

## Run system checks (SQLite)

```bash
sqlite3 /tmp/cic_attendance.db "PRAGMA foreign_key_check;"
sqlite3 /tmp/cic_attendance.db "PRAGMA integrity_check;"
```

## Notes

- Semester reporting is modeled around `semesters`, `class_schedules`, and `class_sessions`.
- `enrollments` links students to sections per semester.
- `class_sessions` supports automatic or manual class session entries.
- `attendance_records` stores attendance status per student per class session.
- `attendance_audit_logs` is automatically populated by triggers for insert, update, and delete actions on attendance.
- `system_settings` stores configurable attendance defaults such as late threshold and status options.
- `semester_archives` tracks archival actions for completed terms.
