PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS roles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    email TEXT UNIQUE,
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS user_roles (
    user_id INTEGER NOT NULL,
    role_id INTEGER NOT NULL,
    assigned_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, role_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS semesters (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'planned' CHECK (status IN ('planned', 'active', 'completed', 'archived')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (date(start_date) <= date(end_date))
);

CREATE TABLE IF NOT EXISTS students (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_number TEXT NOT NULL UNIQUE,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    middle_name TEXT,
    sex TEXT CHECK (sex IN ('male', 'female', 'other')),
    birthdate TEXT,
    email TEXT UNIQUE,
    phone TEXT,
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS instructors (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    employee_number TEXT NOT NULL UNIQUE,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    middle_name TEXT,
    email TEXT UNIQUE,
    phone TEXT,
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS subjects (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    code TEXT NOT NULL UNIQUE,
    title TEXT NOT NULL,
    units REAL NOT NULL DEFAULT 3 CHECK (units > 0),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS sections (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    program TEXT NOT NULL,
    year_level INTEGER NOT NULL CHECK (year_level >= 1),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (name, program, year_level)
);

CREATE TABLE IF NOT EXISTS enrollments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    semester_id INTEGER NOT NULL,
    section_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'enrolled' CHECK (status IN ('enrolled', 'dropped', 'completed')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (semester_id, section_id, student_id),
    FOREIGN KEY (semester_id) REFERENCES semesters(id) ON DELETE RESTRICT,
    FOREIGN KEY (section_id) REFERENCES sections(id) ON DELETE RESTRICT,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS class_schedules (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    semester_id INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    section_id INTEGER NOT NULL,
    instructor_id INTEGER NOT NULL,
    day_of_week TEXT NOT NULL CHECK (day_of_week IN ('monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday')),
    start_time TEXT NOT NULL,
    end_time TEXT NOT NULL,
    room TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (time(start_time) < time(end_time)),
    FOREIGN KEY (semester_id) REFERENCES semesters(id) ON DELETE RESTRICT,
    FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE RESTRICT,
    FOREIGN KEY (section_id) REFERENCES sections(id) ON DELETE RESTRICT,
    FOREIGN KEY (instructor_id) REFERENCES instructors(id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS class_sessions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    class_schedule_id INTEGER NOT NULL,
    session_date TEXT NOT NULL,
    start_time TEXT NOT NULL,
    end_time TEXT NOT NULL,
    room TEXT,
    generation_mode TEXT NOT NULL DEFAULT 'auto' CHECK (generation_mode IN ('auto', 'manual')),
    status TEXT NOT NULL DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'completed', 'cancelled')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (time(start_time) < time(end_time)),
    UNIQUE (class_schedule_id, session_date),
    FOREIGN KEY (class_schedule_id) REFERENCES class_schedules(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS attendance_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    class_session_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('present', 'late', 'absent', 'excused')),
    remarks TEXT,
    recorded_by_user_id INTEGER,
    recorded_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_user_id INTEGER,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (class_session_id, student_id),
    FOREIGN KEY (class_session_id) REFERENCES class_sessions(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT,
    FOREIGN KEY (recorded_by_user_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (updated_by_user_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS attendance_audit_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    attendance_record_id INTEGER,
    class_session_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    action TEXT NOT NULL CHECK (action IN ('insert', 'update', 'delete')),
    old_status TEXT CHECK (old_status IS NULL OR old_status IN ('present', 'late', 'absent', 'excused')),
    new_status TEXT CHECK (new_status IS NULL OR new_status IN ('present', 'late', 'absent', 'excused')),
    changed_by_user_id INTEGER,
    reason TEXT,
    changed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (attendance_record_id) REFERENCES attendance_records(id) ON DELETE SET NULL,
    FOREIGN KEY (class_session_id) REFERENCES class_sessions(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE RESTRICT,
    FOREIGN KEY (changed_by_user_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);
CREATE INDEX IF NOT EXISTS idx_students_number ON students(student_number);
CREATE INDEX IF NOT EXISTS idx_instructors_number ON instructors(employee_number);
CREATE INDEX IF NOT EXISTS idx_subjects_code ON subjects(code);
CREATE INDEX IF NOT EXISTS idx_enrollments_semester_section ON enrollments(semester_id, section_id);
CREATE INDEX IF NOT EXISTS idx_class_schedules_semester_section ON class_schedules(semester_id, section_id);
CREATE INDEX IF NOT EXISTS idx_class_sessions_schedule_date ON class_sessions(class_schedule_id, session_date);
CREATE INDEX IF NOT EXISTS idx_attendance_records_session ON attendance_records(class_session_id);
CREATE INDEX IF NOT EXISTS idx_attendance_records_student ON attendance_records(student_id);
CREATE INDEX IF NOT EXISTS idx_attendance_audit_record ON attendance_audit_logs(attendance_record_id);
CREATE INDEX IF NOT EXISTS idx_attendance_audit_session_student ON attendance_audit_logs(class_session_id, student_id);

CREATE TABLE IF NOT EXISTS system_settings (
    setting_key TEXT PRIMARY KEY,
    setting_value TEXT NOT NULL,
    value_type TEXT NOT NULL DEFAULT 'text' CHECK (value_type IN ('text', 'integer', 'real', 'boolean', 'json', 'date', 'time')),
    description TEXT,
    updated_by_user_id INTEGER,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (updated_by_user_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS semester_archives (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    semester_id INTEGER NOT NULL UNIQUE,
    archived_by_user_id INTEGER,
    archived_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    FOREIGN KEY (semester_id) REFERENCES semesters(id) ON DELETE CASCADE,
    FOREIGN KEY (archived_by_user_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_students_name ON students(last_name, first_name);
CREATE INDEX IF NOT EXISTS idx_instructors_name ON instructors(last_name, first_name);
CREATE INDEX IF NOT EXISTS idx_semesters_status ON semesters(status);
CREATE INDEX IF NOT EXISTS idx_attendance_records_status ON attendance_records(status);
CREATE INDEX IF NOT EXISTS idx_class_sessions_status_date ON class_sessions(status, session_date);

INSERT OR IGNORE INTO system_settings (setting_key, setting_value, value_type, description)
VALUES
    ('late_threshold_minutes', '15', 'integer', 'Number of minutes after start_time before a student is marked late'),
    ('attendance_statuses', '["present","late","absent","excused"]', 'json', 'Allowed attendance statuses used by the system'),
    ('default_semester_status', 'planned', 'text', 'Default status assigned when creating semesters');

CREATE TRIGGER IF NOT EXISTS trg_users_touch_updated_at
AFTER UPDATE ON users
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE users SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_semesters_touch_updated_at
AFTER UPDATE ON semesters
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE semesters SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_students_touch_updated_at
AFTER UPDATE ON students
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE students SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_instructors_touch_updated_at
AFTER UPDATE ON instructors
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE instructors SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_subjects_touch_updated_at
AFTER UPDATE ON subjects
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE subjects SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_sections_touch_updated_at
AFTER UPDATE ON sections
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE sections SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_enrollments_touch_updated_at
AFTER UPDATE ON enrollments
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE enrollments SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_class_schedules_touch_updated_at
AFTER UPDATE ON class_schedules
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE class_schedules SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_class_sessions_touch_updated_at
AFTER UPDATE ON class_sessions
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE class_sessions SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_attendance_records_touch_updated_at
AFTER UPDATE ON attendance_records
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE attendance_records SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_system_settings_touch_updated_at
AFTER UPDATE ON system_settings
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE system_settings SET updated_at = CURRENT_TIMESTAMP WHERE setting_key = OLD.setting_key;
END;

CREATE TRIGGER IF NOT EXISTS trg_attendance_records_audit_insert
AFTER INSERT ON attendance_records
FOR EACH ROW
BEGIN
    INSERT INTO attendance_audit_logs (
        attendance_record_id,
        class_session_id,
        student_id,
        action,
        old_status,
        new_status,
        changed_by_user_id,
        reason
    )
    VALUES (
        NEW.id,
        NEW.class_session_id,
        NEW.student_id,
        'insert',
        NULL,
        NEW.status,
        NEW.recorded_by_user_id,
        'Initial attendance record creation'
    );
END;

CREATE TRIGGER IF NOT EXISTS trg_attendance_records_audit_update
AFTER UPDATE OF status, remarks, updated_by_user_id ON attendance_records
FOR EACH ROW
WHEN OLD.status IS NOT NEW.status OR COALESCE(OLD.remarks, '') <> COALESCE(NEW.remarks, '') OR OLD.updated_by_user_id IS NOT NEW.updated_by_user_id
BEGIN
    INSERT INTO attendance_audit_logs (
        attendance_record_id,
        class_session_id,
        student_id,
        action,
        old_status,
        new_status,
        changed_by_user_id,
        reason
    )
    VALUES (
        NEW.id,
        NEW.class_session_id,
        NEW.student_id,
        'update',
        OLD.status,
        NEW.status,
        NEW.updated_by_user_id,
        'Attendance record updated'
    );
END;

CREATE TRIGGER IF NOT EXISTS trg_attendance_records_audit_delete
AFTER DELETE ON attendance_records
FOR EACH ROW
BEGIN
    INSERT INTO attendance_audit_logs (
        attendance_record_id,
        class_session_id,
        student_id,
        action,
        old_status,
        new_status,
        changed_by_user_id,
        reason
    )
    VALUES (
        NULL,
        OLD.class_session_id,
        OLD.student_id,
        'delete',
        OLD.status,
        NULL,
        OLD.updated_by_user_id,
        'Attendance record deleted'
    );
END;

CREATE VIEW IF NOT EXISTS vw_semester_attendance_sheet AS
SELECT
    sem.id AS semester_id,
    sem.name AS semester_name,
    sec.id AS section_id,
    sec.name AS section_name,
    sub.code AS subject_code,
    sub.title AS subject_title,
    i.last_name || ', ' || i.first_name AS instructor_name,
    csn.id AS class_session_id,
    csn.session_date,
    st.id AS student_id,
    st.student_number,
    st.last_name,
    st.first_name,
    ar.status AS attendance_status,
    ar.remarks
FROM class_sessions csn
JOIN class_schedules sch ON sch.id = csn.class_schedule_id
JOIN semesters sem ON sem.id = sch.semester_id
JOIN sections sec ON sec.id = sch.section_id
JOIN subjects sub ON sub.id = sch.subject_id
JOIN instructors i ON i.id = sch.instructor_id
JOIN enrollments e ON e.semester_id = sem.id AND e.section_id = sec.id AND e.status = 'enrolled'
JOIN students st ON st.id = e.student_id
LEFT JOIN attendance_records ar ON ar.class_session_id = csn.id AND ar.student_id = st.id;

CREATE VIEW IF NOT EXISTS vw_student_attendance_summary AS
SELECT
    sem.id AS semester_id,
    sem.name AS semester_name,
    st.id AS student_id,
    st.student_number,
    st.last_name,
    st.first_name,
    COUNT(ar.id) AS total_marked_sessions,
    SUM(CASE WHEN ar.status = 'present' THEN 1 ELSE 0 END) AS present_count,
    SUM(CASE WHEN ar.status = 'late' THEN 1 ELSE 0 END) AS late_count,
    SUM(CASE WHEN ar.status = 'absent' THEN 1 ELSE 0 END) AS absent_count,
    SUM(CASE WHEN ar.status = 'excused' THEN 1 ELSE 0 END) AS excused_count,
    ROUND(
        (SUM(CASE WHEN ar.status IN ('present', 'late', 'excused') THEN 1 ELSE 0 END) * 100.0)
        / NULLIF(COUNT(ar.id), 0), 2
    ) AS attendance_rate_percent
FROM attendance_records ar
JOIN class_sessions csn ON csn.id = ar.class_session_id
JOIN class_schedules sch ON sch.id = csn.class_schedule_id
JOIN semesters sem ON sem.id = sch.semester_id
JOIN students st ON st.id = ar.student_id
GROUP BY sem.id, sem.name, st.id, st.student_number, st.last_name, st.first_name;

CREATE VIEW IF NOT EXISTS vw_class_attendance_summary AS
SELECT
    sem.id AS semester_id,
    sem.name AS semester_name,
    sch.id AS class_schedule_id,
    sec.name AS section_name,
    sub.code AS subject_code,
    sub.title AS subject_title,
    i.last_name || ', ' || i.first_name AS instructor_name,
    COUNT(ar.id) AS total_records,
    SUM(CASE WHEN ar.status = 'present' THEN 1 ELSE 0 END) AS present_count,
    SUM(CASE WHEN ar.status = 'late' THEN 1 ELSE 0 END) AS late_count,
    SUM(CASE WHEN ar.status = 'absent' THEN 1 ELSE 0 END) AS absent_count,
    SUM(CASE WHEN ar.status = 'excused' THEN 1 ELSE 0 END) AS excused_count,
    ROUND(
        (SUM(CASE WHEN ar.status IN ('present', 'late', 'excused') THEN 1 ELSE 0 END) * 100.0)
        / NULLIF(COUNT(ar.id), 0), 2
    ) AS attendance_rate_percent
FROM class_schedules sch
JOIN semesters sem ON sem.id = sch.semester_id
JOIN sections sec ON sec.id = sch.section_id
JOIN subjects sub ON sub.id = sch.subject_id
JOIN instructors i ON i.id = sch.instructor_id
LEFT JOIN class_sessions csn ON csn.class_schedule_id = sch.id
LEFT JOIN attendance_records ar ON ar.class_session_id = csn.id
GROUP BY sem.id, sem.name, sch.id, sec.name, sub.code, sub.title, instructor_name;

CREATE VIEW IF NOT EXISTS vw_attendance_dashboard_stats AS
SELECT
    sem.id AS semester_id,
    sem.name AS semester_name,
    COUNT(DISTINCT sch.id) AS total_classes,
    COUNT(DISTINCT csn.id) AS total_sessions,
    COUNT(DISTINCT e.student_id) AS total_enrolled_students,
    COUNT(ar.id) AS total_attendance_marks,
    SUM(CASE WHEN ar.status = 'present' THEN 1 ELSE 0 END) AS present_count,
    SUM(CASE WHEN ar.status = 'late' THEN 1 ELSE 0 END) AS late_count,
    SUM(CASE WHEN ar.status = 'absent' THEN 1 ELSE 0 END) AS absent_count,
    SUM(CASE WHEN ar.status = 'excused' THEN 1 ELSE 0 END) AS excused_count
FROM semesters sem
LEFT JOIN class_schedules sch ON sch.semester_id = sem.id
LEFT JOIN class_sessions csn ON csn.class_schedule_id = sch.id
LEFT JOIN enrollments e ON e.semester_id = sem.id AND e.section_id = sch.section_id AND e.status = 'enrolled'
LEFT JOIN attendance_records ar ON ar.class_session_id = csn.id
GROUP BY sem.id, sem.name;
