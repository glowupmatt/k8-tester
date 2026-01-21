# Telepresence Setup Notes

This document tracks the setup process, issues encountered, and solutions applied for Telepresence integration with the GKE cluster.

## Overview

**Goal**: Enable local development against the live GKE cluster using Telepresence, allowing traffic from the cluster to be routed to a local development environment.

**Cluster Details**:
- **Cluster**: `test-cluster`
- **Zone**: `us-central1-a`
- **Project**: `content-automation-478122`
- **Deployment**: `k8s-test-app` (3 replicas)
- **External IP**: dynamic (see `kubectl get service k8s-test-app-service`)

## Installation Steps Completed

### 1. Telepresence CLI Installation
- **Version**: v2.25.2 (OSS)
- **Installed via**: Homebrew (`brew install telepresenceio/telepresence/telepresence-oss`)
- **Platform**: macOS (darwin-arm64)

### 2. Traffic Manager Installation
- **Namespace**: `ambassador`
- **Installation method**: `telepresence helm install`
- **Status**: Deployed and running (1/1 replicas)

Command used:
```bash
./telepresence-install-manager.sh
```

### 3. Helper Scripts Created
1. `telepresence-install-manager.sh` - One-time Traffic Manager installation
2. `telepresence-connect.sh` - Connect to GKE cluster
3. `telepresence-intercept.sh` - Create traffic intercept
4. `telepresence-disconnect.sh` - Clean disconnect

### 4. Configuration Files
Optional `~/.config/telepresence/config.yml` (not required for OSS):
```yaml
cloud:
  skipLogin: true
timeouts:
  connect: 60s
```

## Issues Encountered & Solutions

### Issue #1: Script Connection Detection Bug ✅ FIXED

**Problem**:
- `telepresence-intercept.sh` was hanging at "Checking for existing intercepts..."
- `telepresence-connect.sh` incorrectly reported "Already connected" when daemon was running but not connected to Traffic Manager

**Root Cause**:
Both scripts were checking if the Telepresence daemon was running (`telepresence status &>/dev/null`) instead of verifying actual connection to the Traffic Manager.

**Evidence**:
```bash
$ telepresence status
Traffic Manager: Not connected  # <-- Not connected!
User Daemon: Running           # <-- But daemon is running

$ ./telepresence-connect.sh
✓ Already connected to cluster  # <-- FALSE POSITIVE
```

**Solution Applied**:

**File**: `telepresence-connect.sh` (line 36)
```bash
# BEFORE (BUGGY):
if telepresence status &>/dev/null; then

# AFTER (FIXED):
if telepresence status 2>/dev/null | grep -Eq "Connected to context|Kubernetes context:|Status[[:space:]]*:[[:space:]]*Connected"; then
```

**File**: `telepresence-intercept.sh` (lines 32 & 42)
```bash
# BEFORE (BUGGY):
if ! telepresence status &>/dev/null; then
  # ...
fi

if telepresence list | grep -q "$DEPLOYMENT.*intercepted"; then

# AFTER (FIXED):
if ! telepresence status 2>/dev/null | grep -Eq "Connected to context|Kubernetes context:|Status[[:space:]]*:[[:space:]]*Connected"; then
  # ...
fi

if timeout 10s telepresence list 2>/dev/null | grep -q "$DEPLOYMENT.*intercepted"; then
```

**Key Improvements**:
1. ✅ Properly checks for Traffic Manager connection, not just daemon status
2. ✅ Added `timeout 10s` to prevent infinite hangs on `telepresence list`
3. ✅ Suppresses stderr with `2>/dev/null` for cleaner output
4. ✅ Scripts now fail gracefully with clear error messages

**Testing**: Scripts correctly detect connection state and exit with helpful messages when not connected.

---

### Issue #2: Telepresence Authentication Error ✅ RESOLVED

**Problem**:
```
telepresence connect: error: connector.Connect: rpc error: code = Unauthenticated desc = you're not authenticated, please login
```

**Resolution**:
- Switched from the stale Homebrew tap `datawire/blackbird` to the official `telepresenceio/telepresence` tap
- Installed `telepresence-oss` v2.25.2
- Restarted daemons with `telepresence quit -s`

**Result**: `telepresence connect` succeeds and Traffic Manager reports connected.

### Issue #3: Interceptable Port Mismatch ✅ FIXED

**Problem**:
```
has no interceptable port matching port 8080
```

**Root Cause**: The service exposes port 80 and targets container port 8080. Telepresence intercepts service ports.

**Solution**:
```bash
telepresence intercept k8s-test-app --service k8s-test-app-service --port 8080:80
```

### Debugging Setup ✅ DOCUMENTED (Optional)

**Local debugging** (with Telepresence intercept):
- `npm run dev:debug` (inspector on 9230)
- VS Code: **Attach to Nodemon (9230)**

**In-cluster debugging** (no Telepresence):
- Add `NODE_OPTIONS=--inspect=0.0.0.0:9229` to `k8s/deployment.yaml` temporarily
- `kubectl port-forward deployment/k8s-test-app 9229:9229`
- VS Code: **Attach to Pod (9229)**

