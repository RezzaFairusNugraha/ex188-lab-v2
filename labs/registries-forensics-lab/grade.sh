#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "registries-forensics-lab"
WORK="$(do188_labs_dir)/registries-forensics-lab"

assert_file_exists "$(student_home)/.config/containers/registries.conf" "User registries.conf exists"
check_cmd "untrusted-hub.example.io is blocked" "pulling from untrusted-hub.example.io was not blocked" \
    bash -c "podman pull untrusted-hub.example.io/bad/app:1.0 2>&1 | grep -qi 'blocked'"
assert_file_contains "${WORK}/tags.txt" "2\.0-rc1" "tags.txt lists 2.0-rc1"
assert_file_contains "${WORK}/manifest.json" '"schemaVersion": *2' "manifest.json holds valid v2 manifest"
check_cmd "catalog/sensor was NOT pulled locally" "catalog/sensor found in local podman images" \
    bash -c "! podman images --format '{{.Repository}}' | grep -q 'catalog/sensor'"
assert_file_contains "${WORK}/classification.env" "^EXPORT_IMPORT_IMAGE=localhost/forensic-a:1\.0$" \
    "Identified forensic-a:1.0 as export/import"
assert_file_contains "${WORK}/classification.env" "^COMMIT_IMAGE=localhost/forensic-b:1\.0$" \
    "Identified forensic-b:1.0 as podman commit"

grade_finish
