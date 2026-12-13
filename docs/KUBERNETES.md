# Kubernetes Deployment Instructions

## Smarter Helm Chart

Deploy Smarter API and web console to Kubernetes using the public Helm chart, available at [ghcr.io/smarter-sh/charts/smarter](https://ghcr.io/smarter-sh/charts/smarter) or [Artifact Hub](https://artifacthub.io/packages/helm/project-smarter/smarter).

### Quick Install

```console
helm upgrade --install --force smarter oci://ghcr.io/smarter-sh/charts/smarter \
  --version <chart version> \
  --timeout 900s \
  --create-namespace \
  --namespace smarter \
  --values values.yaml
```

The chart versions are listed on [Artifact Hub](https://artifacthub.io/packages/helm/project-smarter/smarter). The `bootstrapSecrets` values, below, need v1.0.0 or later.

See [values.yaml](https://github.com/smarter-sh/smarter/blob/main/helm/charts/smarter/values.yaml) for all available configuration options.

**IMPORTANT: Do not commit secrets, passwords, api keys and other sensitive data to GitHub.**

### Configuration

See the [chart values.yaml](./helm/charts/smarter/values.yaml) for all available parameters, or view the [chart README](./helm/charts/smarter/README.md) for detailed configuration examples.

Add your LLM providers' API keys to your `values.yaml`, under `bootstrapSecrets`, not `env`. The chart's init job stores each one as a Smarter Secret of that name. Only `openai_api_key`, the default LLM provider's, is recommended for every platform:

```yaml
bootstrapSecrets:
  openai_api_key: "YOUR-OPENAI-API-KEY"
  google_maps_api_key: "YOUR-GOOGLE-MAPS-API-KEY"
  gemini_api_key: "YOUR-GEMINI-API-KEY"
  llama_api_key: "YOUR-LLAMA-API-KEY"
```

A production deployment needs more values than these, such as an encryption key. See the [Production Deployment guide](https://docs.smarter.sh/smarter-platform/installation/production-deployment.html).
