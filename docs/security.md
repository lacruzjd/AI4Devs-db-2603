# Seguridad — LTI Talent Tracking System

> Actualizado en Prompt 13 · 2026-06-02

---

## 1. Integración DBHub MCP Server

DBHub (por Bytebase) es un servidor MCP universal para bases de datos que permite a Claude Code introspeccionar y consultar la base de datos PostgreSQL del proyecto de forma segura.

### Configuración aplicada

La integración se define en `.claude/settings.json` (nivel de proyecto, excluido de Git):

```json
{
  "mcpServers": {
    "dbhub": {
      "command": "npx",
      "args": ["-y", "@bytebase/dbhub@0.21.2"],
      "env": {
        "DSN": "{{DATABASE_DSN}}"
      }
    }
  }
}
```

> Versión fijada a `@0.21.2` para evitar actualizaciones automáticas (riesgo de supply chain).

### Punto de inyección de credenciales

| Parámetro | Marcador           | Cómo inyectarlo                                                          |
|-----------|--------------------|--------------------------------------------------------------------------|
| `DSN`     | `{{DATABASE_DSN}}` | Variable de entorno o `.env`. Formato: `postgresql://user:pass@host:port/db` |

```bash
export DSN="postgresql://{{DB_USER}}:{{DB_PASSWORD}}@localhost:5432/{{DB_NAME}}"
```

---

## 2. Row Level Security (RLS)

RLS está habilitado en las 12 tablas de la base de datos.

### Estado actual (single-tenant)

| Tabla          | RLS activo | Políticas activas                         |
|----------------|------------|-------------------------------------------|
| Candidate      | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| Education      | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| Resume         | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| WorkExperience | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| Application    | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| Company        | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| Employee       | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| Interview      | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| InterviewFlow  | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| InterviewStep  | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| InterviewType  | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |
| Position       | ✅ true    | lti_app_all (ALL) + lti_readonly (SELECT) |

### Evolución a multi-tenant

Las políticas actuales usan `USING (true)`. Para aislamiento multi-tenant, cambiar a:

```sql
USING (company_id = current_setting('app.current_company_id')::int)
```

---

## 3. RBAC — Roles de base de datos

| Rol                | Acceso                                                         | Caso de uso              |
|--------------------|----------------------------------------------------------------|--------------------------|
| `LTIdbUser`        | ALL en 12 tablas (propietario)                                 | Aplicación backend       |
| `lti_readonly`     | SELECT en 12 tablas                                            | Analítica y reporting    |
| `lti_recruiter`    | SELECT+INSERT+UPDATE en Position, Application; SELECT en resto | Gestión del proceso      |
| `lti_interviewer`  | SELECT en Application, Interview, Candidate; UPDATE en Interview | Entrevistadores        |
| `lti_hiring_manager` | SELECT general; UPDATE en Application                        | Decisiones de contratación |
| `lti_admin`        | ALL en todas las tablas                                        | Administración de empresa|

---

## 4. Integridad de dominio (CHECK constraints)

| Tabla    | Constraint                  | Validación                                                    |
|----------|-----------------------------|---------------------------------------------------------------|
| Resume   | Resume_fileType_check        | fileType IN ('application/pdf', 'application/vnd.openxmlformats...') |
| Position | Position_salary_range_check  | salaryMin IS NULL OR salaryMax IS NULL OR salaryMin <= salaryMax |
| Interview| Interview_score_range_check  | score IS NULL OR score BETWEEN 0 AND 100                      |

---

## 5. Medidas de seguridad aplicadas

### Gestión de credenciales

| Medida                                                   | Estado   |
|----------------------------------------------------------|----------|
| Credenciales de BD gestionadas vía variables de entorno  | Aplicado |
| `.env` excluido del repositorio en `.gitignore`          | Aplicado |
| `.claude/settings.json` excluido del repositorio         | Aplicado |
| Versión de DBHub fijada (`@0.21.2`)                      | Aplicado |
| Marcadores `{{...}}` en lugar de valores sensibles       | Aplicado |

### Control de acceso

| Medida                                                        | Estado                   |
|---------------------------------------------------------------|--------------------------|
| RLS habilitado en 12 tablas                                   | Aplicado                 |
| 6 roles de BD con privilegios mínimos                         | Aplicado                 |
| Autenticación en endpoints de la API                          | Pendiente de implementar |
| Políticas RLS multi-tenant por companyId                      | Pendiente de implementar |
| HTTPS en producción                                           | Pendiente de configurar  |

### Logging

| Medida                                                         | Estado               |
|----------------------------------------------------------------|----------------------|
| No registrar DSN ni credenciales en logs de aplicación         | Pendiente            |
| Logging estructurado con niveles (info, warn, error)           | Pendiente (recomendado: `winston` o `pino`) |

---

## 6. Pendiente de configuración segura

1. **DSN de DBHub**: Reemplazar `{{DATABASE_DSN}}` con credenciales reales via variables de entorno.
2. **Autenticación API**: Implementar JWT o OAuth2 conectado a los roles de BD.
3. **RLS multi-tenant**: Evolucionar políticas a `USING (companyId = ...)` antes de producción multi-tenant.
4. **Volumen Docker persistente**: Agregar volumen en `docker-compose.yml`.
5. **Logging seguro**: Integrar librería de logging estructurado.
6. **Validación de archivos**: Verificar firma real del archivo (magic bytes) en carga de CVs.

---

## 7. Referencias

- [DBHub MCP Server — Bytebase](https://github.com/bytebase/dbhub)
- [Model Context Protocol — Anthropic](https://docs.anthropic.com/claude/docs/mcp)
- [PostgreSQL Row Level Security](https://www.postgresql.org/docs/current/ddl-rowsecurity.html)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
