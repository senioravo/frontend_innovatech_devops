# CI/CD — Frontend (GitHub Actions + ECR + EC2)

## Activación

El pipeline se ejecuta al hacer **push** en la rama **`deploy`**.

Archivo: `.github/workflows/deploy.yml`

## Flujo

1. **Checkout** del repositorio.
2. **Build** de la imagen Docker con argumentos Vite (`VITE_VENTAS_API_URL`, `VITE_DESPACHOS_API_URL` desde secrets).
3. **Push** a Amazon ECR (`latest` + tag `github.sha`).
4. **SCP** de `scripts/ec2-deploy.sh` a la instancia EC2 pública.
5. **SSH**: login ECR, `docker pull`, `docker run` mapeando puerto host **80** → contenedor **8080**.

## Secrets

| Secret | Uso |
|--------|-----|
| `AWS_ACCESS_KEY_ID` | Credenciales AWS |
| `AWS_SECRET_ACCESS_KEY` | Credenciales AWS |
| `EC2_HOST` | IP pública o dominio de la EC2 frontend |
| `EC2_USER` | Usuario SSH |
| `EC2_SSH_PRIVATE_KEY` | Clave privada PEM |
| `VITE_VENTAS_API_URL` | URL base API ventas en build de producción (ej. `http://<ip-backend-privada>:8080`) |
| `VITE_DESPACHOS_API_URL` | URL base API despachos (ej. `http://<ip-backend-privada>:8081`) |

## Variables (opcionales)

| Variable | Default | Descripción |
|----------|---------|-------------|
| `AWS_REGION` | `us-east-1` | Región ECR |
| `ECR_REPOSITORY` | `innovatech/frontend-despacho` | Repositorio ECR |
| `FRONT_HOST_PORT` | `80` | Puerto publicado en la EC2 |

## Requisitos EC2 frontend

- Docker y AWS CLI (pull ECR).
- Security Group: puerto **80** (o `FRONT_HOST_PORT`) abierto desde `0.0.0.0/0` o según política del curso.
- Las URLs en `VITE_*` deben ser alcanzables **desde el navegador del usuario** (típicamente IP/DNS del backend accesible según arquitectura EP1).

## Rama `deploy`

```bash
git checkout -b deploy
git push -u origin deploy
```
