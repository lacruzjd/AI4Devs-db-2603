# ERD — LTI Talent Tracking System

> Actualizado en Prompt 11 y 14 · 12 tablas · 2026-06-02
> Generado a partir de `backend/prisma/schema.prisma` y `docs/models.md`.

```mermaid
erDiagram
    Company {
        Int     id          PK
        String  name        "unique"
        DateTime createdAt
        DateTime updatedAt
    }

    Employee {
        Int      id         PK
        Int      companyId  FK
        String   name
        String   email      "unique"
        String   role       "enum: recruiter|interviewer|hiring_manager|admin"
        Boolean  isActive
        DateTime createdAt
        DateTime updatedAt
    }

    Position {
        Int      id                  PK
        Int      companyId           FK
        Int      interviewFlowId     FK
        String   title
        String   status             "enum: draft|published|closed|on_hold"
        Boolean  isVisible
        String   location
        String   employmentType     "enum: full_time|part_time|contract|internship|freelance"
        Decimal  salaryMin          "nullable"
        Decimal  salaryMax          "nullable"
        DateTime applicationDeadline "nullable"
        DateTime createdAt
        DateTime updatedAt
    }

    InterviewFlow {
        Int      id          PK
        String   description
        DateTime createdAt
        DateTime updatedAt
    }

    InterviewStep {
        Int      id               PK
        Int      interviewFlowId  FK
        Int      interviewTypeId  FK
        String   name
        Int      orderIndex       "UNIQUE con interviewFlowId"
        DateTime createdAt
        DateTime updatedAt
    }

    InterviewType {
        Int      id          PK
        String   name        "unique"
        String   description "nullable"
        DateTime createdAt
        DateTime updatedAt
    }

    Candidate {
        Int      id         PK
        String   firstName
        String   lastName
        String   email      "unique"
        String   phone      "nullable"
        String   address    "nullable"
        DateTime createdAt
        DateTime updatedAt
    }

    Application {
        Int      id              PK
        Int      positionId      FK
        Int      candidateId     FK
        DateTime applicationDate
        String   status          "enum: pending|reviewing|interview|rejected|offer|hired"
        String   notes           "nullable"
        DateTime createdAt
        DateTime updatedAt
    }

    Interview {
        Int      id               PK
        Int      applicationId    FK
        Int      interviewStepId  FK
        Int      employeeId       FK
        DateTime interviewDate
        String   result           "enum: pending|passed|failed|no_show|cancelled"
        Int      score            "nullable, CHECK 0-100"
        String   notes            "nullable"
        DateTime createdAt
        DateTime updatedAt
    }

    Education {
        Int      id          PK
        Int      candidateId FK
        String   institution
        String   title
        DateTime startDate
        DateTime endDate     "nullable"
        DateTime createdAt
        DateTime updatedAt
    }

    WorkExperience {
        Int      id          PK
        Int      candidateId FK
        String   company
        String   position
        String   description "nullable"
        DateTime startDate
        DateTime endDate     "nullable"
        DateTime createdAt
        DateTime updatedAt
    }

    Resume {
        Int      id          PK
        Int      candidateId FK
        String   filePath
        String   fileType    "CHECK: application/pdf | application/vnd.openxmlformats..."
        DateTime uploadDate
        DateTime createdAt
        DateTime updatedAt
    }

    Company        ||--o{ Employee       : "emplea"
    Company        ||--o{ Position       : "publica"
    Position       ||--||  InterviewFlow : "asigna"
    InterviewFlow  ||--o{ InterviewStep  : "contiene"
    InterviewStep  ||--||  InterviewType : "usa"
    Position       ||--o{ Application   : "recibe"
    Candidate      ||--o{ Application   : "envía"
    Application    ||--o{ Interview     : "genera"
    Interview      ||--||  InterviewStep : "sigue"
    Employee       ||--o{ Interview     : "conduce"
    Candidate      ||--o{ Education     : "tiene"
    Candidate      ||--o{ WorkExperience : "tiene"
    Candidate      ||--o{ Resume        : "tiene"
```

## Cardinalidades

| Relación                            | Tipo | Descripción                                                       |
|-------------------------------------|------|-------------------------------------------------------------------|
| `Company` → `Employee`              | 1:N  | Una empresa tiene uno o más empleados                             |
| `Company` → `Position`              | 1:N  | Una empresa publica una o más posiciones                          |
| `Position` → `InterviewFlow`        | N:1  | Cada posición asigna exactamente un flujo de entrevistas          |
| `InterviewFlow` → `InterviewStep`   | 1:N  | Un flujo contiene uno o más pasos ordenados (order UNIQUE)        |
| `InterviewStep` → `InterviewType`   | N:1  | Cada paso usa exactamente un tipo de entrevista                   |
| `Position` → `Application`          | 1:N  | Una posición recibe una o más candidaturas                        |
| `Candidate` → `Application`         | 1:N  | Un candidato puede aplicar a distintas posiciones (UNIQUE por par)|
| `Application` → `Interview`         | 1:N  | Una candidatura puede generar múltiples entrevistas               |
| `Interview` → `InterviewStep`       | N:1  | Cada entrevista corresponde a un paso del flujo                   |
| `Employee` → `Interview`            | 1:N  | Un empleado conduce una o más entrevistas                         |
| `Candidate` → `Education`           | 1:N  | Un candidato puede tener cero o muchos registros educativos       |
| `Candidate` → `WorkExperience`      | 1:N  | Un candidato puede tener cero o muchas experiencias laborales     |
| `Candidate` → `Resume`              | 1:N  | Un candidato puede tener cero o muchos CVs adjuntos               |

## Constraints de integridad aplicados

| Tabla          | Constraint                                    | Tipo              |
|----------------|-----------------------------------------------|-------------------|
| InterviewStep  | UNIQUE(interviewFlowId, orderIndex)           | UNIQUE            |
| Application    | UNIQUE(positionId, candidateId)               | UNIQUE            |
| Position       | CHECK(salaryMin IS NULL OR salaryMax IS NULL OR salaryMin <= salaryMax) | CHECK |
| Interview      | CHECK(score IS NULL OR score BETWEEN 0 AND 100) | CHECK           |
| Resume         | CHECK(fileType IN ('application/pdf', 'application/vnd...')) | CHECK  |
| Company        | UNIQUE(name)                                  | UNIQUE            |
| Employee       | UNIQUE(email)                                 | UNIQUE            |
| Candidate      | UNIQUE(email)                                 | UNIQUE            |
| InterviewType  | UNIQUE(name)                                  | UNIQUE            |
