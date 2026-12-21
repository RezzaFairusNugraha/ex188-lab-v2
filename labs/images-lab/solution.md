## Solution
```bash
cd /home/student/DO188/labs/images-lab
podman login -u developer -p developer registry.ocp4.example.com:8443
podman build -t registry.ocp4.example.com:8443/developer/images-lab .
podman push registry.ocp4.example.com:8443/developer/images-lab
podman tag registry.ocp4.example.com:8443/developer/images-lab:latest \
  registry.ocp4.example.com:8443/developer/images-lab:grue
podman push registry.ocp4.example.com:8443/developer/images-lab:grue
podman run -d --name images-lab -p 8080:8080 \
  registry.ocp4.example.com:8443/developer/images-lab:grue
curl -i http://localhost:8080
```
