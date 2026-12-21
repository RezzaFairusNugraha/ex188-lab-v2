## Level 1 — Nudge
Use `podman login -u developer -p developer registry.ocp4.example.com:8443` first, then `podman search --list-tags` and `skopeo inspect --raw docker://...`.

## Level 2 — Approach
Block `untrusted-hub.example.io` in `~/.config/containers/registries.conf`, query tags + raw manifest remotely, and compare `podman history` + layer count (`1` = export/import).

## Level 3 — Key Commands
```bash
mkdir -p ~/.config/containers
cat > ~/.config/containers/registries.conf <<'EOF'
unqualified-search-registries = ["registry.access.redhat.com", "docker.io"]

[[registry]]
prefix = "untrusted-hub.example.io"
location = "untrusted-hub.example.io"
blocked = true
EOF

podman login -u developer -p developer registry.ocp4.example.com:8443
podman search --list-tags registry.ocp4.example.com:8443/catalog/sensor > ~/DO188/labs/registries-forensics-lab/tags.txt
skopeo inspect --raw --creds developer:developer docker://registry.ocp4.example.com:8443/catalog/sensor:2.0-rc1 > ~/DO188/labs/registries-forensics-lab/manifest.json

cat > ~/DO188/labs/registries-forensics-lab/classification.env <<'EOF'
EXPORT_IMPORT_IMAGE=localhost/forensic-a:1.0
COMMIT_IMAGE=localhost/forensic-b:1.0
EOF
```
