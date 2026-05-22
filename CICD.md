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

| Secret | Valor (tu entorno) |
|--------|---------------------|
| `AWS_ACCESS_KEY_ID` | Learner Lab (sesión actual) |
| `AWS_SECRET_ACCESS_KEY` | Learner Lab |
| `EC2_HOST` | `44.200.204.138` (EC2 frontend pública) |
| `EC2_USER` | `ec2-user` |
| `EC2_SSH_PRIVATE_KEY` | `.pem` completo (misma clave que backend) |
| `VITE_VENTAS_API_URL` | `http://32.192.232.98:8080` |
| `VITE_DESPACHOS_API_URL` | `http://32.192.232.98:8081` |

Las URLs `VITE_*` las usa el **navegador**; deben ser la IP **pública** del backend y los SG deben permitir 8080/8081 desde Internet (o desde donde pruebes).

## Reinicio Learner Lab

Actualizar claves AWS y, si cambian, `EC2_HOST` y las URLs `VITE_*`.

## Variables (opcionales)   

| Variable | Default | Descripción |
|----------|---------|-------------|
| `AWS_REGION` | `us-east-1` | Región ECR |
| `ECR_REPOSITORY` | `innovatech/frontend-despacho` | Repositorio ECR |
| `FRONT_HOST_PORT` | `80` | Puerto publicado en la EC2 |

## Requisitos EC2 frontend

- Docker y AWS CLI instalados.
- El paso de deploy exporta las credenciales AWS del lab a la EC2 para `docker pull` desde ECR (no hace falta IAM role si el workflow está actualizado).
- Security Group: puerto **80** (o `FRONT_HOST_PORT`) abierto desde `0.0.0.0/0` o según política del curso.
- Las URLs en `VITE_*` deben ser alcanzables **desde el navegador del usuario** (típicamente IP/DNS del backend accesible según arquitectura EP1).

## Rama `deploy`

```bash
git checkout -b deploy
git push -u origin deploy
```
