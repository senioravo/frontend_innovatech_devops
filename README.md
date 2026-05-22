# Frontend Despacho — Innovatech Chile

Aplicación React + Vite para administración de ventas y despachos.

## Desarrollo local

```bash
npm install
npm run dev
```

Requiere APIs en `localhost:8080` (ventas) y `localhost:8081` (despachos). Vite hace proxy de `/api/v1/*`.

## Docker (solo frontend)

```bash
cp .env.example .env
docker compose up -d --build
```

UI: http://localhost:3001

## Stack completo (frontend + backends en Docker)

1. Levantar ambos microservicios en el [repositorio backend](https://github.com/senioravo/backend_innovatech_devops).
2. En este repo:

```bash
docker compose -f docker-compose.stack.yml up -d --build
```

Detalle de redes, nginx y modos de ejecución: [CONTAINERIZACION.md](./CONTAINERIZACION.md).

## CI/CD (rama `deploy`)

Pipeline en `.github/workflows/deploy.yml`:

1. Build imagen con `VITE_VENTAS_API_URL` y `VITE_DESPACHOS_API_URL` desde secrets.
2. Push a Amazon ECR.
3. Deploy por SSH en EC2 frontend (puerto 80 por defecto).

Configuración de secrets: [CICD.md](./CICD.md).

## Variables de build (Vite)

| Variable | Uso |
|----------|-----|
| `VITE_API_BASE_URL` | Base única; vacío = rutas relativas (stack con proxy nginx) |
| `VITE_VENTAS_API_URL` | URL API ventas en build de producción |
| `VITE_DESPACHOS_API_URL` | URL API despachos en build de producción |
