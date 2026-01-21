#!/bin/bash

# Telepresence Intercept Script
# Creates an intercept for k8s-test-app to route traffic to local machine

set -e  # Exit on any error

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configuration
DEPLOYMENT="k8s-test-app"
SERVICE_NAME="k8s-test-app-service"
SERVICE_PORT=80
LOCAL_PORT=8080
CONTAINER_PORT=8080
ENV_FILE=".env.telepresence"

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         Telepresence - Create Intercept                      ║${NC}"
echo -e "${BLUE}╠═══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${BLUE}║  Deployment: ${DEPLOYMENT}                                   ║${NC}"
echo -e "${BLUE}║  Local Port: ${LOCAL_PORT}                                         ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Check if connected to Traffic Manager
echo -e "${YELLOW}[1/3]${NC} Checking Telepresence connection..."
if ! telepresence status 2>/dev/null | grep -Eq "Connected to context|Kubernetes context:|Status[[:space:]]*:[[:space:]]*Connected"; then
  echo -e "${RED}✗ Not connected to cluster${NC}"
  echo -e "${YELLOW}→ Run ./telepresence-connect.sh first${NC}"
  exit 1
fi
echo -e "${GREEN}✓ Connected to cluster${NC}"
echo ""

# Step 2: Check if intercept already exists
echo -e "${YELLOW}[2/3]${NC} Checking for existing intercepts..."
if timeout 10s telepresence list 2>/dev/null | grep -q "$DEPLOYMENT.*intercepted"; then
  echo -e "${YELLOW}⚠ Intercept already exists${NC}"
  echo ""
  telepresence list
  echo ""
  read -p "Do you want to leave and recreate the intercept? (y/N): " -n 1 -r
  echo ""
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Leaving existing intercept...${NC}"
    telepresence leave $DEPLOYMENT
    echo -e "${GREEN}✓ Intercept removed${NC}"
  else
    echo -e "${YELLOW}Keeping existing intercept${NC}"
    exit 0
  fi
fi

# Step 3: Create intercept
echo -e "${YELLOW}[3/3]${NC} Creating intercept for $DEPLOYMENT..."
echo -e "${YELLOW}This will:${NC}"
echo "  - Intercept traffic to $DEPLOYMENT via $SERVICE_NAME"
echo "  - Forward service port $SERVICE_PORT → localhost:$LOCAL_PORT"
echo "  - Extract environment variables to $ENV_FILE"
echo ""

telepresence intercept $DEPLOYMENT \
  --service $SERVICE_NAME \
  --port $LOCAL_PORT:$SERVICE_PORT \
  --env-file $ENV_FILE

echo ""
echo -e "${GREEN}✓ Intercept created${NC}"
echo ""

# Show intercept details
echo -e "${BLUE}Current Intercepts:${NC}"
telepresence list

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Intercept Active! ✓                              ║${NC}"
echo -e "${GREEN}╠═══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  Traffic is now being routed to your local machine!          ║${NC}"
echo -e "${GREEN}║                                                               ║${NC}"
echo -e "${GREEN}║  Next Steps:                                                  ║${NC}"
echo -e "${GREEN}║  1. Run 'npm run dev' to start your local server on port 8080║${NC}"
echo -e "${GREEN}║  2. Visit http://35.202.79.147 to test                       ║${NC}"
echo -e "${GREEN}║  3. Your local logs will show incoming requests              ║${NC}"
echo -e "${GREEN}║                                                               ║${NC}"
echo -e "${GREEN}║  Environment variables saved to: $ENV_FILE            ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""
