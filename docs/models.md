# Modelos de datos — LTI Talent Tracking System

> Actualizado tras migración `20260602060000_expanded_schema` · 2026-06-02
> Schema: 12 tablas · 5 enums · 13 índices compuestos/parciales · 2 UNIQUE constraints críticos

---

## Enums

| Enum              | Valores                                                         | Usado en                |
|-------------------|-----------------------------------------------------------------|-------------------------|
| employee_role     | recruiter, interviewer, hiring_manager, admin                   | Employee.role           |
| position_status   | draft, published, closed, on_hold                               | Position.status         |
| employment_type   | full_time, part_time, contract, internship, freelance           | Position.employmentType |
| application_status| pending, reviewing, interview, rejected, offer, hired           | Application.status      |
| interview_result  | pending, passed, failed, no_show, cancelled                     | Interview.result        |

---

## Schema base (Prompts 1-9)

### Candidate

| Campo     | Tipo         | Restricciones    |
|-----------|--------------|------------------|
| id        | Int          | PK               |
| firstName | VarChar(100) | NOT NULL         |
| lastName  | VarChar(100) | NOT NULL         |
| email     | VarChar(255) | NOT NULL, UNIQUE |
| phone     | VarChar(15)  | nullable         |
| address   | VarChar(100) | nullable         |
| createdAt | DateTime     | DEFAULT now()    |
| updatedAt | DateTime     | @updatedAt       |

Relaciones: `Education[]`, `WorkExperience[]`, `Resume[]`, `Application[]`

### Education

| Campo       | Tipo         | Restricciones     |
|-------------|--------------|-------------------|
| id          | Int          | PK                |
| institution | VarChar(100) | NOT NULL          |
| title       | VarChar(250) | NOT NULL          |
| startDate   | DateTime     | NOT NULL          |
| endDate     | DateTime     | nullable          |
| candidateId | Int          | FK → Candidate.id |
| createdAt   | DateTime     | DEFAULT now()     |
| updatedAt   | DateTime     | @updatedAt        |

Índices: `(candidateId)`, `(candidateId, startDate, endDate)`

### WorkExperience

| Campo       | Tipo         | Restricciones     |
|-------------|--------------|-------------------|
| id          | Int          | PK                |
| company     | VarChar(100) | NOT NULL          |
| position    | VarChar(100) | NOT NULL          |
| description | VarChar(200) | nullable          |
| startDate   | DateTime     | NOT NULL          |
| endDate     | DateTime     | nullable          |
| candidateId | Int          | FK → Candidate.id |
| createdAt   | DateTime     | DEFAULT now()     |
| updatedAt   | DateTime     | @updatedAt        |

Índices: `(candidateId)`, `(candidateId, startDate, endDate)`

### Resume

| Campo       | Tipo         | Restricciones                                                              |
|-------------|--------------|----------------------------------------------------------------------------|
| id          | Int          | PK                                                                         |
| filePath    | VarChar(500) | NOT NULL                                                                   |
| fileType    | VarChar(50)  | NOT NULL, CHECK IN ('application/pdf', 'application/vnd.openxmlformats…') |
| uploadDate  | DateTime     | NOT NULL                                                                   |
| candidateId | Int          | FK → Candidate.id                                                          |
| createdAt   | DateTime     | DEFAULT now()                                                              |
| updatedAt   | DateTime     | @updatedAt                                                                 |

Índices: `(candidateId)`

---

## Schema expandido (Prompt 11)

### Company

| Campo     | Tipo         | Restricciones    |
|-----------|--------------|------------------|
| id        | Int          | PK               |
| name      | VarChar(200) | NOT NULL, UNIQUE |
| createdAt | DateTime     | DEFAULT now()    |
| updatedAt | DateTime     | @updatedAt       |

Relaciones: `Employee[]`, `Position[]`

### Employee

| Campo     | Tipo          | Restricciones              |
|-----------|---------------|----------------------------|
| id        | Int           | PK                         |
| companyId | Int           | FK → Company.id, RESTRICT  |
| name      | VarChar(200)  | NOT NULL                   |
| email     | VarChar(255)  | NOT NULL, UNIQUE           |
| role      | employee_role | NOT NULL (enum)            |
| isActive  | Boolean       | DEFAULT true               |
| createdAt | DateTime      | DEFAULT now()              |
| updatedAt | DateTime      | @updatedAt                 |

Índices: `(companyId)`, `(companyId, isActive)`

### Position

