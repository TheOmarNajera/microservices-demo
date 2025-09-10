# Arquitectura AWS - Online Boutique

## Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                                GitHub Repository                                │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐                │
│  │   Source Code   │  │  GitHub Actions │  │   Helm Charts   │                │
│  │  (Microservices)│  │   (CI/CD)       │  │   (Deployment)  │                │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘                │
└─────────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    │ Push/PR
                                    ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              AWS Cloud                                          │
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                           EKS Cluster                                  │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐        │   │
│  │  │   Worker Nodes  │  │   Control Plane │  │   Load Balancer │        │   │
│  │  │   (EC2)         │  │   (Managed)     │  │   (ALB/NLB)     │        │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘        │   │
│  │                                                                       │   │
│  │  ┌─────────────────────────────────────────────────────────────────┐   │   │
│  │  │                    Microservices Pods                         │   │   │
│  │  │  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐  │   │   │
│  │  │  │Frontend │ │  Cart   │ │Checkout │ │Payment  │ │Product  │  │   │   │
│  │  │  │         │ │Service  │ │Service  │ │Service  │ │Catalog  │  │   │   │
│  │  │  └─────────┘ └─────────┘ └─────────┘ └─────────┘ └─────────┘  │   │   │
│  │  │  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐  │   │   │
│  │  │  │Email    │ │Currency │ │Shipping │ │Recommend│ │Ad       │  │   │   │
│  │  │  │Service  │ │Service  │ │Service  │ │Service  │ │Service  │  │   │   │
│  │  │  └─────────┘ └─────────┘ └─────────┘ └─────────┘ └─────────┘  │   │   │
│  │  └─────────────────────────────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                        Supporting Services                             │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐        │   │
│  │  │   ECR Registry  │  │  ElastiCache    │  │   VPC Network   │        │   │
│  │  │   (Docker Imgs) │  │   (Redis)       │  │   (Subnets)     │        │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘        │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
│                                                                                 │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                         IAM & Security                                │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐        │   │
│  │  │  GitHub Actions │  │   EKS Service   │  │  Security Groups│        │   │
│  │  │  IAM Role       │  │   Account       │  │  & NACLs        │        │   │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘        │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────┘
```

## Componentes de la Arquitectura

### 1. **GitHub Repository**
- **Código fuente**: Microservicios en diferentes lenguajes
- **GitHub Actions**: Pipelines de CI/CD
- **Helm Charts**: Configuración de despliegue

### 2. **AWS EKS Cluster**
- **Control Plane**: Gestionado por AWS
- **Worker Nodes**: Instancias EC2 con Kubernetes
- **Load Balancer**: Distribución de tráfico

### 3. **Microservicios Desplegados**
- **Frontend**: Interfaz de usuario (Go)
- **Cart Service**: Gestión del carrito (C#)
- **Checkout Service**: Proceso de compra (Go)
- **Payment Service**: Procesamiento de pagos (Node.js)
- **Product Catalog**: Catálogo de productos (Go)
- **Email Service**: Envío de emails (Python)
- **Currency Service**: Conversión de monedas (Node.js)
- **Shipping Service**: Cálculo de envíos (Go)
- **Recommendation Service**: Recomendaciones (Python)
- **Ad Service**: Anuncios (Java)
- **Load Generator**: Generación de carga (Python)

### 4. **Servicios de Soporte**
- **ECR**: Container Registry para imágenes Docker
- **ElastiCache Redis**: Cache para el carrito de compras
- **VPC**: Red virtual con subnets públicas y privadas

### 5. **Seguridad**
- **IAM Roles**: Permisos para GitHub Actions y EKS
- **Security Groups**: Reglas de firewall
- **NACLs**: Control de acceso a nivel de red

## Flujo de CI/CD

### 1. **Continuous Integration (CI)**
```
Push/PR → GitHub Actions → Build Docker Images → Push to ECR
```

1. **Trigger**: Push a `main` o `develop`, PR a `main`
2. **Build**: Construcción de imágenes Docker para todos los microservicios
3. **Push**: Subida de imágenes a Amazon ECR
4. **Cache**: Uso de GitHub Actions cache para acelerar builds

### 2. **Continuous Deployment (CD)**
```
ECR Images → Helm Chart → EKS Cluster → Running Application
```

1. **Trigger**: Push a `main` (después de CI exitoso)
2. **Deploy**: Despliegue usando Helm Chart
3. **Verify**: Verificación de que todos los pods estén funcionando
4. **Access**: Aplicación disponible a través de Load Balancer

## Configuración de Red

### VPC Configuration
- **CIDR**: 10.0.0.0/16
- **Public Subnets**: 10.0.101.0/24, 10.0.102.0/24
- **Private Subnets**: 10.0.1.0/24, 10.0.2.0/24
- **NAT Gateway**: Para acceso a internet desde subnets privadas

### Security Groups
- **EKS Cluster**: Comunicación entre nodos y control plane
- **Worker Nodes**: Acceso a ECR y comunicación entre pods
- **Redis**: Acceso desde EKS cluster
- **Load Balancer**: Tráfico HTTP/HTTPS desde internet

## Monitoreo y Observabilidad

### Logs
- **Application Logs**: `kubectl logs -f deployment/SERVICE_NAME`
- **Cluster Logs**: CloudWatch Logs (configurable)
- **GitHub Actions Logs**: En la interfaz de GitHub

### Métricas
- **EKS Metrics**: CloudWatch Container Insights
- **Application Metrics**: Prometheus/Grafana (opcional)
- **Cost Monitoring**: AWS Cost Explorer

## Escalabilidad

### Horizontal Pod Autoscaling (HPA)
```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: frontend-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: frontend
  minReplicas: 2
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
```

### Cluster Autoscaling
- **Node Groups**: Escalado automático de nodos EC2
- **Spot Instances**: Opción para reducir costos
- **Multi-AZ**: Distribución en múltiples zonas de disponibilidad

## Costos Estimados (us-west-2)

### Recursos Base
- **EKS Control Plane**: ~$73/mes
- **EC2 Instances (t3.medium x2)**: ~$60/mes
- **ElastiCache Redis (cache.t3.micro)**: ~$13/mes
- **NAT Gateway**: ~$45/mes
- **ECR Storage**: ~$5/mes (depende del uso)

### Total Estimado
- **Desarrollo**: ~$200/mes
- **Producción**: ~$400-800/mes (depende del tráfico)

## Mejores Prácticas Implementadas

1. **Infrastructure as Code**: Todo definido en Terraform
2. **GitOps**: Despliegue automático desde Git
3. **Security**: Principio de menor privilegio en IAM
4. **Scalability**: Auto-scaling horizontal y vertical
5. **Observability**: Logs y métricas centralizadas
6. **Cost Optimization**: Uso de instancias apropiadas para el workload
7. **High Availability**: Multi-AZ deployment
8. **Disaster Recovery**: Backups automáticos de Redis
