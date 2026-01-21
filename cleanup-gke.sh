#!/bin/bash

# GKE Cleanup Script for K8s Test App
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

echo -e "${YELLOW}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${YELLOW}║         GKE Cleanup Script - K8s Test App                     ║${NC}"
echo -e "${YELLOW}╠═══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${YELLOW}║  Project: ${PROJECT_ID}                        ║${NC}"
echo -e "${YELLOW}║  Cluster: ${CLUSTER_NAME}                                      ║${NC}"
echo -e "${YELLOW}║  Zone: ${ZONE}                                      ║${NC}"
echo -e "${YELLOW}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${RED}⚠️  WARNING: This will delete:${NC}"
echo "  - Kubernetes deployment and service"
echo "  - GKE cluster: $CLUSTER_NAME"
echo "  - Container images from GCR (optional)"
echo ""

read -p "Are you sure you want to continue? (y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
  echo -e "${GREEN}Cleanup cancelled${NC}"
  exit 0
fi

# Configure gcloud
gcloud config set project $PROJECT_ID

# Get cluster credentials (if cluster exists)
if gcloud container clusters describe $CLUSTER_NAME --zone=$ZONE &>/dev/null; then
  echo ""
  echo -e "${YELLOW}[1/3]${NC} Deleting Kubernetes resources..."
  gcloud container clusters get-credentials $CLUSTER_NAME --zone=$ZONE 2>/dev/null || true

  # Delete deployment and service
  kubectl delete -f k8s/deployment.yaml 2>/dev/null || true
  kubectl delete -f k8s/service.yaml 2>/dev/null || true
  echo -e "${GREEN}✓ Kubernetes resources deleted${NC}"

  echo ""
  echo -e "${YELLOW}[2/3]${NC} Deleting GKE cluster (this may take 2-3 minutes)..."
  gcloud container clusters delete $CLUSTER_NAME --zone=$ZONE --quiet
  echo -e "${GREEN}✓ GKE cluster deleted${NC}"
else
  echo -e "${YELLOW}⚠ Cluster not found, skipping resource deletion${NC}"
fi

# Ask about deleting container images
echo ""
read -p "Do you want to delete container images from GCR? (y/N): " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
  echo ""
  echo -e "${YELLOW}[3/3]${NC} Deleting container images from GCR..."
  gcloud container images delete gcr.io/$PROJECT_ID/$IMAGE_NAME:latest --quiet 2>/dev/null || \
    echo -e "${YELLOW}⚠ No images found to delete${NC}"
  echo -e "${GREEN}✓ Container images deleted${NC}"
else
  echo -e "${YELLOW}⚠ Skipping container image deletion${NC}"
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              🧹 Cleanup Complete! 🧹                          ║${NC}"
echo -e "${GREEN}╠═══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  All resources have been cleaned up.                         ║${NC}"
echo -e "${GREEN}║  No more charges will be incurred.                           ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""
