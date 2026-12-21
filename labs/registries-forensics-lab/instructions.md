# Lab: Registry Policy, Remote Inspection & Image Forensics

## Outcomes
- Block untrusted registries in `~/.config/containers/registries.conf`.
- Inspect remote image tags and raw OCI manifests without pulling (`podman search --list-tags` and `skopeo inspect --raw`).
- Contrast `podman export`/`import` (single flattened layer) vs `podman commit` vs `podman save`/`load`.

## Instructions
`do188 start registries-forensics-lab` pushed `registry.ocp4.example.com:8443/catalog/sensor:1.0` and `:2.0-rc1` (authenticated as `developer:developer`) and created two mystery local images: `localhost/forensic-a:1.0` and `localhost/forensic-b:1.0`.

1. Configure `/home/student/.config/containers/registries.conf` to block `untrusted-hub.example.io` (`blocked = true`) while keeping `registry.access.redhat.com` and `docker.io` in `unqualified-search-registries`.
2. Without pulling `catalog/sensor` into local `podman images`:
   - List its remote tags into `/home/student/DO188/labs/registries-forensics-lab/tags.txt` (`podman search --list-tags`).
   - Save the raw OCI manifest of `:2.0-rc1` into `/home/student/DO188/labs/registries-forensics-lab/manifest.json` (`skopeo inspect --raw`).
3. Inspect `localhost/forensic-a:1.0` and `localhost/forensic-b:1.0` (`podman history` / `podman image inspect --format '{{len .RootFS.Layers}}'`). Write `/home/student/DO188/labs/registries-forensics-lab/classification.env` with:
   - `EXPORT_IMPORT_IMAGE=<image>` (the single flattened-layer image)
   - `COMMIT_IMAGE=<image>` (the committed container image with commit message)

## Finish
```bash
cd ~ && do188 finish registries-forensics-lab
```
