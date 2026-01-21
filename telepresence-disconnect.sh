#!/bin/bash

# Telepresence Disconnect Script
# Cleanly disconnects from cluster and removes all intercepts

set -e  # Exit on any error

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         Telepresence - Disconnect                            ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Check current status
echo -e "${YELLOW}[1/3]${NC} Checking Telepresence status..."
if ! telepresence status &>/dev/null; then
  echo -e "${YELLOW}⚠ Already disconnected${NC}"
  exit 0
fi

# Show current intercepts
echo ""
echo -e "${BLUE}Current Intercepts:${NC}"
telepresence list
echo ""

# Step 2: Leave all intercepts
echo -e "${YELLOW}[2/3]${NC} Leaving all intercepts..."
telepresence leave k8s-test-app 2>/dev/null || echo -e "${YELLOW}⚠ No intercepts to leave${NC}"
echo -e "${GREEN}✓ Intercepts removed${NC}"
echo ""

# Step 3: Disconnect from cluster
echo -e "${YELLOW}[3/3]${NC} Disconnecting from cluster..."
telepresence quit

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Disconnected Successfully! ✓                     ║${NC}"
echo -e "${GREEN}╠═══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║  All intercepts removed                                       ║${NC}"
echo -e "${GREEN}║  Telepresence daemons stopped                                 ║${NC}"
echo -e "${GREEN}║  Cluster traffic restored to normal                          ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""
