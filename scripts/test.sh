#!/usr/bin/env bash
# Fills in each template with sample values and checks the result. Needs git, node, helm, yq and actionlint.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
template=templates/nodejs-service
cp -R "$template/service" "$template/gitops" "$template/delivery" "$template/registry" "$work"
cp templates/add-environment/delivery/* "$work/delivery"
cp -R templates/new-project/gitops "$work/project"

# shortcut: replaces plain values and keeps the content of every if block, use the portal's own renderer when a template needs more
find "$work" -type f -exec perl -pi -e '
  BEGIN { %v = (name => "sample-orders", project => "sample", address => "sample-shop", title => "Sample", description => "Takes orders", registry => "registry.example.com/platform", domain => "example.com", tag => "main-0123456", subject => "repo:org\@1/sample-orders\@2") }
  $_ = "" if /^\{%.*%\}$/;
  s/\$\{\{ values\.(\w+) \}\}/$v{$1} \/\/ die "unknown value $1"/ge;
' {} +
# shellcheck disable=SC2016 # literal text
if grep -rn '\${{ values\|{%' "$work"; then echo "Unrendered template code" >&2; exit 1; fi

echo "Service"
yq -e 'select(.kind == "Component") | .metadata.name == "sample-orders" and .spec.owner == "sample-team"' "$work/service/catalog-info.yaml" >/dev/null
[[ "$(yq -r 'select(.kind == "API") | .metadata.name' "$work/service/catalog-info.yaml")" == "$(yq -r 'select(.kind == "Component") | .spec.providesApis[0]' "$work/service/catalog-info.yaml")" ]]
(cd "$work/service" && npm ci --silent && npm test)
actionlint "$work/service/.github/workflows/ci.yml"

echo "Deployment"
release=$(yq -r .chartRelease "$work/gitops/config.yaml")
git clone -q --depth 1 --branch "$release" https://github.com/atkaridarshan-org/helm-charts.git "$work/charts" 2>/dev/null
helm template sample-orders "$work/charts/charts/service" -f "$work/gitops/values.yaml" | grep -E 'image:|backstage.io/kubernetes-id|sample-shop-dev' | sort -u

echo "Image registry and Kargo"
yq -e '.repo == "repo:org@1/sample-orders@2"' "$work/registry/image.yaml"
for env in dev staging prod; do
  stage=$(yq -r 'select(.kind == "Stage") | .metadata.namespace + "/" + .metadata.name' "$work/delivery/$env.yaml")
  [[ "$stage" == "sample/sample-orders-$env" ]] || { echo "Wrong stage in $env.yaml: $stage" >&2; exit 1; }
done

echo "Project"
# Nothing may land outside the project's own names, or it would change another project
for file in "$work"/project/*/project.yaml "$work"/project/platform/*/project.yaml; do
  names=$(yq -r 'select(.kind | test("Namespace|Project$|ProjectConfig")) | .metadata.name' "$file" | grep -vx -e --- | sort -u)
  # without names, the empty line does not match either
  if grep -qvE '^sample-orders(-(dev|staging|prod))?$' <<<"$names"; then echo "Wrong names in $file: $names" >&2; exit 1; fi
done
for env in dev staging prod; do
  yq -e "select(.kind == \"NetworkPolicy\" and .metadata.namespace == \"sample-orders-$env\" and .metadata.name == \"web-from-load-balancer\") | .kind" "$work/project/platform/namespaces/project.yaml"
done

echo "Every template is listed in templates/all.yaml"
for file in templates/*/template.yaml; do
  yq -e '.kind == "Template"' "$file" >/dev/null
  yq -e ".spec.targets[] | select(. == \"./${file#templates/}\")" templates/all.yaml
done

# CI builds the image from the same rendered copy
if [[ "${1:-}" == --image ]]; then docker build -q --build-arg APP_VERSION=0.0.0-test -t template-test "$work/service"; fi
