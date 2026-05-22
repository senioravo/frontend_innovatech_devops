# Contenedorización — Frontend Innovatech

## Modos de ejecución

### 1. Solo frontend (este repositorio)

```bash
cp .env.example .env
docker compose up -d --build
```

- UI: http://localhost:3001  
- Las APIs se resuelven vía `host.docker.internal:8080` y `:8081` (backends en el host o en otros contenedores publicados al host).

### 2. Stack conjunto (frontend + APIs en Docker)

Requiere tener **antes** los backends levantados (repositorio backend monorepo):

```bash
# Terminal 1 — ventas
cd <backend>/back-Ventas_SpringBoot/Springboot-API-REST
docker compose up -d --build

# Terminal 2 — despachos
cd <backend>/back-Despachos_SpringBoot/Springboot-API-REST-DESPACHO
docker compose up -d --build

# Terminal 3 — frontend unido a las redes de las APIs
cd <frontend>
docker compose -f docker-compose.stack.yml up -d --build
```

- UI: http://localhost:3001  
- Nginx dentro del contenedor hace **proxy** a `api-ventas:8080` y `api-despachos:8081` (mismas redes Docker que crean los compose del backend).
- Build con `VITE_*` vacíos: el navegador usa rutas relativas `/api/v1/...` proxied por nginx.

### 3. Producción (EC2)

Imagen construida en CI con `VITE_VENTAS_API_URL` y `VITE_DESPACHOS_API_URL` apuntando a las URLs reales del backend. Ver [CICD.md](./CICD.md).

## Archivos clave

| Archivo | Rol |
|---------|-----|
| `Dockerfile` | Multi-stage: Node build + nginx runtime (usuario `nginx`) |
| `docker-compose.yml` | Frontend aislado |
| `docker-compose.stack.yml` | Frontend en redes `ventas-net` y `despachos-net` (externas) |
| `nginx.conf` | SPA + proxy `/api/v1/ventas` y `/api/v1/despachos` |

## Separación Front / Back en AWS

- **EC2 pública:** solo contenedor frontend (puerto 80).
- **EC2 / subred privada:** APIs Spring Boot + RDS.
- El frontend en el navegador llama a las URLs configuradas en el build (`VITE_*`).
