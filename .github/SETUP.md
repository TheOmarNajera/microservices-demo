# GitHub Actions Setup for AWS Deployment

Este documento explica cómo configurar GitHub Actions para el despliegue automático en AWS.

## Prerrequisitos

1. **Repositorio de GitHub** con el código de Online Boutique
2. **Cuenta de AWS** con permisos apropiados
3. **Terraform** desplegado (para obtener el ARN del rol de IAM)

## Configuración de Secrets

### 1. Desplegar la infraestructura con Terraform

Primero, despliega la infraestructura para obtener el ARN del rol de IAM:

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 2. Obtener el ARN del rol de GitHub Actions

Después del despliegue, obtén el ARN del rol:

```bash
terraform output github_actions_role_arn
```

### 3. Configurar GitHub Secrets

En tu repositorio de GitHub, ve a **Settings** > **Secrets and variables** > **Actions** y agrega:

| Secret Name | Value | Descripción |
|-------------|-------|-------------|
| `AWS_ROLE_ARN` | `arn:aws:iam::ACCOUNT_ID:role/online-boutique-dev-github-actions-role` | ARN del rol de IAM para GitHub Actions |

## Configuración del Repositorio

### 1. Actualizar variables en terraform.tfvars

Edita `terraform/terraform.tfvars` con tu información:

```hcl
# GitHub Configuration
github_repository = "tu-usuario/microservices-demo"
```

### 2. Verificar workflows

Los workflows están configurados en:
- `.github/workflows/ci-cd.yml` - Pipeline completo (CI + CD)
- `.github/workflows/ci.yml` - Solo construcción de imágenes
- `.github/workflows/cd.yml` - Solo despliegue

## Flujo de Trabajo

### Automático

1. **Push a `main`**: Se ejecuta CI + CD (construye imágenes y despliega)
2. **Push a `develop`**: Se ejecuta solo CI (construye imágenes)
3. **Pull Request a `main`**: Se ejecuta solo CI (construye imágenes)

### Manual

Puedes ejecutar el workflow manualmente desde la pestaña **Actions** en GitHub.

## Verificación del Despliegue

### 1. Verificar en GitHub Actions

Ve a la pestaña **Actions** en tu repositorio para ver el estado de los workflows.

### 2. Verificar en AWS

```bash
# Configurar kubectl
aws eks update-kubeconfig --region us-west-2 --name online-boutique-cluster

# Verificar pods
kubectl get pods

# Verificar servicios
kubectl get services
```

### 3. Acceder a la aplicación

```bash
# Obtener la IP externa del frontend
kubectl get service frontend -o wide

# O usar port forwarding
kubectl port-forward service/frontend 8080:80
# Acceder a http://localhost:8080
```

## Troubleshooting

### Problemas comunes

1. **Error de permisos en GitHub Actions**
   - Verifica que el secret `AWS_ROLE_ARN` esté configurado correctamente
   - Asegúrate de que el rol tenga los permisos necesarios

2. **Error de construcción de imágenes**
   - Verifica que el repositorio ECR exista
   - Revisa los logs del workflow en GitHub Actions

3. **Error de despliegue en EKS**
   - Verifica que el clúster EKS esté funcionando
   - Revisa los logs de los pods: `kubectl logs -f deployment/frontend`

### Logs útiles

```bash
# Ver logs del workflow
# (En GitHub Actions, haz clic en el job y luego en el step)

# Ver logs de la aplicación
kubectl logs -f deployment/frontend
kubectl logs -f deployment/cartservice

# Ver eventos del clúster
kubectl get events --sort-by=.metadata.creationTimestamp
```

## Personalización

### Modificar la región de AWS

1. Actualiza `terraform/terraform.tfvars`:
   ```hcl
   aws_region = "us-east-1"
   ```

2. Actualiza los workflows en `.github/workflows/`:
   ```yaml
   env:
     AWS_REGION: us-east-1
   ```

3. Re-aplica Terraform:
   ```bash
   cd terraform
   terraform apply
   ```

### Modificar el clúster EKS

1. Actualiza `terraform/terraform.tfvars`:
   ```hcl
   cluster_name = "mi-cluster-personalizado"
   ```

2. Actualiza los workflows:
   ```yaml
   env:
     EKS_CLUSTER_NAME: mi-cluster-personalizado
   ```

### Modificar las imágenes

Para cambiar las imágenes base o agregar nuevos microservicios:

1. Actualiza los Dockerfiles en `src/`
2. Modifica el workflow de CI para construir las nuevas imágenes
3. Actualiza el Helm chart si es necesario

## Limpieza

Para eliminar todos los recursos:

```bash
# Eliminar la aplicación
helm uninstall online-boutique

# Eliminar la infraestructura
cd terraform
terraform destroy
```

## Costos

Los recursos desplegados generan costos en AWS. Para minimizar costos:

1. Usa instancias más pequeñas en desarrollo
2. Desactiva Redis si no es necesario
3. Elimina la infraestructura cuando no la uses
4. Usa Spot Instances para los nodos de EKS (avanzado)
