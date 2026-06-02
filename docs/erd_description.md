# Descripción del ERD — LTI Talent Tracking System

> Actualizado en Prompt 11 · 12 entidades · 2026-06-02
> Diagrama completo en [`erd_LTI.md`](erd_LTI.md).

---

## Entidades

### Company
Entidad raíz del sistema multi-tenant. Representa una empresa reclutadora. Todas las posiciones y empleados pertenecen a una empresa. El campo `name` tiene restricción UNIQUE. Actúa como discriminador de tenant para futuras políticas RLS por `companyId`.

### Employee
Empleado de una empresa. Puede ser reclutador, entrevistador, hiring manager o administrador (tipo ENUM `employee_role`). El campo `email` es UNIQUE. El campo `isActive` permite desactivar empleados sin borrarlos. Puede conducir entrevistas.

### Position
Oferta de trabajo publicada por una empresa. Tiene estado de ciclo de vida (`position_status` ENUM: draft, published, closed, on_hold) y tipo de empleo (`employment_type` ENUM). El rango salarial tiene CHECK constraint que impide `salaryMin > salaryMax`. Asigna un único flujo de entrevistas. Las posiciones visibles y publicadas tienen un índice parcial sobre `applicationDeadline` para el job board público.

### InterviewFlow
Plantilla del proceso de selección. Define la secuencia de pasos que deben seguir los candidatos a una posición. Una misma plantilla puede reutilizarse en varias posiciones. Contiene múltiples pasos con orden garantizado por UNIQUE constraint.

### InterviewStep
Paso dentro de un flujo de entrevistas. El campo `orderIndex` junto con `interviewFlowId` forma una clave candidata UNIQUE, lo que garantiza que no pueden existir dos pasos con el mismo orden en el mismo flujo. Cada paso usa exactamente un tipo de entrevista. Al eliminar un flujo, sus pasos se eliminan en cascada (CASCADE).

### InterviewType
Catálogo de tipos de entrevista (ej.: Técnica, RRHH, Caso Práctico). El campo `name` es UNIQUE. Tabla de referencia compartida entre todos los flujos.

### Candidate
Persona en proceso de selección. Entidad heredada del schema base. Almacena datos de identidad y contacto. El campo `email` es UNIQUE. Es el punto de agregación de formación académica, experiencia laboral, CVs y candidaturas. Con el schema expandido, un mismo candidato puede aplicar a posiciones de diferentes empresas.

### Application
Candidatura de un candidato a una posición específica. El par `(positionId, candidateId)` tiene restricción UNIQUE, lo que impide que un candidato aplique dos veces a la misma posición. El estado sigue el ciclo de vida del funnel de selección (`application_status` ENUM).

### Interview
Entrevista concreta dentro de una candidatura. Registra qué paso del flujo se está ejecutando, qué empleado la conduce, la fecha, el resultado (`interview_result` ENUM) y la puntuación (CHECK constraint: 0-100 o NULL). Al eliminar una candidatura (ej. por GDPR), sus entrevistas se eliminan en cascada.

### Education
Registro de formación académica de un candidato (heredado del schema base). `endDate` es NULL si el estudio está en curso.

### WorkExperience
Registro de experiencia profesional de un candidato (heredado del schema base). `endDate` es NULL si el candidato sigue en ese puesto.

### Resume
Archivo CV adjunto a un candidato (heredado del schema base). El campo `fileType` tiene CHECK constraint que solo acepta `application/pdf` y el MIME type de DOCX. La columna es `VARCHAR(100)` para admitir el MIME type completo de DOCX (71 caracteres).

---

## Relaciones y cardinalidades

El modelo tiene dos núcleos:

- **`Company`** como raíz del dominio empresarial (posiciones, empleados, flujos)
- **`Candidate`** como raíz del dominio de candidatos (educación, experiencia, CVs, candidaturas)

Ambos núcleos se conectan a través de `Application`, que es el punto de unión entre el proceso de selección (posición + flujo) y la persona candidata.

---

## Notas de diseño

- La restricción UNIQUE en `Application(positionId, candidateId)` garantiza integridad del funnel: un candidato no puede aparecer dos veces para la misma oferta.
- La restricción UNIQUE en `InterviewStep(interviewFlowId, orderIndex)` garantiza el orden determinista del proceso.
- No existen relaciones N:M directas — todas se modelan como entidades intermedias (`Application`, `InterviewStep`).
- Los campos `createdAt` y `updatedAt` están presentes en las 12 tablas. `updatedAt` es gestionado por Prisma `@updatedAt` a nivel de ORM; en inserciones SQL directas debe proveerse explícitamente.
- La columna `email` de `Candidate` y `Employee` tienen restricción UNIQUE. Son identificadores naturales alternativos al `id` autoincremental.
- RLS está habilitado en las 12 tablas. La política actual es permisiva (`USING (true)`) preparada para evolucionar a aislamiento multi-tenant por `companyId`.
