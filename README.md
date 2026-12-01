# ml-template

Repository template for Cubs ML projects.

## Template structure

This repo is a template for a Python project with ML-ops boilerplate in place. The new project can be installed with 
```bash
pip install -e .
``` 
for use in downstream projects. After creating a repo from this template, run **`./provision_repo.sh`** to rename the project and set up local development.

## Create a new project

1. On GitHub, use **Use this template** → **Create a new repository** and choose the new repository name.
2. Clone the new repository and check out the default branch.
3. Run **`./provision_repo.sh`** from the repository root (see **Use locally**).
4. Commit and push the provisioning changes.

## Use locally

Activate a Python 3.12+ environment, then from the repository root:

```bash
./provision_repo.sh
```

The script uses the repository name from the `origin` remote URL.

It replaces `ml-template` / `ml_template` with your repo name and renames `src/ml_template/`. It then asks whether to run `pip install -e .` and whether to install `requirements-dev.txt` (and pre-commit if you choose dev deps).