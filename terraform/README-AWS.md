# Online Boutique - AWS Infrastructure

Este directorio contiene la configuración de Terraform para desplegar Online Boutique en AWS.

## Arquitectura

La infraestructura incluye:

- **EKS Cluster**: Clúster de Kubernetes gestionado por AWS
- **VPC**: Red virtual con subnets públicas y privadas
- **ECR**: Container Registry para las imágenes Docker
- **ElastiCache Redis**: Cache para el servicio de carrito
- **IAM Roles**: Para GitHub Actions y EKS
- **Security Groups**: Configuración de seguridad de red

## Prerrequisitos

1. **AWS CLI** configurado con credenciales apropiadas
2. **Terraform** >= 1.0
3. **kubectl** para interactuar con el clúster EKS
4. **Helm** para desplegar la aplicación

## Configuración

### 1. Configurar variables

Edita el archivo `terraform.tfvars` con tus valores:

```hcl
# AWS Configuration
aws_region = "us-west-2"
project_name = "online-boutique"
environment = "dev"

# EKS Cluster Configuration
cluster_name = "online-boutique-cluster"
cluster_version = "1.28"

# Node Group Configuration
node_group_instance_types = ["t3.medium"]
node_group_desired_size = 2
node_group_max_size = 4
node_group_min_size = 1

# Redis Configuration
enable_redis = true
redis_node_type = "cache.t3.micro"
redis_num_cache_nodes = 1

# ECR Configuration
ecr_repository_name = "online-boutique"

# GitHub Configuration
github_repository = "tu-usuario/microservices-demo"
```

### 2. Configurar GitHub Secrets

En tu repositorio de GitHub, configura los siguientes secrets:

- `AWS_ROLE_ARN`: ARN del rol de IAM para GitHub Actions (se genera con Terraform)

### 3. Desplegar la infraestructura

```bash
# Inicializar Terraform
terraform init

# Planificar el despliegue
terraform plan

# Aplicar la configuración
terraform apply
```

### 4. Configurar kubectl

```bash
# Obtener el comando de configuración del output de Terraform
terraform output kubectl_config_command

# Ejecutar el comando para configurar kubectl
aws eks update-kubeconfig --region us-west-2 --name online-boutique-cluster
```

## Despliegue de la Aplicación

### Opción 1: Usando Terraform (recomendado)

La aplicación se despliega automáticamente usando Helm cuando ejecutas `terraform apply`.

### Opción 2: Despliegue manual

```bash
# Desplegar usando Helm
helm install online-boutique ./helm-chart \
  --namespace default \
  --set images.repository=ACCOUNT_ID.dkr.ecr.us-west-2.amazonaws.com/online-boutique \
  --set images.tag=latest \
  --set frontend.platform=aws
```

## CI/CD Pipeline

El pipeline de CI/CD está configurado en `.github/workflows/ci-cd.yml`:

1. **CI**: Construye y sube las imágenes Docker a ECR
2. **CD**: Despliega la aplicación en EKS usando Helm

### Configuración del Pipeline

1. Asegúrate de que el secret `AWS_ROLE_ARN` esté configurado en GitHub
2. El pipeline se ejecuta automáticamente en:
   - Push a `main` (CI + CD)
   - Push a `develop` (solo CI)
   - Pull requests a `main` (solo CI)

## Acceso a la Aplicación

### Obtener la URL del servicio

```bash
# Ver todos los servicios
kubectl get services

# Obtener la IP externa del frontend
kubectl get service frontend -o wide
```

### Port Forward (para desarrollo local)

```bash
# Hacer port forward del servicio frontend
kubectl port-forward service/frontend 8080:80

# Acceder a http://localhost:8080
```

## Monitoreo y Logs

### Ver logs de los pods

```bash
# Ver todos los pods
kubectl get pods

# Ver logs de un pod específico
kubectl logs -f deployment/frontend

# Ver logs de todos los pods en el namespace
kubectl logs -f -l app.kubernetes.io/name=onlineboutique
```

### Escalar la aplicación

```bash
# Escalar el frontend
kubectl scale deployment frontend --replicas=3

# Escalar usando Helm
helm upgrade online-boutique ./helm-chart --set frontend.replicaCount=3
```

## Limpieza

Para eliminar todos los recursos:

```bash
# Eliminar la aplicación
helm uninstall online-boutique

# Eliminar la infraestructura
terraform destroy
```

## Troubleshooting

### Problemas comunes

1. **Error de permisos**: Verifica que tu usuario AWS tenga los permisos necesarios
2. **Timeout en el despliegue**: Aumenta el timeout en la configuración de Helm
3. **Pods no se inician**: Revisa los logs con `kubectl logs`
4. **No se puede acceder al frontend**: Verifica que el LoadBalancer esté configurado correctamente

### Comandos útiles

```bash
# Ver el estado del clúster
kubectl get nodes
kubectl get pods --all-namespaces

# Ver eventos
kubectl get events --sort-by=.metadata.creationTimestamp

# Describir un recurso
kubectl describe pod POD_NAME
kubectl describe service SERVICE_NAME
```

## Costos

Los recursos desplegados generan costos en AWS:

- **EKS Cluster**: ~$73/mes (solo el control plane)
- **EC2 Instances**: Depende del tipo y cantidad de nodos
- **ElastiCache Redis**: ~$13/mes (cache.t3.micro)
- **ECR**: Basado en el almacenamiento de imágenes
- **NAT Gateway**: ~$45/mes por AZ

Para reducir costos en desarrollo:
- Usa instancias más pequeñas (t3.small)
- Desactiva Redis si no es necesario
- Elimina la infraestructura cuando no la uses
