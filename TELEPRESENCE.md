# Telepresence - Live Cluster Development Guide

Debug and develop your application locally while connected to your live GKE cluster.

## What is Telepresence?

Telepresence allows you to:
- **Intercept** traffic from your live GKE cluster to your local machine
- **Debug** production-like environments locally
- **Test** changes without building/pushing Docker images
- **Access** cluster services and dependencies as if you're running in the cluster

## Prerequisites

- ✅ Telepresence OSS CLI installed (v2.25.2+)
- ✅ `gke-gcloud-auth-plugin` installed (required for GKE auth)
- ✅ kubectl configured for GKE cluster `test-cluster`
- ✅ GKE cluster running with `k8s-test-app` deployed
- ✅ Local port 8080 available
- ✅ Node.js and npm installed

## Install/Upgrade Telepresence

Telepresence is installed via the official Homebrew tap:

```bash
brew uninstall datawire/blackbird/telepresence || true
brew tap telepresenceio/telepresence
brew install telepresenceio/telepresence/telepresence-oss
```

## Quick Start

### 1. Install Traffic Manager (First Time Only)
```bash
./telepresence-install-manager.sh
```

This will:
- Configure kubectl credentials for GKE
- Install Telepresence Traffic Manager in the `ambassador` namespace
- Verify the installation

**Note**: This only needs to be done once per cluster. The Traffic Manager enables traffic interception.

### 2. Connect to GKE Cluster
```bash
./telepresence-connect.sh
```

This will:
- Configure kubectl credentials for GKE
- Connect to the Traffic Manager
- Establish local network routing

### 3. Create Intercept
```bash
./telepresence-intercept.sh
```

This will:
- Intercept traffic to `k8s-test-app` deployment
- Forward service port 80 → localhost:8080
- Export environment variables to `.env.telepresence`

### 4. Start Local Development
```bash
npm install  # If not already done
npm run dev  # Starts nodemon on port 8080
```

Your local server will receive traffic from the GKE cluster!

For local debugging in VS Code:
```bash
npm run dev:debug  # Starts nodemon with inspector on 9230
```

### 5. Test It
Visit your GKE external IP:
```bash
kubectl get service k8s-test-app-service -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
```

The request will be routed to your local machine. Check your terminal to see the logs!

### 6. Disconnect When Done
```bash
./telepresence-disconnect.sh
```

This will:
- Remove all intercepts
- Disconnect from cluster
- Restore normal traffic flow

## Traffic Manager

### What is the Traffic Manager?

The Traffic Manager is a deployment that runs in your GKE cluster (in the `ambassador` namespace) and enables Telepresence to intercept traffic. It acts as the bridge between your cluster and your local machine.

### Installation

**First time setup** (run once per cluster):
```bash
./telepresence-install-manager.sh
```

This installs the Traffic Manager using Helm and verifies it's running correctly.

### Check Traffic Manager Status

```bash
# Check if Traffic Manager is installed
kubectl get deployment traffic-manager -n ambassador

# View Traffic Manager pods
kubectl get pods -n ambassador -l app=traffic-manager

# View Traffic Manager logs
kubectl logs -n ambassador -l app=traffic-manager
```

### Uninstall Traffic Manager

If you need to remove the Traffic Manager:
```bash
telepresence uninstall --everything
```

**Note**: This will remove the Traffic Manager from the cluster and disconnect all users.

## How It Works

### Traffic Flow

**Without Intercept:**
```
Internet → LoadBalancer → k8s-test-app-service → Pod (in GKE)
```

**With Intercept:**
```
Internet → LoadBalancer → k8s-test-app-service → Telepresence → Your Local Machine
```

### Architecture

```
┌──────────────────────────────────────────────────────────┐
│  GKE Cluster (test-cluster)                              │
│                                                           │
│  ┌─────────────────────────────────────────────┐         │
│  │ Traffic Manager (ambassador namespace)      │         │
│  │ - Manages intercepts                        │         │
│  │ - Routes traffic                            │         │
│  └─────────────────────────────────────────────┘         │
│                    │                                      │
│  ┌─────────────────▼──────────────────────────┐          │
│  │ k8s-test-app-service (LoadBalancer)        │          │
│  └─────────────────┬──────────────────────────┘          │
│                    │                                      │
│         ┌──────────┴──────────┐                          │
│         ▼                     ▼                           │
│  ┌─────────────┐      ┌─────────────┐                    │
│  │ Pod 1       │      │ Pod 2       │ (Normal traffic)   │
│  │ (Not inter- │      │ (Not inter- │                    │
│  │  cepted)    │      │  cepted)    │                    │
│  └─────────────┘      └─────────────┘                    │
│                                                           │
└───────────────────────────────────────────────────────────┘
                        │
                        │ (Intercepted traffic)
                        ▼
          ┌─────────────────────────────────┐
          │  Your Local Machine              │
          │                                  │
          │  localhost:8080                  │
          │  (npm run dev)                   │
          └─────────────────────────────────┘
```

## Use Cases

### 1. Local Debugging with Live Services
Test your local changes against production databases, APIs, and services.

### 2. Quick Iteration
No need to:
- Build Docker images
- Push to GCR
- Wait for pod restarts

Just save your file and nodemon restarts instantly!

