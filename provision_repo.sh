#!/usr/bin/env bash
#
# Provision a repository created from ml-template: rename placeholders, then set up local dev.
#

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${repo_root}"

prompt_yes_no() {
  local prompt="$1"
  local default="${2:-n}"
  local suffix="[y/N]"
  if [[ "${default}" == "y" ]]; then
    suffix="[Y/n]"
  fi

  while true; do
    read -r -p "${prompt} ${suffix} " reply
    reply="${reply:-${default}}"
    case "$(printf '%s' "${reply}" | tr '[:upper:]' '[:lower:]')" in
      y | yes) return 0 ;;
      n | no) return 1 ;;
      *) echo "Please answer yes or no." ;;
    esac
  done
}

sed_inplace() {
  local expr="$1"
  local file="$2"
  if sed --version 2>/dev/null | grep -q GNU; then
    sed -i "${expr}" "${file}"
  else
    sed -i '' "${expr}" "${file}"
  fi
}

detect_repo_name() {
  local origin=""
  if ! origin="$(git remote get-url origin 2>/dev/null)"; then
    echo "No git remote named origin. Clone the new repository from GitHub and try again."
    exit 1
  fi
  basename "${origin%.git}" | sed -E 's#.*/##'
}

already_provisioned() {
  ! grep -rq --exclude-dir=.git -e 'ml-template' -e 'ml_template' .
}

provision_names() {
  local repo_name="$1"
  local pkg_name="${repo_name//-/_}"

  if [[ "${repo_name}" == "ml-template" ]]; then
    echo "Origin points at ml-template. Clone the repository you created from the template and run this script there."
    exit 1
  fi

  if already_provisioned; then
    echo "No ml-template / ml_template placeholders found; skipping rename."
    return 0
  fi

  echo "Provisioning as repo=${repo_name} package=${pkg_name}..."

  if [[ -d src/ml_template ]]; then
    git mv src/ml_template "src/${pkg_name}"
  fi

  local file
  while IFS= read -r file; do
    sed_inplace "s/ml-template/${repo_name}/g" "${file}"
    sed_inplace "s/ml_template/${pkg_name}/g" "${file}"
  done < <(grep -rIl --exclude-dir=.git -e 'ml-template' -e 'ml_template' . || true)

  echo "Rename complete. Review changes and commit before pushing."
}

setup_dev() {
  if prompt_yes_no "Install this package in editable mode (pip install -e .)?" "y"; then
    python -m pip install -e .
  else
    echo "Skipping editable install."
  fi

  if prompt_yes_no "Install development requirements (requirements-dev.txt)?" "y"; then
    python -m pip install -r requirements-dev.txt
    echo "Installing pre-commit hooks..."
    pre-commit install
  else
    echo "Skipping development requirements and pre-commit."
  fi
}

main() {
  local repo_name
  repo_name="$(detect_repo_name)"
  provision_names "${repo_name}"
  setup_dev
  echo "Done."
}

main