| Campo               | Tipo            | Restricciones              |
|---------------------|-----------------|----------------------------|
| id                  | Int             | PK                         |
| companyId           | Int             | FK → Company.id, RESTRICT  |
| interviewFlowId     | Int             | FK → InterviewFlow.id      |
| title               | VarChar(200)    | NOT NULL                   |
| description         | Text            | nullable                   |
| status              | position_status | DEFAULT 'draft'            |
| isVisible           | Boolean         | DEFAULT false              |
| location            | VarChar(200)    | nullable                   |
| jobDescription      | Text            | nullable                   |
| requirements        | Text            | nullable                   |
| responsibilities    | Text            | nullable                   |
| salaryMin           | Decimal(10,2)   | nullable                   |
| salaryMax           | Decimal(10,2)   | nullable                   |
| employmentType      | employment_type | NOT NULL (enum)            |
| benefits            | Text            | nullable                   |
| applicationDeadline | DateTime        | nullable                   |
| contactInfo         | VarChar(500)    | nullable                   |
| createdAt           | DateTime        | DEFAULT now()              |
| updatedAt           | DateTime        | @updatedAt                 |

Índices: `(companyId)`, `(interviewFlowId)`, `(companyId, status, isVisible)`

### InterviewFlow

| Campo       | Tipo         | Restricciones |
|-------------|--------------|---------------|
| id          | Int          | PK            |
| description | VarChar(500) | NOT NULL      |
| createdAt   | DateTime     | DEFAULT now() |
| updatedAt   | DateTime     | @updatedAt    |

Relaciones: `InterviewStep[]`, `Position[]`

### InterviewStep

| Campo           | Tipo         | Restricciones                             |
|-----------------|--------------|-------------------------------------------|
| id              | Int          | PK                                        |
| interviewFlowId | Int          | FK → InterviewFlow.id, CASCADE DELETE     |
| interviewTypeId | Int          | FK → InterviewType.id, RESTRICT           |
| name            | VarChar(200) | NOT NULL                                  |
| orderIndex      | Int          | NOT NULL, **UNIQUE con interviewFlowId**  |
| createdAt       | DateTime     | DEFAULT now()                             |
| updatedAt       | DateTime     | @updatedAt                                |

Índices: `UNIQUE(interviewFlowId, orderIndex)`, `(interviewTypeId)`

> El UNIQUE en `(interviewFlowId, orderIndex)` corrige la brecha FNBC del Prompt 10.

### InterviewType

| Campo       | Tipo         | Restricciones    |
|-------------|--------------|------------------|
| id          | Int          | PK               |
| name        | VarChar(100) | NOT NULL, UNIQUE |
| description | Text         | nullable         |
| createdAt   | DateTime     | DEFAULT now()    |
| updatedAt   | DateTime     | @updatedAt       |

### Application

| Campo           | Tipo               | Restricciones                             |
|-----------------|--------------------|-------------------------------------------|
| id              | Int                | PK                                        |
| positionId      | Int                | FK → Position.id, RESTRICT                |
| candidateId     | Int                | FK → Candidate.id, RESTRICT               |
| applicationDate | DateTime           | DEFAULT now()                             |
| status          | application_status | DEFAULT 'pending'                         |
| notes           | Text               | nullable                                  |
| createdAt       | DateTime           | DEFAULT now()                             |
| updatedAt       | DateTime           | @updatedAt                                |

Índices: `UNIQUE(positionId, candidateId)`, `(positionId, status)`, `(candidateId)`

> El UNIQUE en `(positionId, candidateId)` corrige la brecha FNBC del Prompt 10.

### Interview

| Campo           | Tipo             | Restricciones                        |
|-----------------|------------------|--------------------------------------|
| id              | Int              | PK                                   |
| applicationId   | Int              | FK → Application.id, CASCADE DELETE  |
| interviewStepId | Int              | FK → InterviewStep.id, RESTRICT      |
| employeeId      | Int              | FK → Employee.id, RESTRICT           |
| interviewDate   | DateTime         | NOT NULL                             |
| result          | interview_result | DEFAULT 'pending'                    |
| score           | Int              | nullable                             |
| notes           | Text             | nullable                             |
| createdAt       | DateTime         | DEFAULT now()                        |
| updatedAt       | DateTime         | @updatedAt                           |

Índices: `(applicationId)`, `(interviewStepId)`, `(employeeId, interviewDate)`

---

## ERD simplificado

```
Company (1) ──o{ Employee (N)
Company (1) ──o{ Position (N)
Position (1) ──|| InterviewFlow (1)
InterviewFlow (1) ──o{ InterviewStep (N)  [UNIQUE order por flujo]
InterviewStep (1) ──|| InterviewType (1)
Position (1) ──o{ Application (N)
Candidate (1) ──o{ Application (N)        [UNIQUE por posición]
Application (1) ──o{ Interview (N)
Interview (N) ──|| InterviewStep (1)
Employee (1) ──o{ Interview (N)
Candidate (1) ──o{ Education (N)
Candidate (1) ──o{ WorkExperience (N)
Candidate (1) ──o{ Resume (N)
```
