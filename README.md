# Kubernetes Test App for Google Cloud

A simple Node.js test application designed to run on Kubernetes in Google Cloud Platform (GKE).

## Features

- Simple Express.js server with beautiful web UI
- Visual dashboard showing pod information
- Health check endpoint for Kubernetes probes
- JSON API endpoint for programmatic access
- Containerized with Docker
- Ready for Kubernetes deployment (local or GKE)
- Tilt integration for rapid local development

## Prerequisites

### For Local Development with Tilt
- [Docker](https://docs.docker.com/get-docker/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- [Tilt](https://docs.tilt.dev/install.html)
- Local Kubernetes cluster ([Docker Desktop](https://www.docker.com/products/docker-desktop/), [Minikube](https://minikube.sigs.k8s.io/), or [kind](https://kind.sigs.k8s.io/))

### For GKE Deployment
- [Google Cloud SDK](https://cloud.google.com/sdk/docs/install)
- [Docker](https://docs.docker.com/get-docker/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- A Google Cloud Platform account with billing enabled

## Local Development

1. Install dependencies:
```bash
npm install
```

2. Run locally:
```bash
npm start
```

3. Test the application:
```bash
curl http://localhost:8080
curl http://localhost:8080/health
```

## Local Kubernetes Development with Tilt

Tilt automates the build-deploy-test cycle for local Kubernetes development with live updates.

### Prerequisites

Ensure you have a local Kubernetes cluster running:

**Docker Desktop:**
- Enable Kubernetes in Docker Desktop settings

**Minikube:**
```bash
minikube start
```

**kind:**
```bash
kind create cluster
```

### Running with Tilt

1. Verify your Kubernetes context:
```bash
kubectl config current-context
```

2. Start Tilt:
```bash
tilt up
```

3. Tilt will:
   - Build your Docker image locally
   - Deploy to your local Kubernetes cluster
   - Set up port forwarding to `localhost:8080`
   - Watch for file changes and auto-rebuild/redeploy
   - Show logs in real-time

4. Open the Tilt UI (automatically opens in browser or visit `http://localhost:10350`)

5. Access your application at `http://localhost:8080`

### Development Workflow with Tilt

- **Edit code**: Make changes to `server.js` and save
- **Automatic sync**: Tilt syncs changes to the running container
- **Live reload**: Nodemon detects changes and automatically restarts the server
- **Instant feedback**: Changes appear within 1-2 seconds
- **View logs**: See application logs in the Tilt UI, including nodemon restart messages
- **Monitor resources**: Track pod status, rebuilds, and errors

#### How Auto-Reload Works

The development setup uses:
- **Nodemon**: Watches for file changes inside the container
- **Tilt Live Update**: Syncs your local files to the container without rebuilding
- **Fast iteration**: Edit → Save → Auto-restart (< 2 seconds)

### Tilt Commands

```bash
# Start Tilt in the foreground
tilt up

# Start Tilt and watch in background
tilt up &

# Stop all resources
tilt down

# View Tilt status
tilt status

# Trigger a manual rebuild
tilt trigger k8s-test-app
```

### Benefits of Tilt

- **Fast iteration**: Live updates without full rebuilds
- **Visual dashboard**: See all resources at a glance
- **Easy debugging**: Logs and errors in one place
- **Port forwarding**: Automatic local access
- **File watching**: Auto-rebuild on changes

## Live Cluster Development with Telepresence

Telepresence enables you to debug and develop locally while connected to your live GKE cluster.

### Quick Start

1. **Install Traffic Manager** (first time only):
```bash
./telepresence-install-manager.sh
```

2. **Connect to GKE cluster**:
```bash
./telepresence-connect.sh
```

3. **Start intercept**:
```bash
./telepresence-intercept.sh
```

4. **Run local server**:
```bash
npm run dev
```

5. **Test**: Visit http://35.202.79.147 - traffic routes to your local machine!

6. **Disconnect when done**:
```bash
./telepresence-disconnect.sh
```

### How It Works

Telepresence intercepts traffic from your live GKE cluster and routes it to your local machine:

```
Internet → GKE LoadBalancer → Telepresence → Your Local Machine (localhost:8080)
```

### Benefits

- **Live debugging**: Test against production services and databases
- **Fast iteration**: No Docker builds or image pushes needed
- **Environment parity**: Same env vars and network access as cluster
- **Personal intercepts**: Only your traffic is affected

### When to Use

- **Tilt**: Daily development on local K8s cluster
- **Telepresence**: Debugging live issues or testing against production services

See [TELEPRESENCE.md](TELEPRESENCE.md) for detailed documentation.

## Deployment to Google Kubernetes Engine (GKE)

### Quick Deployment (Automated Script)

The fastest way to deploy to GKE is using the automated deployment script:

```bash
# Deploy everything to GKE with one command
./deploy-gke.sh
```

This script will:
- Configure your GCP project (content-automation-478122)
- Enable required APIs
- Build and push the Docker image to GCR
- Create a GKE cluster (3 nodes, e2-medium)
- Deploy your application
- Display the external IP when ready

**Cleanup when done:**
```bash
# Remove all GKE resources to avoid charges
./cleanup-gke.sh
```

### Manual Deployment Steps

If you prefer to deploy manually or customize the process:

#### Step 1: Set up Google Cloud Project

```bash
# Set your project ID
export PROJECT_ID="content-automation-478122"
gcloud config set project $PROJECT_ID

# Enable required APIs
gcloud services enable container.googleapis.com
gcloud services enable containerregistry.googleapis.com
```

### Step 2: Build and Push Docker Image

```bash
# Build the Docker image
docker build -t gcr.io/$PROJECT_ID/k8s-test-app:latest .

# Configure Docker to use gcloud as credential helper
gcloud auth configure-docker

# Push the image to Google Container Registry
docker push gcr.io/$PROJECT_ID/k8s-test-app:latest
```

### Step 3: Create GKE Cluster

```bash
# Create a GKE cluster (this may take a few minutes)
gcloud container clusters create test-cluster \
  --num-nodes=3 \
  --zone=us-central1-a \
  --machine-type=e2-medium

# Get cluster credentials
gcloud container clusters get-credentials test-cluster --zone=us-central1-a
```

### Step 4: Update Kubernetes Manifests

Edit `k8s/deployment.yaml` and replace `PROJECT_ID` with your actual Google Cloud project ID:

```yaml
image: gcr.io/YOUR_PROJECT_ID/k8s-test-app:latest
```

### Step 5: Deploy to Kubernetes

```bash
# Apply the deployment
kubectl apply -f k8s/deployment.yaml

# Apply the service
kubectl apply -f k8s/service.yaml

# Check deployment status
kubectl get deployments
kubectl get pods
kubectl get services
```

### Step 6: Access Your Application

```bash
# Get the external IP (may take a few minutes to provision)
kubectl get service k8s-test-app-service

# Once EXTERNAL-IP is available, test the application
curl http://EXTERNAL-IP
```

## Useful Commands

```bash
# View logs
kubectl logs -l app=k8s-test-app

# Scale deployment
kubectl scale deployment k8s-test-app --replicas=5

# Update deployment with new image
kubectl set image deployment/k8s-test-app k8s-test-app=gcr.io/$PROJECT_ID/k8s-test-app:v2

# Delete deployment
kubectl delete -f k8s/deployment.yaml
kubectl delete -f k8s/service.yaml

# Delete cluster (to avoid charges)
gcloud container clusters delete test-cluster --zone=us-central1-a
```

## Application Endpoints

- `GET /` - Beautiful web UI showing pod information and status
- `GET /api` - JSON API returning pod hostname, platform, uptime, and timestamp
- `GET /health` - Health check endpoint (returns `{"status": "healthy"}`)

## Architecture

- **Replicas**: 3 pods for high availability
- **Service Type**: LoadBalancer (provides external IP)
- **Resource Limits**: 256Mi memory, 200m CPU per pod
- **Health Checks**: Liveness and readiness probes on `/health`

## Cost Considerations

Running a GKE cluster incurs costs. Remember to delete the cluster when done testing:

```bash
gcloud container clusters delete test-cluster --zone=us-central1-a
```

## Troubleshooting

**Pods not starting:**
```bash
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

**Service has no external IP:**
```bash
# Wait a few minutes, then check again
kubectl get service k8s-test-app-service -w
```

**Image pull errors:**
```bash
# Ensure the image exists in GCR
gcloud container images list
```
# k8-tester
