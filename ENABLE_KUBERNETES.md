# Enable Kubernetes in Docker Desktop

Kubernetes is not currently enabled. Follow these steps to enable it:

## Steps to Enable Kubernetes

### 1. Open Docker Desktop
- Look for the Docker icon in your Windows system tray (bottom right)
- Right-click on the Docker icon
- Click "Docker Desktop"

### 2. Access Settings
- Click the gear/settings icon (⚙️) in the top right corner
- Or go to Settings from the menu

### 3. Enable Kubernetes
- In the left sidebar, click on **"Kubernetes"**
- Check the box that says **"Enable Kubernetes"**
- Click **"Apply & Restart"**

### 4. Wait for Kubernetes to Start
- Docker Desktop will download Kubernetes components (first time only)
- This may take 5-10 minutes depending on your internet connection
- Wait for the status indicator to turn green
- You'll see "Kubernetes is running" at the bottom left

### 5. Verify Kubernetes is Running
After it starts, run this command:
```powershell
kubectl cluster-info
```

You should see:
```
Kubernetes control plane is running at https://kubernetes.docker.internal:6443
CoreDNS is running at https://kubernetes.docker.internal:6443/api/v1/namespaces/kube-system/services/kube-dns:dns/proxy
```

### 6. Check Nodes
```powershell
kubectl get nodes
```

You should see:
```
NAME             STATUS   ROLES           AGE   VERSION
docker-desktop   Ready    control-plane   ...   v1.x.x
```

## Alternative: Use Minikube

If Docker Desktop Kubernetes doesn't work, you can use Minikube instead:

### Install Minikube
```powershell
# Using Chocolatey
choco install minikube

# Or download from: https://minikube.sigs.k8s.io/docs/start/
```

### Start Minikube
```powershell
minikube start
```

### Configure kubectl
```powershell
minikube kubectl -- get nodes
```

## Troubleshooting

### Kubernetes won't enable
1. Ensure Docker Desktop is updated to the latest version
2. Restart Docker Desktop completely
3. Check Windows virtualization is enabled (Hyper-V or WSL2)

### Kubernetes is stuck
1. Disable Kubernetes
2. Click "Reset Kubernetes Cluster" (this will delete all Kubernetes data)
3. Re-enable Kubernetes

### Still having issues?
1. Check Docker Desktop logs: Settings → Troubleshoot → View logs
2. Ensure you have enough resources allocated:
   - Settings → Resources → Advanced
   - Recommended: 4 CPUs, 8GB RAM

## After Enabling Kubernetes

Once Kubernetes is running, return to the main terminal and run:

```powershell
kubectl cluster-info
kubectl get nodes
```

Then we can continue with the deployment! 🚀
