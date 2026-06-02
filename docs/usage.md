# Guía de Uso de la API — LTI Talent Tracking System

Base URL: `http://localhost:3010`

---

## 1. Crear un candidato

**Endpoint**: `POST /candidates`

Crea un nuevo candidato con datos personales, historial educativo, experiencia laboral y referencia al CV.

### Request

```http
POST /candidates
Content-Type: application/json
```

```json
{
  "firstName": "Maria",
  "lastName": "Lopez",
  "email": "maria.lopez@example.com",
  "phone": "+34612345678",
  "address": "Calle Mayor 10, Madrid",
  "educations": [
    {
      "institution": "Universidad Complutense",
      "title": "Ingeniería Informática",
      "startDate": "2015-09-01",
      "endDate": "2020-06-30"
    }
  ],
  "workExperiences": [
    {
      "company": "Tech Corp",
      "position": "Desarrolladora Backend",
      "description": "Desarrollo de APIs REST con Node.js y TypeScript",
      "startDate": "2020-09-01",
      "endDate": "2023-12-31"
    }
  ],
  "cv": {
    "filePath": "uploads/1715760936750-cv.pdf",
    "fileType": "application/pdf"
  }
}
```

### Response — Éxito (201)

```json
{
  "message": "Candidate added successfully",
  "data": {
    "id": 1,
    "firstName": "Maria",
    "lastName": "Lopez",
    "email": "maria.lopez@example.com",
    "phone": "+34612345678",
    "address": "Calle Mayor 10, Madrid"
  }
}
```

### Response — Error de validación (400)

```json
{
  "message": "Error adding candidate",
  "error": "Invalid email format"
}
```

---

## 2. Subir un archivo CV

**Endpoint**: `POST /upload`

Sube un archivo CV al servidor. Solo acepta PDF y DOCX. Devuelve la ruta y tipo para usarlos al crear el candidato.

### Request

```http
POST /upload
Content-Type: multipart/form-data
```

| Campo  | Tipo   | Descripción                        |
|--------|--------|------------------------------------|
| `file` | Binary | Archivo PDF o DOCX a subir         |

**Ejemplo con curl:**

```bash
curl -X POST http://localhost:3010/upload \
  -F "file=@/ruta/local/mi-cv.pdf"
```

### Response — Éxito (200)

```json
{
  "filePath": "uploads/1715760936750-mi-cv.pdf",
  "fileType": "application/pdf"
}
```

### Response — Error tipo de archivo (400)

```json
{
  "message": "Invalid file type, only PDF and DOCX are allowed"
}
```

---

## 3. Consultar candidato por ID

**Endpoint**: `GET /candidates/:id`

Retorna los datos de un candidato específico.

### Request

```http
GET /candidates/1
```

### Response — Éxito (200)

```json
{
  "id": 1,
  "firstName": "Maria",
  "lastName": "Lopez",
  "email": "maria.lopez@example.com",
  "phone": "+34612345678",
  "address": "Calle Mayor 10, Madrid"
}
```

### Response — No encontrado (404)

```json
{
  "message": "Candidate not found"
}
```

### Response — ID inválido (400)

```json
{
  "message": "Invalid candidate ID"
}
```

---

## Flujo completo recomendado

Para registrar un candidato con CV adjunto, seguir este orden:

1. **Subir el CV** con `POST /upload` → obtienes `filePath` y `fileType`.
2. **Crear el candidato** con `POST /candidates`, incluyendo el `cv` con los valores del paso 1.

```bash
# Paso 1: Subir CV
curl -X POST http://localhost:3010/upload \
  -F "file=@cv.pdf"
# → { "filePath": "uploads/1234567890-cv.pdf", "fileType": "application/pdf" }

# Paso 2: Crear candidato con el CV
curl -X POST http://localhost:3010/candidates \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Juan",
    "lastName": "Garcia",
    "email": "juan.garcia@example.com",
    "cv": {
      "filePath": "uploads/1234567890-cv.pdf",
      "fileType": "application/pdf"
    }
  }'
```

---

## Reglas de validación

| Campo         | Regla                                              |
|---------------|----------------------------------------------------|
| `firstName`   | 2–50 chars, solo letras (incluye ñ, acentos)       |
| `lastName`    | 2–50 chars, solo letras (incluye ñ, acentos)       |
| `email`       | Formato válido, único en el sistema                |
| `phone`       | Formato internacional (`+34`, guiones, espacios)   |
| `address`     | Máximo 100 caracteres                              |
| `startDate`   | Formato `YYYY-MM-DD`                               |
| `endDate`     | Formato `YYYY-MM-DD`, opcional                     |
| Archivo CV    | Solo PDF o DOCX                                    |
