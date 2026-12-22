#!/usr/bin/env bash
# Link the skills in this repository into the personal skill folders of the AI tools you use.
# The links point back here, so "git pull" in this repository updates every tool at once.
#
# Usage:
#   ./install.sh                     # link into every known tool folder whose tool is installed
#   ./install.sh --target DIR        # link into DIR as well (repeatable), e.g. a tool not listed below
#   ./install.sh --uninstall         # remove the links this script made
#
# Known folders (they change between tool versions: check your tool's documentation):
#   ~/.claude/skills    Claude Code              (when ~/.claude exists)
#   ~/.agents/skills    Codex and other tools that read the neutral .agents folder (when ~/.codex or ~/.agents exists)
#   ~/.codex/skills     older Codex versions     (when ~/.codex exists)
#   ~/.copilot/skills   GitHub Copilot           (when ~/.copilot exists)

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
UNINSTALL=0
TARGETS=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        --target) TARGETS+=("$2"); shift 2 ;;
        --uninstall) UNINSTALL=1; shift ;;
        -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
        *) echo "Unknown option: $1" >&2; exit 1 ;;
    esac
done

[[ -d "${HOME}/.claude" ]] && TARGETS+=("${HOME}/.claude/skills")
if [[ -d "${HOME}/.codex" || -d "${HOME}/.agents" ]]; then TARGETS+=("${HOME}/.agents/skills"); fi
[[ -d "${HOME}/.codex" ]] && TARGETS+=("${HOME}/.codex/skills")
[[ -d "${HOME}/.copilot" ]] && TARGETS+=("${HOME}/.copilot/skills")

if [[ ${#TARGETS[@]} -eq 0 ]]; then
    echo "No known AI tool folder found. Pass --target DIR with your tool's personal skills folder." >&2
    exit 1
fi

for target in "${TARGETS[@]}"; do
    for skill in "${REPO}"/skills/*/; do
        name="$(basename "${skill}")"
        link="${target}/${name}"
        if [[ ${UNINSTALL} -eq 1 ]]; then
            if [[ -L "${link}" && "$(readlink "${link}")" == "${skill%/}" ]]; then
                rm "${link}"
                echo "removed ${link}"
            fi
            continue
        fi
        mkdir -p "${target}"
        if [[ -L "${link}" ]]; then
            ln -sfn "${skill%/}" "${link}"
        elif [[ -e "${link}" ]]; then
            echo "skipped ${link}: a file or folder with that name already exists" >&2
            continue
        else
            ln -s "${skill%/}" "${link}"
        fi
        echo "linked  ${link} -> ${skill%/}"
    done
done
