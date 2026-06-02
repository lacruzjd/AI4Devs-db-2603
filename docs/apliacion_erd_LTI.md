# Expansion de la estructura de datos LTI

> Versión corregida tras auditoría (Prompt 10) — 2026-06-02
> Correcciones aplicadas: UNIQUE constraints en INTERVIEW_STEP y APPLICATION,
> eliminación de company_description (desnormalización), campos de auditoría,
> enums en columnas de estado/tipo, integración con schema base (Education, WorkExperience, Resume).

```mermaid
erDiagram
    COMPANY {
        int id PK
        string name UK
        datetime createdAt
        datetime updatedAt
    }
    EMPLOYEE {
        int id PK
        int companyId FK
        string name
        string email UK
        string role "recruiter|interviewer|hiring_manager|admin"
        boolean isActive
        datetime createdAt
        datetime updatedAt
    }
    POSITION {
        int id PK
        int companyId FK
        int interviewFlowId FK
        string title
        text description
        string status "draft|published|closed|on_hold"
        boolean isVisible
        string location
        text jobDescription
        text requirements
        text responsibilities
        decimal salaryMin
        decimal salaryMax
        string employmentType "full_time|part_time|contract|internship|freelance"
        text benefits
        datetime applicationDeadline
        string contactInfo
        datetime createdAt
        datetime updatedAt
    }
    INTERVIEW_FLOW {
        int id PK
        string description
        datetime createdAt
        datetime updatedAt
    }
    INTERVIEW_STEP {
        int id PK
        int interviewFlowId FK
        int interviewTypeId FK
        string name
        int orderIndex "UNIQUE con interviewFlowId"
        datetime createdAt
        datetime updatedAt
    }
    INTERVIEW_TYPE {
        int id PK
        string name UK
        text description
        datetime createdAt
        datetime updatedAt
    }
    CANDIDATE {
        int id PK
        string firstName
        string lastName
        string email UK
        string phone
        string address
        datetime createdAt
        datetime updatedAt
    }
    APPLICATION {
        int id PK
        int positionId FK
        int candidateId FK "UNIQUE con positionId"
        datetime applicationDate
        string status "pending|reviewing|interview|rejected|offer|hired"
        text notes
        datetime createdAt
        datetime updatedAt
    }
    INTERVIEW {
        int id PK
        int applicationId FK
        int interviewStepId FK
        int employeeId FK
        datetime interviewDate
        string result "pending|passed|failed|no_show|cancelled"
        int score
        text notes
        datetime createdAt
        datetime updatedAt
    }
    EDUCATION {
        int id PK
        int candidateId FK
        string institution
        string title
        datetime startDate
        datetime endDate
        datetime createdAt
        datetime updatedAt
    }
    WORK_EXPERIENCE {
        int id PK
        int candidateId FK
        string company
        string position
        string description
        datetime startDate
        datetime endDate
        datetime createdAt
        datetime updatedAt
    }
    RESUME {
        int id PK
        int candidateId FK
        string filePath
        string fileType "CHECK: application/pdf | application/vnd.openxmlformats..."
        datetime uploadDate
        datetime createdAt
        datetime updatedAt
    }

    COMPANY ||--o{ EMPLOYEE : employs
    COMPANY ||--o{ POSITION : offers
    POSITION ||--|| INTERVIEW_FLOW : assigns
    INTERVIEW_FLOW ||--o{ INTERVIEW_STEP : contains
    INTERVIEW_STEP ||--|| INTERVIEW_TYPE : uses
    POSITION ||--o{ APPLICATION : receives
    CANDIDATE ||--o{ APPLICATION : submits
    APPLICATION ||--o{ INTERVIEW : has
    INTERVIEW ||--|| INTERVIEW_STEP : consists_of
    EMPLOYEE ||--o{ INTERVIEW : conducts
    CANDIDATE ||--o{ EDUCATION : has
    CANDIDATE ||--o{ WORK_EXPERIENCE : has
    CANDIDATE ||--o{ RESUME : has
```

## Cambios respecto al ERD original

| Entidad        | Cambio                                                                          |
|----------------|---------------------------------------------------------------------------------|
| COMPANY        | + `createdAt`, `updatedAt`; `name` marcado UNIQUE                               |
| EMPLOYEE       | + `createdAt`, `updatedAt`; `email` UNIQUE; `role` con valores válidos (enum)   |
| POSITION       | + `createdAt`, `updatedAt`; eliminado `company_description` (desnormalización); `status` y `employmentType` con valores válidos |
| INTERVIEW_FLOW | + `createdAt`, `updatedAt`                                                      |
| INTERVIEW_STEP | + `createdAt`, `updatedAt`; `orderIndex` marcado UNIQUE con `interviewFlowId`   |
| INTERVIEW_TYPE | + `createdAt`, `updatedAt`; `name` UNIQUE                                       |
| CANDIDATE      | + `createdAt`, `updatedAt` (ya resuelto en Prompt 9); integrado con APPLICATION |
| APPLICATION    | + `createdAt`, `updatedAt`; `candidateId` UNIQUE con `positionId`; `status` con valores válidos |
| INTERVIEW      | + `createdAt`, `updatedAt`; `result` con valores válidos (enum)                 |
| EDUCATION      | Integrado desde schema base (ya tiene `createdAt`/`updatedAt` del Prompt 9)    |
| WORK_EXPERIENCE| Integrado desde schema base (ya tiene `createdAt`/`updatedAt` del Prompt 9)    |
| RESUME         | Integrado desde schema base; `fileType` con CHECK CONSTRAINT                    |

## Índices implementados en Prisma

| Tabla          | Índice                                           | Tipo              |
|----------------|--------------------------------------------------|-------------------|
| Employee       | (companyId)                                      | B-Tree simple     |
| Employee       | (companyId, isActive)                            | B-Tree parcial    |
| Position       | (companyId)                                      | B-Tree simple     |
| Position       | (interviewFlowId)                                | B-Tree simple     |
| Position       | (companyId, status, isVisible)                   | B-Tree compuesto  |
| InterviewStep  | (interviewFlowId, orderIndex) UNIQUE             | B-Tree UNIQUE     |
| InterviewStep  | (interviewTypeId)                                | B-Tree simple     |
| Application    | (positionId, candidateId) UNIQUE                 | B-Tree UNIQUE     |
| Application    | (positionId, status)                             | B-Tree compuesto  |
| Application    | (candidateId)                                    | B-Tree simple     |
| Interview      | (applicationId)                                  | B-Tree simple     |
| Interview      | (interviewStepId)                                | B-Tree simple     |
| Interview      | (employeeId, interviewDate)                      | B-Tree compuesto  |
