# CIC Student Attendance Monitoring System (Planning + Database Design)

This repository is now focused on planning the transition from the existing DTR-based system into a **Student Attendance Monitoring System** for the newly opened **City of Ilagan College**.

## 1) Vision

Build a reliable, easy-to-use attendance platform that helps:
- Students track attendance in real time
- Instructors monitor class participation
- School administrators generate accurate attendance reports

## 2) Planning Scope (Current Phase)

For now, this project remains in **brainstorming/planning** for application implementation, with the database model actively developed.

> Update: Database design now covers Phase 1 through Phase 4 in `/database/schema.sql`.

## 3) Initial Feature Brainstorm

### Core MVP
- Student profile management
- Course/section/class schedule setup
- Attendance check-in/check-out per class session
- Instructor attendance dashboard
- Basic daily/weekly/monthly attendance reports
- Late/absent status rules

### Nice-to-Have (Post-MVP)
- QR code or RFID-based attendance capture
- Parent/guardian notifications for absences
- Student mobile-friendly self-service portal
- Analytics (attendance trends, at-risk students)
- Integration with grading and registrar workflows

## 4) Roles and Users

- **Student**: views own attendance history and status
- **Instructor**: records and verifies attendance
- **Program/Registrar Staff**: manages records and reporting
- **System Admin**: handles users, permissions, and configurations

## 5) Key Questions to Resolve

- What attendance capture method should be used first (manual, QR, RFID)?
- What is the official policy for late, excused absence, and cut classes?
- Should attendance be integrated with existing city hall DTR data, or kept separate?
- What reports are required by the college administration?
- What are the connectivity constraints in classrooms?

## 6) Proposed Next Steps

1. Gather requirements from college stakeholders (admin, registrar, instructors, student reps).
2. Finalize MVP feature list and attendance policies.
3. Define data model (students, subjects, sections, schedules, attendance logs).
4. Decide technology stack and deployment approach.
5. Create wireframes for student and instructor workflows.
6. Prepare implementation milestones and timeline.

## 7) Draft Milestones

- **Milestone 1:** Requirements and policy confirmation  
- **Milestone 2:** System design (data model + architecture + UI wireframes)  
- **Milestone 3:** MVP development  
- **Milestone 4:** Pilot testing at City of Ilagan College  
- **Milestone 5:** Improvements and rollout

## 8) Session-Based Semester Model

Reports should aggregate all class sessions within a selected semester.  
This keeps reporting simple, standardized, and aligned with academic records.

## 9) MVP Roadmap (Prioritized)

### Phase 1 – Foundation
- Authentication & Role-Based Access
- Semester Management
- Student Management
- Instructor Management
- Subject Management
- Section Management
- Class Schedule Management

### Phase 2 – Core Attendance
- Automatic Class Session Generation from Schedules
- Attendance Recording (Present, Late, Absent, Excused)
- Attendance Editing with Audit Trail
- Attendance History

> Progress: baseline Phase 2 database tables are now available in `/database/schema.sql`.

### Phase 3 – Reporting
- Printable Semester Attendance Sheet (PDF)
- Excel Export
- Attendance Summary per Student
- Attendance Summary per Class
- Attendance Statistics Dashboard

### Phase 4 – Administration
- Search & Filters
- Archive Completed Semesters
- Audit Logs
- System Settings (attendance statuses, late threshold, semester dates)

> Progress: baseline Phase 3 reporting views and Phase 4 administration tables/settings are now available in `/database/schema.sql`.

## 10) Value Proposition for City of Ilagan College

The system should focus on reducing instructor workload while producing accurate, auditable records:
- Record attendance in under 2 minutes per class
- Automatically calculate attendance percentages
- Generate official semester attendance sheets with one click (PDF/Excel)
- Maintain a complete audit trail of attendance changes
- Archive attendance records by semester for audits and accreditation

This creates a strong and realistic MVP that can later expand into QR/RFID check-ins, student portals, notifications, and analytics without major redesign.
