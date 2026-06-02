# Riesgos y Supuestos — LTI Talent Tracking System

> Actualizado en Prompt 13 · 2026-06-02

## Riesgos Identificados

### RISK-01: Exposición de credenciales en el archivo .env
- **Severidad**: Alta
- **Estado**: ✅ Mitigado parcialmente
- **Descripción**: El archivo `.env` contiene credenciales reales de base de datos.
- **Mitigación aplicada**: `.env` y `.claude/settings.json` están excluidos en `.gitignore`. DBHub usa `{{DATABASE_DSN}}` como marcador en documentación. Credenciales reales solo en entorno local.
- **Pendiente**: Usar gestor de secretos (HashiCorp Vault, AWS Secrets Manager) en producción.

### RISK-02: Ausencia de autenticación/autorización en la API
- **Severidad**: Alta
- **Estado**: 🔴 Pendiente
- **Descripción**: Los endpoints `/candidates` y `/upload` son accesibles sin ningún mecanismo de autenticación.
- **Mitigación pendiente**: Implementar JWT o OAuth2. Los roles de BD (`lti_recruiter`, `lti_interviewer`, etc.) están creados y listos para conectarse a una capa de autenticación.

### RISK-03: Validación insuficiente en la carga de archivos
- **Severidad**: Media
- **Estado**: 🟡 Mitigado a nivel BD
- **Descripción**: La validación de archivos depende del tipo MIME declarado por el cliente, que puede ser falsificado.
- **Mitigación aplicada**: CHECK constraint en BD rechaza MIMEs distintos de PDF y DOCX.
- **Pendiente**: Validar la firma real del archivo (magic bytes) en la capa de aplicación.

### RISK-04: Sin paginación en consultas de candidatos
- **Severidad**: Media
- **Estado**: 🔴 Pendiente
- **Descripción**: Las consultas sin paginación pueden degradar el rendimiento con volumen alto de datos.
- **Mitigación pendiente**: Implementar paginación (offset/cursor) en endpoints de listado.

### RISK-05: Dependencia de un único contenedor Docker sin persistencia de volumen
- **Severidad**: Media
- **Estado**: 🔴 Pendiente
- **Descripción**: `docker-compose.yml` no define volumen persistente para PostgreSQL. Al ejecutar `docker-compose down`, los datos se pierden.
- **Mitigación pendiente**: Agregar volumen Docker en `docker-compose.yml`.

### RISK-06: Ausencia de logs estructurados
- **Severidad**: Baja
- **Estado**: 🔴 Pendiente
- **Descripción**: El backend usa `console.log` sin estructura ni niveles.
- **Mitigación pendiente**: Integrar `winston` o `pino`.

### RISK-07: RLS en modo permisivo (single-tenant)
- **Severidad**: Alta para producción multi-tenant
- **Estado**: 🟡 Mitigado (single-tenant), pendiente para multi-tenant
- **Descripción**: Las políticas RLS usan `USING (true)`, lo que no aísla datos por empresa. En escenario multi-tenant, un leak de credencial expone datos de todas las empresas.
- **Mitigación aplicada**: RLS habilitado en las 12 tablas. Infraestructura preparada para evolucionar a `USING (companyId = current_setting('app.current_company_id')::int)`.
- **Pendiente**: Añadir columna `tenantId` o usar `companyId` como discriminador en las políticas antes de producción multi-tenant.

### RISK-08: Divergencia entre schema BD y backend de aplicación
- **Severidad**: Media
- **Estado**: 🔴 Activo
- **Descripción**: El schema de BD está en v1.1.0 con 12 tablas y ATS completo, pero el backend Express (v1.0.0) solo opera sobre las 4 tablas base. Las 8 tablas nuevas no tienen endpoints API.
- **Mitigación pendiente**: Desarrollar endpoints y lógica de negocio para Company, Employee, Position, InterviewFlow, InterviewStep, Application e Interview.

### RISK-09: fileType VARCHAR(100) supera la longitud original de 50
- **Severidad**: Baja
- **Estado**: ✅ Resuelto
- **Descripción**: El MIME type de DOCX tiene 71 caracteres, superando el límite original de `VARCHAR(50)`. El CHECK constraint nunca podría validar DOCX con esa longitud.
- **Mitigación aplicada**: Columna alterada a `VARCHAR(100)` en BD y `schema.prisma` actualizado.

---

## Supuestos del Proyecto

| ID     | Supuesto                                                                                           |
|--------|----------------------------------------------------------------------------------------------------|
| ASM-01 | El sistema operará en un entorno de red interna o con acceso restringido durante la fase inicial.  |
| ASM-02 | El volumen de candidatos inicial es bajo (< 10.000 registros).                                     |
| ASM-03 | Los reclutadores tienen acceso a la red local donde se despliega la aplicación.                    |
| ASM-04 | Los archivos CV subidos se almacenan en el sistema de archivos local del servidor.                 |
| ASM-05 | La base de datos PostgreSQL se ejecuta en Docker para el entorno de desarrollo.                    |
| ASM-06 | El sistema opera en modo single-tenant inicialmente. La arquitectura RLS está preparada para multi-tenant. |

---

## Variables de Entorno Sensibles Detectadas

| Variable      | Estado                                                              |
|---------------|---------------------------------------------------------------------|
| `DB_PASSWORD` | **SENSIBLE** — reemplazar por `{{DB_PASSWORD}}` en documentación   |
| `DB_USER`     | **SENSIBLE** — reemplazar por `{{DB_USER}}` en documentación       |
| `DB_NAME`     | Nombre de base de datos — reemplazar por `{{DB_NAME}}`             |
| `DATABASE_URL`| URL de conexión completa — reemplazar por `{{DATABASE_URL}}`       |
| `DSN`         | DSN de DBHub MCP — **SENSIBLE** — no versionar `.claude/settings.json` |
