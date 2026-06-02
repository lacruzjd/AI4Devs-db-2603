# LTI — Talent Tracking System: Resumen Ejecutivo

> Actualizado en Prompt 11 · v1.1.0 · 2026-06-02

## Visión General

LTI (Talent Tracking System / Sistema de Seguimiento de Talento) es una aplicación web full-stack ATS (Applicant Tracking System) diseñada para que empresas reclutadoras gestionen el proceso de selección completo: desde la publicación de ofertas hasta la resolución de entrevistas. Permite registrar empresas, empleados, posiciones, candidatos, candidaturas y entrevistas.

## Stack Tecnológico

| Capa          | Tecnología                          |
|---------------|-------------------------------------|
| Frontend      | React 18 (Create React App, JS/TS)  |
| Backend       | Node.js + Express + TypeScript      |
| ORM           | Prisma v5.19.0                      |
| Base de datos | PostgreSQL 18.3 (Docker)            |
| Contenedores  | Docker / Docker Compose             |
| Tests         | Jest                                |
| MCP DB        | DBHub v0.21.2 (@bytebase/dbhub)     |

## Arquitectura

El backend sigue una arquitectura limpia (Clean Architecture) con las siguientes capas:

```
backend/src/
├── domain/          # Modelos de dominio (Candidate, Education, WorkExperience, Resume)
├── application/     # Servicios de negocio (candidateService, fileUploadService, validator)
├── presentation/    # Controladores HTTP (candidateController)
└── routes/          # Definición de rutas Express (candidateRoutes)
```

## Schema de Base de Datos

12 tablas organizadas en dos grupos:

**Schema base** (Prompts 1-9):
`Candidate`, `Education`, `WorkExperience`, `Resume`

**Schema expandido** (Prompt 11):
`Company`, `Employee`, `Position`, `InterviewFlow`, `InterviewStep`, `InterviewType`, `Application`, `Interview`

5 enums nativos de PostgreSQL: `employee_role`, `position_status`, `employment_type`, `application_status`, `interview_result`

## Funcionalidades Principales

**Gestión de candidatos (v1.0.0):**
1. Registro de candidatos con datos personales completos.
2. Historial educativo asociado a un candidato.
3. Experiencia laboral asociada a un candidato.
4. Carga de CVs en PDF o DOCX.
5. Consulta de candidato por ID.

**Gestión ATS expandida (v1.1.0 — schema):**
6. Gestión de empresas reclutadoras multi-tenant.
7. Gestión de empleados por empresa con roles funcionales.
8. Publicación de posiciones con flujo de entrevistas asignado.
9. Gestión de flujos de entrevistas con pasos ordenados.
10. Registro de candidaturas con ciclo de vida (funnel).
11. Registro de entrevistas con resultado y puntuación validada.

## Seguridad de Base de Datos

- **RLS**: habilitado en las 12 tablas con políticas base (`USING (true)`), preparadas para multi-tenant por `companyId`.
- **RBAC**: 6 roles — `LTIdbUser` (app), `lti_readonly`, `lti_recruiter`, `lti_interviewer`, `lti_hiring_manager`, `lti_admin`.
- **CHECK constraints**: salary range, score range (0-100), fileType MIME.
- **Índices**: 34 índices totales incluyendo compuestos y parciales.
- **MCP**: DBHub v0.21.2 conectado a `LTIdb` para introspección asistida por IA.

## URLs de Acceso

- Frontend: `http://localhost:3000`
- Backend API: `http://localhost:3010`
- Base de datos: `localhost:5432` (PostgreSQL 18.3 · LTIdb)

## Estado del Proyecto

- Versión: 1.1.0
- Rama activa: `db-JDML`
- El schema de BD está completamente implementado y en estado de producción.
- El backend de aplicación (v1.0.0) aún opera sobre el schema base de 4 tablas.
