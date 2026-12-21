## Solution
```bash
mkdir -p /home/student/.config/containers
cat > /home/student/.config/containers/registries.conf <<'EOF'
unqualified-search-registries = ["registry.access.redhat.com", "docker.io"]

[[registry]]
prefix = "untrusted-hub.example.io"
location = "untrusted-hub.example.com"
blocked = true
EOF

podman login -u developer -p developer registry.ocp4.example.com:8443
podman search --list-tags registry.ocp4.example.com:8443/catalog/sensor \
  > /home/student/DO188/labs/registries-forensics-lab/tags.txt
skopeo inspect --raw --creds developer:developer \
  docker://registry.ocp4.example.com:8443/catalog/sensor:2.0-rc1 \
  > /home/student/DO188/labs/registries-forensics-lab/manifest.json

cat > /home/student/DO188/labs/registries-forensics-lab/classification.env <<'EOF'
EXPORT_IMPORT_IMAGE=localhost/forensic-a:1.0
COMMIT_IMAGE=localhost/forensic-b:1.0
EOF
```
