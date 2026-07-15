# Deployment Guide

## Overview
This project contains a minimal Flask API, a Dockerfile, a GitHub Actions workflow, a Helm chart, and a local deployment script for Kubernetes.

## GitHub Actions workflow
The workflow in .github/workflows/deploy.yml performs the following steps:
1. Triggers on pushes to main and pull requests targeting main.
2. Installs Python dependencies and runs pytest.
3. Builds a Docker image and scans it with Trivy.
4. On pushes to main, logs into Docker Hub and pushes the image.
5. Deploys the release to Kubernetes with Helm using deploy.sh.
6. Attempts a smoke test against the deployed service.

## Prerequisites
Configure these secrets in GitHub:
- DOCKERHUB_USERNAME
- DOCKERHUB_TOKEN
- KUBECONFIG

## Manual deployment
Run the local script as follows:

```bash
chmod +x deploy.sh
./deploy.sh dev 1.0.0 myregistry/health-api
```

The script validates arguments, lints the Helm chart, deploys the release, and logs activity to logs/deploy.log.

## Troubleshooting
- Image push failures: verify Docker Hub credentials and repository permissions.
- Helm deployment errors: run `helm lint helm/backend` and inspect `logs/deploy.log`.
- Pod startup issues: inspect `kubectl describe pod -n default -l app=<release-name>`.

## Rollback
If deployment fails, the script automatically attempts a Helm rollback to the previous release.
