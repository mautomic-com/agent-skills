#!/usr/bin/env bash
# Validate the skills: frontmatter, JSON manifests, shell syntax. CI runs the same script.

set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
EXIT_CODE=0
fail() {
    echo "FAIL: $1"
    EXIT_CODE=1
}

for skill in skills/*/; do
    dir="$(basename "${skill}")"
    file="${skill}SKILL.md"
    [[ -f "${file}" ]] || { fail "${skill} has no SKILL.md"; continue; }
    [[ "$(head -1 "${file}")" == "---" ]] || fail "${file}: must start with a --- frontmatter block"
    frontmatter="$(awk 'NR==1 && /^---$/ {in_fm=1; next} in_fm && /^---$/ {exit} in_fm {print}' "${file}")"
    name="$(printf '%s\n' "${frontmatter}" | sed -n 's/^name: *//p')"
    description="$(printf '%s\n' "${frontmatter}" | sed -n 's/^description: *//p')"
    [[ "${name}" == "${dir}" ]] || fail "${file}: name '${name}' must equal the folder name '${dir}'"
    [[ "${name}" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || fail "${file}: name must be lowercase letters, digits and hyphens"
    [[ -n "${description}" ]] || fail "${file}: description is missing"
    [[ ${#description} -le 1024 ]] || fail "${file}: description is longer than 1024 characters"
    lines="$(wc -l < "${file}")"
    [[ ${lines} -le 250 ]] || fail "${file}: ${lines} lines; move detail into references/"
    # Relative links in SKILL.md must point to existing files.
    for link in $(grep -oE '\]\([^)#]+\)' "${file}" | sed -E 's/^\]\((.*)\)$/\1/' | grep -v '^https\?:'); do
        [[ -e "${skill}${link}" ]] || fail "${file}: broken link ${link}"
    done
done

for json in .claude-plugin/*.json; do
    python3 -m json.tool "${json}" > /dev/null || fail "${json}: invalid JSON"
done

for script in install.sh check.sh $(find skills -name '*.sh'); do
    bash -n "${script}" || fail "${script}: shell syntax error"
done

if [[ ${EXIT_CODE} -eq 0 ]]; then
    echo "All checks passed"
fi
exit ${EXIT_CODE}
