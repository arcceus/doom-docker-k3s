```docker
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install components
RUN apt-get update && apt-get install -y \
    tigervnc-standalone-server \
    tigervnc-common \
    xfce4 \
    xfce4-terminal \
    chocolate-doom \
    freedoom \
    novnc \
    python3-websockify \
    && rm -rf /var/lib/apt/lists/*

# VNC setup
RUN mkdir -p /root/.vnc && \
    echo "doom123" | vncpasswd -f > /root/.vnc/passwd && \
    chmod 600 /root/.vnc/passwd && \
    echo "geometry=1280x720" >> /root/.vnc/config && \
    echo "depth=24" >> /root/.vnc/config

# Add /usr/games to PATH and launch
RUN echo '#!/bin/bash\n\
export PATH=$PATH:/usr/games\n\
vncserver :0 -geometry 1280x720 -depth 24 -localhost no\n\
sleep 3\n\
websockify --web=/usr/share/novnc 6080 localhost:5900 &\n\
sleep 2\n\
export DISPLAY=:0\n\
freedoom2 &\n\
tail -f /dev/null' > /start.sh && chmod +x /start.sh

EXPOSE 5900 6080

CMD ["/start.sh"]
```

```bash
docker build -t doom-vnc .
```

```bash
docker run -d -p 6080:6080 -p 5900:5900 --name doom doom-vnc
```

```bash
curl -sfL https://get.k3s.io | sh -
```

```bash
docker save doom-vnc:latest -o doom-vnc.tar
```

```bash
sudo k3s ctr images import doom-vnc.tar
```

```bash
sudo k3s kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/v0.14.8/config/manifests/metallb-native.yaml
```

```bash
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
```

```bash
echo 'export KUBECONFIG=/etc/rancher/k3s/k3s.yaml' >> ~/.bashrc
```

```bash
sudo k3s kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/v0.14.8/config/manifests/metallb-native.yaml
```

```bash
sudo k3s kubectl wait --namespace metallb-system \
  --for=condition=ready pod \
  --selector=app=metallb \
  --timeout=90s
```

```bash
sudo k3s kubectl get pods -n metallb-system
```

```bash
echo 'alias k="sudo k3s kubectl"' >> ~/.bashrc
source ~/.bashrc
```

```bash
ip addr show | grep "inet " | grep -v 127.0.0.1
```

```yaml
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata:
  name: first-pool
  namespace: metallb-system
spec:
  addresses:
  - 10.235.221.240-10.235.221.250
---
apiVersion: metallb.io/v1beta1
kind: L2Advertisement
metadata:
  name: example
  namespace: metallb-system

```


```bash
sudo k3s kubectl apply -f metallb-config.yaml
```

```bash
apiVersion: apps/v1
kind: Deployment
metadata:
  name: doom-vnc
  labels:
    app: doom
spec:
  replicas: 5
  selector:
    matchLabels:
      app: doom
  template:
    metadata:
      labels:
        app: doom
    spec:
      containers:
      - name: doom
        image: doom-vnc:latest
        imagePullPolicy: Never
        ports:
        - containerPort: 6080
          name: http
        - containerPort: 5900
          name: vnc
---
apiVersion: v1
kind: Service
metadata:
  name: doom-loadbalancer
spec:
  type: LoadBalancer
  selector:
    app: doom
  ports:
  - name: http
    port: 80
    targetPort: 6080
    protocol: TCP

```


```bash
sudo k3s kubectl apply -f doom-k8s.yaml
```

```bash
sudo k3s kubectl get deployments -w
```

```bash
sudo k3s kubectl get svc doom-loadbalancer
```