### 3. Production-Like Environment
Your local code runs with:
- Same environment variables as pods
- Same network access to cluster services
- Same service discovery

### 4. Team Collaboration
- Only YOUR traffic gets intercepted
- Other team members see normal production
- Personal development intercepts

## Common Commands

### Check Telepresence Status
```bash
telepresence status
```

### List Active Intercepts
```bash
telepresence list
```

### View Environment Variables
```bash
cat .env.telepresence
```

### Manual Intercept (Advanced)
```bash
telepresence intercept k8s-test-app \
  --service k8s-test-app-service \
  --port 8080:80 \
  --env-file .env.telepresence
```

### Leave Specific Intercept
```bash
telepresence leave k8s-test-app
```

### Complete Disconnect
```bash
telepresence quit -s
```

## Telepresence vs Tilt

Both tools are available in this project:

| Feature | Tilt | Telepresence |
|---------|------|--------------|
| **Target** | Local K8s cluster | Live GKE cluster |
| **Use Case** | Local development | Live debugging |
| **Build Required** | Yes | No |
| **Live Reload** | File sync | Local nodemon |
| **Cluster Access** | Local services | Full GKE services |
| **Best For** | Daily development | Production debugging |

**Recommendation**: Use Tilt for daily development, Telepresence for debugging live issues or testing against production services.

## Troubleshooting

### Port Already in Use
If port 8080 is busy:
```bash
# Find and kill the process
lsof -ti:8080 | xargs kill -9

# Or use a different port in telepresence-intercept.sh
LOCAL_PORT=3000  # Change this
```

### Connection Failed
```bash
# Verify cluster access
kubectl get pods

# Re-authenticate
gcloud container clusters get-credentials test-cluster --zone=us-central1-a

# Try connecting again
./telepresence-connect.sh
```

### Intercept Not Working
```bash
# Check intercept status
telepresence list

# Leave and recreate
telepresence leave k8s-test-app
./telepresence-intercept.sh
```

If you see:
```
has no interceptable port matching port 8080
```
Use the service port (80) instead of the container port (8080):
```
telepresence intercept k8s-test-app --service k8s-test-app-service --port 8080:80
```

If pods go into CrashLoopBackOff while an intercept is active, the health checks are likely being intercepted.
Leave the intercept or make sure your local server is running:
```
telepresence leave k8s-test-app
```

### Traffic Manager Issues
```bash
# Check Traffic Manager pods
kubectl get pods -n ambassador

# If stuck, quit and reconnect
telepresence quit -s
./telepresence-connect.sh
```

### Clean Slate
```bash
# Complete reset
telepresence quit -s
telepresence uninstall --agent k8s-test-app
rm -rf ~/.telepresence

# Reconnect
./telepresence-connect.sh
```

## Debugging

### Local Debugging (Telepresence Intercept)

1) Connect and intercept:
```bash
./telepresence-connect.sh
./telepresence-intercept.sh
```

2) Start the app with the inspector:
```bash
npm run dev:debug
```

3) In VS Code, run **Attach to Nodemon (9230)**.

### In-Cluster Debugging (No Telepresence)

This attaches VS Code to a pod running in GKE. Enable the inspector only while debugging, then remove it afterward.

1) Add the inspector to the deployment (example):
```yaml
        ports:
        - containerPort: 8080
        - containerPort: 9229
        env:
        - name: NODE_OPTIONS
          value: "--inspect=0.0.0.0:9229"
```

2) Deploy the change and restart the pods:
```bash
kubectl apply -f k8s/deployment.yaml
kubectl rollout restart deployment/k8s-test-app
kubectl rollout status deployment/k8s-test-app
```

3) Port-forward the inspector:
```bash
kubectl port-forward deployment/k8s-test-app 9229:9229
```

4) In VS Code, run **Attach to Pod (9229)**.

## Environment Variables

The intercept automatically exports pod environment variables to `.env.telepresence`:

```bash
PORT=8080
# ... other vars from the pod
```

To use them in your local app:
```bash
# Load env vars
source .env.telepresence

# Or use with npm
npm run dev
```

## Best Practices

1. **Always disconnect** when done to avoid stale intercepts
2. **Use scripts** for consistency (`./telepresence-*.sh`)
3. **Check status** before creating intercepts (`telepresence status`)
4. **Local server running** before traffic hits (start `npm run dev` first)
5. **Monitor logs** to see intercepted requests

## Security Notes

- Telepresence requires cluster admin permissions to install Traffic Manager
- Intercepts are personal - only your traffic is affected
- Environment variables may contain sensitive data (`.env.telepresence` is gitignored)
- Always disconnect when done to prevent unauthorized access

## Files Created

- `.env.telepresence` - Environment variables from pod (gitignored)
- `.vscode/launch.json` - VS Code debug attach configs
- `~/.telepresence/` - Telepresence config and state

## Learn More

- [Telepresence Documentation](https://www.telepresence.io/docs/)
- [Quick Start Guide](https://www.telepresence.io/docs/latest/quick-start/)
- [Intercepts Reference](https://www.telepresence.io/docs/latest/reference/intercepts/)

## Support

For issues or questions:
- Check the [Troubleshooting](#troubleshooting) section
- Run `telepresence version` to verify installation
- Check logs: `telepresence list` and `kubectl logs -n ambassador -l app=traffic-manager`
