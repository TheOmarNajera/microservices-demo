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

# GitHub Configuration (set these values)
github_repository = "your-username/microservices-demo"
# github_token = "your-github-token"  # Set this as an environment variable or in terraform.tfvars