**Note**: Inspector settings were removed from `k8s/deployment.yaml` after causing pod restarts. Re-enable only when needed.

---

## Current Cluster State

### Kubernetes Resources
```bash
# Traffic Manager
$ kubectl get all -n ambassador
NAME                                   READY   STATUS    RESTARTS   AGE
pod/traffic-manager-xxxxxxxxxx-xxxxx   1/1     Running   0          15m

NAME                      TYPE        CLUSTER-IP    EXTERNAL-IP   PORT(S)             AGE
service/agent-injector    ClusterIP   10.x.x.x      <none>        443/TCP             15m
service/traffic-manager   ClusterIP   10.x.x.x      <none>        8081/TCP,8022/TCP   15m

NAME                              READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/traffic-manager   1/1     1            1           15m

# Application Deployment
$ kubectl get pods -l app=k8s-test-app
NAME                           READY   STATUS    RESTARTS   AGE
k8s-test-app-xxxxxxxxxx-xxxxx  1/1     Running   0          2h
k8s-test-app-xxxxxxxxxx-xxxxx  1/1     Running   0          2h
k8s-test-app-xxxxxxxxxx-xxxxx  1/1     Running   0          2h

$ kubectl get service k8s-test-app-service
NAME                   TYPE           CLUSTER-IP    EXTERNAL-IP      PORT(S)        AGE
k8s-test-app-service   LoadBalancer   10.x.x.x      <external-ip>    80:xxxxx/TCP   2h
```

### Local Telepresence State
```bash
$ telepresence status
OSS User Daemon: Running
  Version           : 2.25.2
  Status            : Connected
  Kubernetes context: gke_content-automation-478122_us-central1-a_test-cluster
  Namespace         : default
  Manager namespace : ambassador
OSS Root Daemon: Running
  Version: v2.25.2
OSS Traffic Manager: Connected
  Version: v2.25.2
```

## Documentation Created

1. ✅ `README.md` - Updated with Telepresence Quick Start section
2. ✅ `TELEPRESENCE.md` - Complete guide with workflow, troubleshooting, and examples
3. ✅ `telepresence-install-manager.sh` - Traffic Manager installation script
4. ✅ `telepresence-connect.sh` - Connection script (FIXED)
5. ✅ `telepresence-intercept.sh` - Intercept creation script (FIXED)
6. ✅ `telepresence-disconnect.sh` - Disconnect script
7. ✅ `.gitignore` - Updated to ignore `.env.telepresence` and `.telepresence/`
8. ✅ This document - Setup notes and troubleshooting

## Intended Workflow (When Auth Issue Resolved)

```bash
# 1. One-time setup: Install Traffic Manager
./telepresence-install-manager.sh

# 2. Connect to cluster
./telepresence-connect.sh
# Expected: "✓ Connected to cluster"

# 3. Create intercept
./telepresence-intercept.sh
# Expected: Creates intercept for k8s-test-app, forwards traffic to localhost:8080

# 4. Start local server
npm run dev
# Runs nodemon on port 8080 with auto-reload

# 5. Test
# Visit http://35.202.79.147
# Traffic should route to your local machine
# You should see requests in your local terminal

# 6. Disconnect when done
./telepresence-disconnect.sh
```

## Files Modified

| File | Status | Changes |
|------|--------|---------|
| `telepresence-connect.sh` | ✅ Fixed | Line 36: Added Traffic Manager connection check |
| `telepresence-intercept.sh` | ✅ Fixed | Lines 32, 42: Added connection check + timeout |
| `TELEPRESENCE.md` | ✅ Created | Complete documentation with examples |
| `README.md` | ✅ Updated | Added Telepresence Quick Start section |
| `.gitignore` | ✅ Updated | Ignores `.env.telepresence` and `.telepresence/` |
| `~/.config/telepresence/config.yml` | ✅ Created | OSS-only configuration |

## Key Learnings

1. **Always verify actual connection state**, not just daemon/service status
2. **Add timeouts to network operations** that can hang indefinitely
3. **Telepresence v2.20.2 has authentication issues** in OSS-only mode
4. **Traffic Manager logs are useful** but connector/daemon logs are more informative
5. **Scripts should fail gracefully** with clear next steps for the user

## Summary

✅ **What's Working**:
- Traffic Manager deployed and running in GKE cluster
- Helper scripts created and tested (connection detection logic fixed)
- Documentation complete
- Local Telepresence CLI installed and daemon running

❌ **What's Blocking**:
- Cannot establish connection from local CLI to Traffic Manager due to authentication error
- Need to resolve authentication issue before testing intercept functionality

**Status**: Telepresence 2.25.2 OSS connected, intercept and debugging workflows documented.

---

*Last Updated: 2026-01-20*
*Telepresence Version: v2.25.2*
*GKE Cluster: test-cluster (us-central1-a)*
