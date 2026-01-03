- Install terraform version 1.1.5
linux
curl -LO https://releases.hashicorp.com/terraform/1.1.5/terraform_1.1.5_linux_amd64.zip
apt update; apt install unzip -y
unzip terraform_1.1.5_linux_amd64.zip
mv terraform /usr/local/bin/
terraform --version


- Configure terraform and provider settings within provider.tf file with following specifications:
Configure terraform to use hashicorp/kubernetes provider.

Specify the provider's local name: kubernetes

Provider version: 2.11.0

Configure kubernetes provider with path to your kubeconfig file: /root/.kube/config


- Create a terraform resource frontend for kubernetes deployment with following specs:
Deployment Name: frontend

Deployment Labels = name: frontend

Replicas: 4

Pod Labels = name: webapp

Image: kodekloud/webapp-color:v1

Container name: simple-webapp

Container port: 8080


- Create a terraform resource webapp-service for kubernetes service with following specs:
Service name: webapp-service

Service Type: NodePort

Port: 8080
NodePort: 30080


Solution:

```hcl
# main.tf
resource "kubernetes_deployment" "frontend" {
    metadata {
        name = "frontend"
        labels = {
            name = "frontend"
        }
    }
    replicas = 4
    selector {
        match_labels = {
            name = "webapp"
        }
    }
    template {
        metadata {
            labels = {
                name = "webapp"
            }
        }
        spec {
            container {
                name = "simple-webapp"
                image = "kodekloud/webapp-color:v1"
                port = 8080
            }
        }
    }
}
    
```

```hcl
# provider.tf
provider "kubernetes" {
    config_path = "/root/.kube/config"
    version = "2.11.0"
}
```

```hcl
# webapp-service.tf
resource "kubernetes_service" "webapp-service" {
    metadata {
        name = "webapp-service"
        labels = {
            name = "webapp-service"
        }
    }
    spec {
        selector = {
            name = "webapp"
        }
        type = "NodePort"
        port {
            port = 8080
            target_port = 8080
            node_port = 30080
        }
    }
}
```

```hcl
# terraform.tfvars
config_path = "/root/.kube/config"
version = "2.11.0"
```

```hcl
# variables.tf
variable "config_path" {
    type = string
}

variable "version" {
    type = string
}
```


or


# provider.tf
terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "2.11.0"
    }
  }
}

provider "kubernetes" {
  config_path = "/root/.kube/config"
}

# main.tf
# Deployment Resource
resource "kubernetes_deployment" "frontend" {
  metadata {
    name = "frontend"
    labels = {
      name = "frontend"
    }
  }

  spec {
    replicas = 4

    selector {
      match_labels = {
        name = "webapp"
      }
    }

    template {
      metadata {
        labels = {
          name = "webapp"
        }
      }

      spec {
        container {
          image = "kodekloud/webapp-color:v1"
          name  = "simple-webapp"

          port {
            container_port = 8080
          }
        }
      }
    }
  }
}

# Service Resource
resource "kubernetes_service" "webapp-service" {
  metadata {
    name = "webapp-service"
  }

  spec {
    type = "NodePort"
    selector = {
      name = "webapp"
    }

    port {
      port        = 8080
      target_port = 8080
      node_port   = 30080
    }
  }
}