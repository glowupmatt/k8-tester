#!/bin/bash

# GKE Deployment Script for K8s Test App
# Project: content-automation-478122

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
PROJECT_ID="content-automation-478122"
CLUSTER_NAME="test-cluster"
ZONE="us-central1-a"
IMAGE_NAME="k8s-test-app"
NUM_NODES=3
MACHINE_TYPE="e2-medium"

echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║         GKE Deployment Script - K8s Test App                  ║${NC}"
echo -e "${GREEN}╠═══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  Project: ${PROJECT_ID}                        ║${NC}"
echo -e "${GREEN}║  Cluster: ${CLUSTER_NAME}                                      ║${NC}"
echo -e "${GREEN}║  Zone: ${ZONE}                                      ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Configure gcloud
echo -e "${YELLOW}[Step 1/7]${NC} Configuring Google Cloud project..."
gcloud config set project $PROJECT_ID
echo -e "${GREEN}✓ Project configured${NC}"
echo ""

# Step 2: Enable required APIs
echo -e "${YELLOW}[Step 2/8]${NC} Enabling required Google Cloud APIs..."
gcloud services enable container.googleapis.com --quiet
gcloud services enable containerregistry.googleapis.com --quiet
echo -e "${GREEN}✓ APIs enabled${NC}"
echo ""

# Step 3: Check and install gke-gcloud-auth-plugin
echo -e "${YELLOW}[Step 3/8]${NC} Checking for gke-gcloud-auth-plugin..."
if ! command -v gke-gcloud-auth-plugin &> /dev/null; then
  echo -e "${YELLOW}⚠ gke-gcloud-auth-plugin not found, installing...${NC}"
  gcloud components install gke-gcloud-auth-plugin --quiet
  echo -e "${GREEN}✓ gke-gcloud-auth-plugin installed${NC}"
else
  echo -e "${GREEN}✓ gke-gcloud-auth-plugin already installed${NC}"
fi
echo ""

# Step 4: Build Docker image
echo -e "${YELLOW}[Step 4/8]${NC} Building Docker image for AMD64 platform..."
docker buildx build --platform linux/amd64 -t gcr.io/$PROJECT_ID/$IMAGE_NAME:latest .
echo -e "${GREEN}✓ Docker image built (AMD64)${NC}"
echo ""

# Step 5: Configure Docker and push image
echo -e "${YELLOW}[Step 5/8]${NC} Pushing image to Google Container Registry..."
gcloud auth configure-docker --quiet
docker push gcr.io/$PROJECT_ID/$IMAGE_NAME:latest
echo -e "${GREEN}✓ Image pushed to GCR${NC}"
echo ""

# Step 6: Create GKE cluster (if it doesn't exist)
echo -e "${YELLOW}[Step 6/8]${NC} Creating GKE cluster (this may take 3-5 minutes)..."
if gcloud container clusters describe $CLUSTER_NAME --zone=$ZONE &>/dev/null; then
  echo -e "${YELLOW}⚠ Cluster already exists, skipping creation${NC}"
else
  gcloud container clusters create $CLUSTER_NAME \
    --num-nodes=$NUM_NODES \
    --zone=$ZONE \
    --machine-type=$MACHINE_TYPE \
    --quiet
  echo -e "${GREEN}✓ GKE cluster created${NC}"
fi
echo ""

# Step 7: Get cluster credentials
echo -e "${YELLOW}[Step 7/8]${NC} Getting cluster credentials..."
gcloud container clusters get-credentials $CLUSTER_NAME --zone=$ZONE
echo -e "${GREEN}✓ Cluster credentials configured${NC}"
echo ""

# Step 8: Deploy to Kubernetes
echo -e "${YELLOW}[Step 8/8]${NC} Deploying application to Kubernetes..."

# Apply the deployment and service
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

echo -e "${GREEN}✓ Application deployed${NC}"
echo ""

# Wait for pods to be ready
echo -e "${YELLOW}Waiting for pods to be ready...${NC}"
kubectl wait --for=condition=ready pod -l app=k8s-test-app --timeout=120s

# Get deployment status
echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                    Deployment Status                          ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""
kubectl get deployments
echo ""
kubectl get pods
echo ""

# Get service and wait for external IP
echo -e "${YELLOW}Waiting for LoadBalancer external IP (this may take 2-3 minutes)...${NC}"
echo ""

EXTERNAL_IP=""
for i in {1..60}; do
  EXTERNAL_IP=$(kubectl get service k8s-test-app-service -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || echo "")
  if [ -n "$EXTERNAL_IP" ]; then
    break
  fi
  echo -n "."
  sleep 5
done
echo ""

if [ -n "$EXTERNAL_IP" ]; then
  echo ""
  echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
  echo -e "${GREEN}║              🎉 Deployment Successful! 🎉                     ║${NC}"
  echo -e "${GREEN}╠═══════════════════════════════════════════════════════════════╣${NC}"
  echo -e "${GREEN}║  Your application is now running on GKE!                     ║${NC}"
  echo -e "${GREEN}║                                                               ║${NC}"
  echo -e "${GREEN}║  Web UI:    http://$EXTERNAL_IP                        ║${NC}"
  echo -e "${GREEN}║  API:       http://$EXTERNAL_IP/api                    ║${NC}"
  echo -e "${GREEN}║  Health:    http://$EXTERNAL_IP/health                 ║${NC}"
  echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
  echo ""
  echo -e "${YELLOW}Quick Commands:${NC}"
  echo ""
  echo "  # View logs"
  echo "  kubectl logs -l app=k8s-test-app"
  echo ""
  echo "  # Scale deployment"
  echo "  kubectl scale deployment k8s-test-app --replicas=5"
  echo ""
  echo "  # Delete deployment"
  echo "  kubectl delete -f k8s/deployment.yaml -f k8s/service.yaml"
  echo ""
  echo "  # Delete cluster (to avoid charges)"
  echo "  gcloud container clusters delete $CLUSTER_NAME --zone=$ZONE"
  echo ""
else
  echo -e "${RED}✗ Failed to get external IP. Check the service status:${NC}"
  echo "  kubectl get service k8s-test-app-service"
fi
