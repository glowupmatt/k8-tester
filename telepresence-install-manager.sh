#!/bin/bash

# Telepresence Traffic Manager Installation Script
# Installs the Traffic Manager in the GKE cluster

set -e  # Exit on any error

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
CLUSTER_NAME="test-cluster"
ZONE="us-central1-a"
PROJECT_ID="content-automation-478122"
NAMESPACE="ambassador"

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         Telepresence - Install Traffic Manager               ║${NC}"
echo -e "${BLUE}╠═══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${BLUE}║  Cluster: ${CLUSTER_NAME}                                      ║${NC}"
echo -e "${BLUE}║  Namespace: ${NAMESPACE}                                    ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Ensure kubectl is configured for GKE cluster
echo -e "${YELLOW}[1/4]${NC} Configuring kubectl for GKE cluster..."
gcloud container clusters get-credentials $CLUSTER_NAME --zone=$ZONE --project=$PROJECT_ID --quiet
echo -e "${GREEN}✓ Cluster credentials configured${NC}"
echo ""

# Step 2: Check if Traffic Manager is already installed
echo -e "${YELLOW}[2/4]${NC} Checking for existing Traffic Manager..."
if kubectl get namespace $NAMESPACE &>/dev/null; then
  if kubectl get deployment traffic-manager -n $NAMESPACE &>/dev/null; then
    echo -e "${GREEN}✓ Traffic Manager already installed${NC}"
    echo ""
    kubectl get deployment traffic-manager -n $NAMESPACE
    echo ""
    read -p "Do you want to reinstall/upgrade? (y/N): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
      echo -e "${YELLOW}Keeping existing installation${NC}"
      exit 0
    fi
    echo -e "${YELLOW}Uninstalling existing Traffic Manager...${NC}"
    telepresence uninstall --everything || true
    echo -e "${GREEN}✓ Uninstalled${NC}"
  fi
else
  echo -e "${YELLOW}⚠ Traffic Manager not found${NC}"
fi
echo ""

# Step 3: Install Traffic Manager using Helm
echo -e "${YELLOW}[3/4]${NC} Installing Traffic Manager..."
echo -e "${YELLOW}This will install the Traffic Manager in the '${NAMESPACE}' namespace${NC}"
echo ""

# Install using telepresence helm install
telepresence helm install

echo ""
echo -e "${GREEN}✓ Traffic Manager installed${NC}"
echo ""

# Step 4: Verify installation
echo -e "${YELLOW}[4/4]${NC} Verifying Traffic Manager installation..."
echo ""

# Wait for deployment to be ready
kubectl wait --for=condition=available --timeout=120s deployment/traffic-manager -n $NAMESPACE

echo ""
echo -e "${GREEN}Traffic Manager Status:${NC}"
kubectl get deployment traffic-manager -n $NAMESPACE
echo ""
kubectl get pods -n $NAMESPACE -l app=traffic-manager

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Traffic Manager Installed! ✓                     ║${NC}"
echo -e "${GREEN}╠═══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  The Traffic Manager is now running in your cluster          ║${NC}"
echo -e "${GREEN}║                                                               ║${NC}"
echo -e "${GREEN}║  Next Steps:                                                  ║${NC}"
echo -e "${GREEN}║  1. Run ./telepresence-connect.sh to connect                 ║${NC}"
echo -e "${GREEN}║  2. Run ./telepresence-intercept.sh to create intercept      ║${NC}"
echo -e "${GREEN}║  3. Run 'npm run dev' to start your local server             ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""
