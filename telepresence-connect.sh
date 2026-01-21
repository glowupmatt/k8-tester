#!/bin/bash

# Telepresence Connect Script
# Connects to the GKE cluster and installs Traffic Manager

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

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         Telepresence - Connect to GKE Cluster                ║${NC}"
echo -e "${BLUE}╠═══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${BLUE}║  Cluster: ${CLUSTER_NAME}                                      ║${NC}"
echo -e "${BLUE}║  Zone: ${ZONE}                                      ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Ensure kubectl is configured for GKE cluster
echo -e "${YELLOW}[1/3]${NC} Verifying GKE cluster credentials..."
gcloud container clusters get-credentials $CLUSTER_NAME --zone=$ZONE --project=$PROJECT_ID --quiet
echo -e "${GREEN}✓ Cluster credentials configured${NC}"
echo ""

# Step 2: Check current Telepresence status
echo -e "${YELLOW}[2/3]${NC} Checking Telepresence status..."
# Check if connected by parsing status output (handles newer OSS status format)
if telepresence status 2>/dev/null | grep -Eq "Connected to context|Kubernetes context:|Status[[:space:]]*:[[:space:]]*Connected"; then
  echo -e "${GREEN}✓ Already connected to cluster${NC}"
  telepresence status
else
  echo -e "${YELLOW}⚠ Not connected, establishing connection...${NC}"

  # Step 3: Connect to cluster
  echo -e "${YELLOW}[3/3]${NC} Connecting to cluster (this may take a minute)..."
  telepresence connect

  echo ""
  echo -e "${GREEN}✓ Connected to cluster${NC}"
  echo ""

  # Show status
  telepresence status
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Connection Established! ✓                        ║${NC}"
echo -e "${GREEN}╠═══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  Next Steps:                                                  ║${NC}"
echo -e "${GREEN}║  1. Run ./telepresence-intercept.sh to intercept traffic      ║${NC}"
echo -e "${GREEN}║  2. Run 'npm run dev' to start your local server             ║${NC}"
echo -e "${GREEN}║  3. Test by visiting the external IP                         ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""
