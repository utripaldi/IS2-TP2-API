# FluFlix API — Plataforma de Streaming (Backend REST)

Backend REST desarrollado en **Ruby 3.3.6**, **Sinatra**, **Sequel** y **PostgreSQL** que implementa el dominio, la persistencia y las integraciones externas de una plataforma de streaming. Trabaja en conjunto con el bot conversacional de Telegram: **[IS2-TP2-BOT](https://github.com/utripaldi/IS2-TP2-BOT)**.

## Contexto y equipo

Trabajo Práctico 2 (proyecto integrador final) de la asignatura **TA049 - Ingeniería de Software II** (Cátedra Nicolás Páez, Facultad de Ingeniería de la Universidad de Buenos Aires - FIUBA, 2° cuatrimestre 2026).  
Desarrollado en **3 Sprints** bajo flujo **Outside-In BDD** (Cucumber en español), **TDD** (RSpec), cobertura con SimpleCov, RuboCop (0 ofensas), especificación OpenAPI 3 / Swagger UI y despliegue continuo en contenedores/Kubernetes.

**Autores (Grupo Paraná):**
- **Ulises Valentín Tripaldi** — [@utripaldi](https://github.com/utripaldi)
- **Maycol Mei Li**
- **Ana Irina Elizondo**

---

## Cómo funciona

La API atiende a dos tipos de consumidores autenticados mediante el header `X-Api-Key` (`AuthMiddleware` con roles `bot` y `admin`):

1. **Plataforma / Administración (`ADMIN_API_KEY`):**
   - Carga el catálogo de **películas**, **miniseries** y **series** por capítulos (`POST /peliculas`, `POST /miniseries`, `POST /series`).
   - Registra **visualizaciones** (`POST /visualizaciones`) y envía al usuario una **notificación por Telegram** con botones inline para calificar del 1 al 5 (`NotificadorTelegram`).
   - Consulta el **reporte de calificaciones** agrupado por tipo de contenido con likes y dislikes (`GET /reportes/calificaciones`).
2. **Bot de Telegram (`BOT_API_KEY`):**
   - Alta y búsqueda de usuarios (`POST /usuarios`, `GET /usuarios?chat_id=...`).
   - Registro de calificaciones (`POST /calificaciones`) y consulta de contenidos likeados (`GET /likes`).
   - Administración de **Mi Lista** personal con límite de 20 contenidos completos (`POST /lista`, `GET /lista`, `DELETE /lista`).
   - Consulta de **novedades** recientes (`GET /novedades`, hasta 5 contenidos ordenados del más reciente al más antiguo).
   - **Motor de sugerencias (`GET /sugerencias`)** con 3 algoritmos intercambiables (`ServicioSugerencias`):
     - **Por likes (`SugerenciasLikes`):** contenidos más likeados del catálogo (película con puntaje ≥ 4; miniserie con ≥ 2 capítulos calificados y promedio ≥ 4; serie con ≥ 5 capítulos calificados y promedio ≥ 4).
     - **Por clima (`SugerenciasClima`):** consulta el pronóstico de lluvias a 3 días para CABA en **Open-Meteo** para recomendar películas, miniseries o series según los días consecutivos de lluvia.
     - **Detallada (`SugerenciasDetallada`):** recomienda un contenido no visualizado enriquecido con director, elenco y sinopsis desde **OMDb API**.

### Arquitectura

- `app.rb`: endpoints Sinatra, manejo de excepciones y bloqueo de rutas de testing en producción.
- `dominio/`: entidades y servicios de dominio puros (`Sistema`, `ServicioListas`, `ServicioSugerencias`, `Catalogo`, `Interacciones`, estrategias de sugerencia, etc.).
- `persistencia/`: repositorios Sequel (`Repositorio*`) y migraciones en `db/migrations/`.
- `adaptadores/`: mapeadores de entrada/salida JSON (`Mapeador*`).
- `proveedores/`: integraciones externas (`ProveedorClimaOpenMeteo`, `ProveedorOmdbApi`, proveedores de fecha/hora y mocks).
- `notificacion/`: envío de mensajes interactivos vía API de Telegram (`NotificadorTelegram`).
- `config/`: `AuthMiddleware`, `LogMiddleware` (*correlation ID* `cid`) y `Configuration`.

---

## Endpoints principales

| Método y ruta | Descripción | Acceso |
| --- | --- | --- |
| `GET /health`, `GET /version` | Estado de la app/BD y versión actual | Público |
| `GET /swagger`, `GET /openapi.json` | Documentación interactiva Swagger / OpenAPI 3 | Público |
| `GET / POST /usuarios` | Buscar por `chat_id`, listar o registrar usuario | Bot / Admin |
| `GET / POST /peliculas`, `/miniseries`, `/series` | Consultar o cargar catálogo | Admin |
| `POST /visualizaciones` | Registrar visualización y notificar por Telegram | Admin |
| `POST /calificaciones` | Registrar calificación (1 a 5) | Bot / Admin |
| `GET /likes` | Consultar contenidos likeados del usuario | Bot / Admin |
| `GET /novedades` | Últimos 5 contenidos incorporados al catálogo | Bot / Admin |
| `GET / POST / DELETE /lista` | Consultar, agregar o quitar de "Mi Lista" | Bot / Admin |
| `GET /sugerencias` | Obtener recomendaciones para un usuario | Bot / Admin |
| `GET /reportes/calificaciones` | Reporte agregado de likes y dislikes | Admin |

*(Endpoints auxiliares de testing como `POST /reset`, `POST /forzar-sugerencias`, `POST /forzar-clima` y `POST /forzar-fecha-hora` quedan deshabilitados con `404` cuando `ENVIRONMENT=production`.)*

---

## Cómo usar y testear

### Variables de entorno (`.env`)
Copiar `.env.example` a `.env` y completar:
- `APP_MODE`: `development` | `test` | `production`
- `ENVIRONMENT`: `development` | `test` | `production`
- `PORT`: puerto HTTP (por defecto `3000`)
- `DEV_DB_URL` / `TEST_DB_URL` / `DATABASE_URL`: cadenas de conexión PostgreSQL
- `BOT_API_KEY`, `ADMIN_API_KEY`: API keys para autenticación por rol
- `TELEGRAM_TOKEN`: token del bot para notificaciones de visualizaciones
- `OMDB_API_KEY`: API key de [OMDb](https://www.omdbapi.com/)
- `LOG_LEVEL`: `trace` | `debug` | `info` | `warn` | `error` | `fatal`

### Ejecución con Docker Compose
```bash
./start_dev_containers.sh
# Dentro del contenedor:
bundle install
APP_MODE=test bundle exec rake   # Ejecuta Cucumber + RSpec + RuboCop
```

Para correr migraciones y levantar el servidor en desarrollo:
```bash
APP_MODE=development ./start_app.sh
```
Luego se puede explorar la API de forma interactiva en `http://localhost:3000/swagger`.
