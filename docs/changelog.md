# Changelog — LTI Talent Tracking System

Todos los cambios notables del proyecto se documentan en este archivo.
Formato basado en [Keep a Changelog](https://keepachangelog.com/es/1.0.0/).
Versionado semántico: [SemVer](https://semver.org/lang/es/).

---

## [1.1.0] — 2026-06-02

### Añadido — Schema expandido ATS (Prompt 11)

- **8 nuevas tablas**: `Company`, `Employee`, `Position`, `InterviewFlow`, `InterviewStep`, `InterviewType`, `Application`, `Interview`.
- **5 enums nativos de PostgreSQL**: `employee_role`, `position_status`, `employment_type`, `application_status`, `interview_result`.
- **Migración**: `20260602060000_expanded_schema`.

### Añadido — Seguridad de base de datos (Prompts 8, 9, 13)

- **RLS habilitado** en las 12 tablas con políticas base para `LTIdbUser` y `lti_readonly`.
- **6 roles de BD**: `LTIdbUser`, `lti_readonly`, `lti_recruiter`, `lti_interviewer`, `lti_hiring_manager`, `lti_admin`.
- **CHECK constraints**: `Position_salary_range_check` (salaryMin ≤ salaryMax) y `Interview_score_range_check` (score 0-100).
- **CHECK constraint** en `Resume.fileType` para validar MIME types de PDF y DOCX.
- **Migración**: `20260602060100_production_hardening`.

### Añadido — Rendimiento y indexación (Prompts 8, 13)

- **5 índices FK** en el schema base: `Education(candidateId)`, `WorkExperience(candidateId)`, `Resume(candidateId)` + compuestos con fechas.
- **10 índices FK** en el schema expandido: todas las columnas FK con índice B-Tree explícito.
- **3 índices compuestos**: `Application(positionId, status)`, `Employee(companyId, isActive)`, `Interview(employeeId, interviewDate)`.
- **Índice parcial**: `Position_deadline_visible_idx` para job board público.
- **ANALYZE ejecutado** en las 12 tablas. Reducción de cost de 53.49 → 0.06 en join de 7 tablas.
- **Migraciones**: `20260602045229_add_fk_indexes`.

### Añadido — Auditoría y dominio (Prompt 9)

- **Campos `createdAt` / `updatedAt`** en las 4 tablas base.
- **Migración**: `20260602050500_audit_fields`.

### Añadido — Infraestructura MCP (Prompt 2)

- **DBHub v0.21.2** configurado como servidor MCP en `.claude/settings.json` (nivel proyecto).
- Versión fijada para evitar riesgo de supply chain.

### Corregido

- `Resume.fileType` ampliado de `VARCHAR(50)` a `VARCHAR(100)` para soportar el MIME type completo de DOCX (71 caracteres). El tipo anterior impedía que el CHECK constraint validara archivos DOCX.

### UNIQUE constraints críticos implementados (Prompts 9, 11)

- `InterviewStep(interviewFlowId, orderIndex)`: evita corrupción del orden del proceso.
- `Application(positionId, candidateId)`: evita candidaturas duplicadas en el funnel.
- `Company.name`, `Employee.email`, `InterviewType.name`.

---

## [1.0.0] — 2024-05-15

### Añadido

- **Backend Express + TypeScript**: servidor REST API en puerto 3010.
- **Prisma ORM** con soporte para PostgreSQL.
- **Modelos de datos**: `Candidate`, `Education`, `WorkExperience`, `Resume`.
- **Endpoint `POST /candidates`**: creación de candidatos con datos personales, educación, experiencia y CV.
- **Endpoint `GET /candidates/:id`**: consulta de candidato por ID.
- **Endpoint `POST /upload`**: carga de archivos CV (PDF/DOCX) con validación de tipo MIME.
- **Validaciones en capa de aplicación**: nombre, apellido, email, teléfono, fechas y tipos de archivo.
- **Frontend React**: interfaz de reclutador con formulario `AddCandidateForm`, `FileUploader` y `RecruiterDashboard`.
- **Docker Compose**: contenedor PostgreSQL para entorno de desarrollo.
- **Tests unitarios** con Jest: `candidateService.test.ts`, `validator.test.ts`, `candidateController.test.ts`, `Education.test.ts`.
- **Especificación OpenAPI**: `backend/api-spec.yaml` con definición de endpoints.
- **Arquitectura limpia**: separación en capas `domain`, `application`, `presentation`, `routes`.

---

## [Pendiente / Roadmap]

### Por añadir

- Endpoints REST para schema expandido: Company, Employee, Position, Application, Interview.
- Autenticación y autorización (JWT / OAuth2) conectada a roles de BD.
- Políticas RLS multi-tenant con aislamiento por `companyId`.
- Paginación en listado de candidatos.
- Endpoint `GET /candidates` para listar todos los candidatos.
- Endpoint `PUT /candidates/:id` para actualizar datos de candidato.
- Endpoint `DELETE /candidates/:id` para eliminar candidato.
- Persistencia de volumen Docker para datos de PostgreSQL.
- Logging estructurado (winston / pino).
- Validación de firma de archivos (magic bytes) en carga de CVs.
- Variables de entorno gestionadas con vault / secrets manager en producción.
