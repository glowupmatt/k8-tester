# GKE Deployment Guide

Quick reference for deploying to Google Kubernetes Engine.

## Project Configuration

- **Project ID**: `content-automation-478122`
- **Cluster Name**: `test-cluster`
- **Zone**: `us-central1-a`
- **Nodes**: 3 x e2-medium
- **Image**: `gcr.io/content-automation-478122/k8s-test-app:latest`

## Quick Start

### Deploy to GKE
```bash
./deploy-gke.sh
```

This single command does everything:
1. ✅ Configures GCP project
2. ✅ Enables required APIs
3. ✅ Builds Docker image
4. ✅ Pushes to Google Container Registry
5. ✅ Creates GKE cluster
6. ✅ Deploys application
7. ✅ Shows external IP

**Time**: ~5-7 minutes for first deployment

### Cleanup Resources
```bash
./cleanup-gke.sh
```

This will:
- ❌ Delete Kubernetes deployment and service
- ❌ Delete GKE cluster
- ❌ Optionally delete container images

**Important**: Always cleanup when done to avoid charges!

## What You'll Get

After deployment, you'll see:

```
╔═══════════════════════════════════════════════════════════════╗
║              🎉 Deployment Successful! 🎉                     ║
╠═══════════════════════════════════════════════════════════════╣
║  Your application is now running on GKE!                     ║
║                                                               ║
║  Web UI:    http://34.XX.XX.XX                                ║
║  API:       http://34.XX.XX.XX/api                            ║
║  Health:    http://34.XX.XX.XX/health                         ║
╚═══════════════════════════════════════════════════════════════╝
```

## Useful Commands

### View Application
```bash
# Get external IP
kubectl get service k8s-test-app-service

# View in browser
open http://$(kubectl get service k8s-test-app-service -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
```

### Monitor Application
```bash
# View logs from all pods
kubectl logs -l app=k8s-test-app

# Follow logs in real-time
kubectl logs -l app=k8s-test-app -f

# Get pod status
kubectl get pods -l app=k8s-test-app

# Describe deployment
kubectl describe deployment k8s-test-app
```

### Scale Application
```bash
# Scale to 5 replicas
kubectl scale deployment k8s-test-app --replicas=5

# Watch scaling in action
kubectl get pods -w
```

### Update Application
```bash
# Build new version
docker build -t gcr.io/content-automation-478122/k8s-test-app:v2 .

# Push to GCR
docker push gcr.io/content-automation-478122/k8s-test-app:v2

# Update deployment
kubectl set image deployment/k8s-test-app k8s-test-app=gcr.io/content-automation-478122/k8s-test-app:v2

# Watch rollout
kubectl rollout status deployment/k8s-test-app
```

### Rollback
```bash
# View rollout history
kubectl rollout history deployment/k8s-test-app

# Rollback to previous version
kubectl rollout undo deployment/k8s-test-app

# Rollback to specific revision
kubectl rollout undo deployment/k8s-test-app --to-revision=1
```

## Cost Considerations

Running a 3-node e2-medium cluster in us-central1-a costs approximately:
- **~$73/month** if running 24/7
- **~$2.40/day** for continuous operation

**Tip**: Use [cleanup-gke.sh](cleanup-gke.sh) to delete resources when not in use!

## Troubleshooting

### Pods not starting
```bash
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

### External IP stuck on `<pending>`
Wait 2-3 minutes for LoadBalancer provisioning:
```bash
kubectl get service k8s-test-app-service -w
```

### Image pull errors
```bash
# Verify image exists
gcloud container images list --repository=gcr.io/content-automation-478122

# Check image details
gcloud container images describe gcr.io/content-automation-478122/k8s-test-app:latest
```

### Cluster access issues
```bash
# Get credentials again
gcloud container clusters get-credentials test-cluster --zone=us-central1-a

# Verify context
kubectl config current-context
```

## Files

- **[deploy-gke.sh](deploy-gke.sh)** - Automated deployment script
- **[cleanup-gke.sh](cleanup-gke.sh)** - Cleanup script
- **[k8s/deployment.yaml](k8s/deployment.yaml)** - Kubernetes deployment manifest
- **[k8s/service.yaml](k8s/service.yaml)** - LoadBalancer service configuration
- **[Dockerfile](Dockerfile)** - Production Docker image

## Next Steps

1. Run `./deploy-gke.sh` to deploy
2. Test your application at the external IP
3. Make changes and redeploy as needed
4. Run `./cleanup-gke.sh` when done

For local development, see [README.md](README.md#local-kubernetes-development-with-tilt) for Tilt setup.
