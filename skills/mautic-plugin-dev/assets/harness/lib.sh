# Shared helpers for the harness scripts. Source it, don't run it.
#
# Template from the mautic-plugin-dev skill (mautomic-com/agent-skills): copy harness/ into the plugin repository.
#
# The plugin must sit physically at <mautic>/plugins/<Name>Bundle: Mautic autoloads
# MauticPlugin\<Name>Bundle from there, so tests and PHPStan always see that checkout.
# Set MAUTIC_ROOT when the Mautic installation is somewhere else.

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
PLUGIN_NAME="$(basename "$(ls "${PLUGIN_DIR}"/*Bundle.php 2>/dev/null | head -1)" .php)"
if [[ -z "${PLUGIN_NAME}" ]]; then
    echo "ERROR: no *Bundle.php in ${PLUGIN_DIR}: harness/ must be a folder of the plugin repository." >&2
    exit 1
fi
PLUGIN_REL="plugins/${PLUGIN_NAME}"
MAUTIC_ROOT="${MAUTIC_ROOT:-$(cd "${PLUGIN_DIR}/../.." && pwd -P)}"

require_mautic() {
    if [[ ! -f "${MAUTIC_ROOT}/bin/console" ]]; then
        echo "ERROR: no Mautic installation at ${MAUTIC_ROOT} (bin/console not found)." >&2
        echo "Run this script from the checkout at <mautic>/${PLUGIN_REL}, or set MAUTIC_ROOT." >&2
        exit 1
    fi
    local loaded
    loaded="$(cd "${MAUTIC_ROOT}/${PLUGIN_REL}" 2>/dev/null && pwd -P || true)"
    if [[ "${loaded}" != "${PLUGIN_DIR}" ]]; then
        echo "ERROR: Mautic loads the plugin from ${MAUTIC_ROOT}/${PLUGIN_REL}, not from ${PLUGIN_DIR}." >&2
        echo "Run the checks in that checkout (a git worktree elsewhere would test the other copy)." >&2
        exit 1
    fi
}

# Run a shell command in the Mautic root: inside the DDEV web container when DDEV is available,
# directly otherwise (CI, a container, a plain PHP setup).
mautic_exec() {
    if [[ -z "${IS_DDEV_PROJECT:-}" ]] && command -v ddev >/dev/null 2>&1; then
        (cd "${MAUTIC_ROOT}" && ddev exec "$1")
    else
        (cd "${MAUTIC_ROOT}" && bash -c "$1")
    fi
}

# PHPStan reads Mautic's compiled test container.
ensure_test_container() {
    if [[ ! -f "${MAUTIC_ROOT}/var/cache/test/AppKernelTestDebugContainer.xml" ]]; then
        echo "Building the test container for PHPStan..."
        mautic_exec "APP_ENV=test APP_DEBUG=1 php bin/console cache:warmup --env=test > /dev/null"
    fi
}
