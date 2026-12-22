#!/usr/bin/env bash
# Regenerate the Dart client package (mobile/packages/crm_api) from contracts/openapi.yaml.
# Pinned tool: OpenAPI Generator 7.28.0 (Apache-2.0). Needs Java 25+ and network.
# After generation, build_runner must rebuild the built_value serializers (done below).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
GEN_VERSION="7.28.0"
GEN_JAR="${TMPDIR:-/tmp}/openapi-generator-cli-${GEN_VERSION}.jar"
GEN_URL="https://repo1.maven.org/maven2/org/openapitools/openapi-generator-cli/${GEN_VERSION}/openapi-generator-cli-${GEN_VERSION}.jar"
PKG_DIR="${REPO_ROOT}/mobile/packages/crm_api"

if [ ! -s "${GEN_JAR}" ]; then
  echo "Downloading OpenAPI Generator ${GEN_VERSION}..."
  # Write to a .part file first so a failed download is never cached as the jar.
  if ! curl -fsSL -o "${GEN_JAR}.part" "${GEN_URL}"; then
    rm -f "${GEN_JAR}.part"
    echo "FAIL: could not download OpenAPI Generator ${GEN_VERSION} from ${GEN_URL}" >&2
    exit 1
  fi
  mv "${GEN_JAR}.part" "${GEN_JAR}"
fi

java -jar "${GEN_JAR}" generate \
  -i "${REPO_ROOT}/contracts/openapi.yaml" \
  -g dart-dio \
  -o "${PKG_DIR}" \
  --additional-properties=pubName=crm_api,pubVersion=0.1.0 \
  --global-property apiDocs=false,modelDocs=false,apiTests=false,modelTests=false

# Keep pinned dependency versions after regeneration (the generator writes ranges).
cat > "${PKG_DIR}/pubspec.yaml" <<'YAML'
name: crm_api
version: 0.1.0
description: Generated Dart client for the CRM OpenAPI contract (contracts/openapi.yaml). Do not edit by hand; regenerate with mobile/tool/generate_api.sh.
publish_to: none

environment:
  sdk: '>=3.14.0 <4.0.0'

dependencies:
  dio: 5.11.1
  one_of: 1.5.0
  one_of_serializer: 1.5.0
  built_value: 8.13.1
  built_collection: 5.1.1

dev_dependencies:
  built_value_generator: 8.13.0
  build_runner: 2.16.2+1
YAML

cd "${PKG_DIR}"
dart pub get
dart run build_runner build --delete-conflicting-outputs
echo "Dart client regenerated in ${PKG_DIR}"
