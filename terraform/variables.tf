# Copyright 2022 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

variable "aws_region" {
  type        = string
  description = "AWS region for resources"
  default     = "us-west-2"
}

variable "project_name" {
  type        = string
  description = "Name of the project"
  default     = "online-boutique"
}

variable "environment" {
  type        = string
  description = "Environment name (dev, staging, prod)"
  default     = "dev"
}

variable "cluster_name" {
  type        = string
  description = "Name of the EKS cluster"
  default     = "online-boutique-cluster"
}

variable "cluster_version" {
  type        = string
  description = "Kubernetes version for the EKS cluster"
  default     = "1.28"
}

variable "node_group_instance_types" {
  type        = list(string)
  description = "EC2 instance types for the EKS node group"
  default     = ["t3.medium"]
}

variable "node_group_desired_size" {
  type        = number
  description = "Desired number of nodes in the EKS node group"
  default     = 2
}

variable "node_group_max_size" {
  type        = number
  description = "Maximum number of nodes in the EKS node group"
  default     = 4
}

variable "node_group_min_size" {
  type        = number
  description = "Minimum number of nodes in the EKS node group"
  default     = 1
}

variable "namespace" {
  type        = string
  description = "Kubernetes Namespace in which the Online Boutique resources are to be deployed"
  default     = "default"
}

variable "enable_redis" {
  type        = bool
  description = "If true, creates an ElastiCache Redis cluster for cart service"
  default     = true
}

variable "redis_node_type" {
  type        = string
  description = "Instance type for Redis cluster nodes"
  default     = "cache.t3.micro"
}

variable "redis_num_cache_nodes" {
  type        = number
  description = "Number of cache nodes for Redis cluster"
  default     = 1
}

variable "ecr_repository_name" {
  type        = string
  description = "Name of the ECR repository for container images"
  default     = "online-boutique"
}

variable "github_repository" {
  type        = string
  description = "GitHub repository in format owner/repo"
  default     = ""
}

variable "github_token" {
  type        = string
  description = "GitHub token for OIDC authentication"
  sensitive   = true
  default     = ""
}
