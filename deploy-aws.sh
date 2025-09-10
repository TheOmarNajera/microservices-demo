#!/bin/bash

# Online Boutique AWS Deployment Script
# This script deploys the Online Boutique microservices to AWS using Terraform and Helm

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
AWS_REGION="us-west-2"
CLUSTER_NAME="online-boutique-cluster"
NAMESPACE="default"
ENVIRONMENT="dev"

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    local missing_commands=()
    
    if ! command_exists aws; then
        missing_commands+=("aws")
    fi
    
    if ! command_exists terraform; then
        missing_commands+=("terraform")
    fi
    
    if ! command_exists kubectl; then
        missing_commands+=("kubectl")
    fi
    
    if ! command_exists helm; then
        missing_commands+=("helm")
    fi
    
    if [ ${#missing_commands[@]} -ne 0 ]; then
        print_error "Missing required commands: ${missing_commands[*]}"
        print_error "Please install the missing commands and try again."
        exit 1
    fi
    
    print_success "All prerequisites are installed"
}

# Function to check AWS credentials
check_aws_credentials() {
    print_status "Checking AWS credentials..."
    
    if ! aws sts get-caller-identity >/dev/null 2>&1; then
        print_error "AWS credentials not configured or invalid"
        print_error "Please run 'aws configure' or set AWS environment variables"
        exit 1
    fi
    
    local account_id=$(aws sts get-caller-identity --query Account --output text)
    print_success "AWS credentials are valid (Account: $account_id)"
}

# Function to deploy infrastructure
deploy_infrastructure() {
    print_status "Deploying infrastructure with Terraform..."
    
    cd terraform
    
    # Initialize Terraform
    print_status "Initializing Terraform..."
    terraform init
    
    # Plan deployment
    print_status "Planning Terraform deployment..."
    terraform plan -out=tfplan
    
    # Ask for confirmation
    echo
    read -p "Do you want to apply this plan? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_warning "Deployment cancelled by user"
        exit 0
    fi
    
    # Apply deployment
    print_status "Applying Terraform configuration..."
    terraform apply tfplan
    
    print_success "Infrastructure deployed successfully"
    
    cd ..
}

# Function to configure kubectl
configure_kubectl() {
    print_status "Configuring kubectl for EKS cluster..."
    
    aws eks update-kubeconfig --region $AWS_REGION --name $CLUSTER_NAME
    
    # Verify connection
    if kubectl get nodes >/dev/null 2>&1; then
        print_success "kubectl configured successfully"
    else
        print_error "Failed to configure kubectl or connect to cluster"
        exit 1
    fi
}

# Function to deploy application
deploy_application() {
    print_status "Deploying Online Boutique application..."
    
    # Get ECR repository URL from Terraform output
    local ecr_url=$(cd terraform && terraform output -raw ecr_repository_url)
    
    if [ -z "$ecr_url" ]; then
        print_error "Failed to get ECR repository URL from Terraform output"
        exit 1
    fi
    
    print_status "ECR Repository URL: $ecr_url"
    
    # Create namespace if it doesn't exist
    kubectl create namespace $NAMESPACE --dry-run=client -o yaml | kubectl apply -f -
    
    # Deploy with Helm
    print_status "Deploying with Helm..."
    helm upgrade --install online-boutique ./helm-chart \
        --namespace $NAMESPACE \
        --set images.repository=$ecr_url \
        --set images.tag=latest \
        --set frontend.platform=aws \
        --wait \
        --timeout=10m
    
    print_success "Application deployed successfully"
}

# Function to verify deployment
verify_deployment() {
    print_status "Verifying deployment..."
    
    # Wait for pods to be ready
    print_status "Waiting for pods to be ready..."
    kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=onlineboutique -n $NAMESPACE --timeout=300s
    
    # Show pod status
    print_status "Pod status:"
    kubectl get pods -n $NAMESPACE
    
    # Show services
    print_status "Services:"
    kubectl get services -n $NAMESPACE
    
    # Get frontend service info
    print_status "Frontend service information:"
    kubectl get service frontend -n $NAMESPACE -o wide
    
    print_success "Deployment verification completed"
}

# Function to show access information
show_access_info() {
    print_status "Getting access information..."
    
    local frontend_ip=$(kubectl get service frontend -n $NAMESPACE -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || echo "")
    local frontend_port=$(kubectl get service frontend -n $NAMESPACE -o jsonpath='{.spec.ports[0].port}' 2>/dev/null || echo "80")
    
    echo
    print_success "Deployment completed successfully!"
    echo
    echo "Access Information:"
    echo "=================="
    echo "Cluster: $CLUSTER_NAME"
    echo "Namespace: $NAMESPACE"
    echo "Region: $AWS_REGION"
    echo
    
    if [ -n "$frontend_ip" ]; then
        echo "Frontend URL: http://$frontend_ip:$frontend_port"
    else
        echo "Frontend service is not yet available with external IP"
        echo "You can use port forwarding to access the application:"
        echo "  kubectl port-forward service/frontend 8080:80 -n $NAMESPACE"
        echo "  Then access: http://localhost:8080"
    fi
    
    echo
    echo "Useful commands:"
    echo "==============="
    echo "  View pods: kubectl get pods -n $NAMESPACE"
    echo "  View services: kubectl get services -n $NAMESPACE"
    echo "  View logs: kubectl logs -f deployment/frontend -n $NAMESPACE"
    echo "  Port forward: kubectl port-forward service/frontend 8080:80 -n $NAMESPACE"
    echo
}

# Function to show help
show_help() {
    echo "Online Boutique AWS Deployment Script"
    echo
    echo "Usage: $0 [OPTIONS]"
    echo
    echo "Options:"
    echo "  -h, --help              Show this help message"
    echo "  -r, --region REGION     AWS region (default: us-west-2)"
    echo "  -c, --cluster CLUSTER   EKS cluster name (default: online-boutique-cluster)"
    echo "  -n, --namespace NS      Kubernetes namespace (default: default)"
    echo "  -e, --env ENV           Environment (default: dev)"
    echo "  --infra-only            Deploy only infrastructure (skip application)"
    echo "  --app-only              Deploy only application (skip infrastructure)"
    echo
}

# Main function
main() {
    local infra_only=false
    local app_only=false
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -r|--region)
                AWS_REGION="$2"
                shift 2
                ;;
            -c|--cluster)
                CLUSTER_NAME="$2"
                shift 2
                ;;
            -n|--namespace)
                NAMESPACE="$2"
                shift 2
                ;;
            -e|--env)
                ENVIRONMENT="$2"
                shift 2
                ;;
            --infra-only)
                infra_only=true
                shift
                ;;
            --app-only)
                app_only=true
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # Validate arguments
    if [ "$infra_only" = true ] && [ "$app_only" = true ]; then
        print_error "Cannot specify both --infra-only and --app-only"
        exit 1
    fi
    
    print_status "Starting Online Boutique AWS deployment..."
    print_status "Region: $AWS_REGION"
    print_status "Cluster: $CLUSTER_NAME"
    print_status "Namespace: $NAMESPACE"
    print_status "Environment: $ENVIRONMENT"
    echo
    
    # Check prerequisites
    check_prerequisites
    check_aws_credentials
    
    # Deploy infrastructure
    if [ "$app_only" = false ]; then
        deploy_infrastructure
    fi
    
    # Configure kubectl and deploy application
    if [ "$infra_only" = false ]; then
        configure_kubectl
        deploy_application
        verify_deployment
        show_access_info
    fi
    
    print_success "Deployment process completed!"
}

# Run main function with all arguments
main "$@"
