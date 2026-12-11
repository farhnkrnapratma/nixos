#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

# shellcheck disable=SC2016,SC2034 # check() evals its expressions, so they are single-quoted on purpose.

# Exercises scripts/envcrypt against a throwaway repository and GPG home, so it
# never touches the real secrets file or keyring.

set -Eeuo pipefail

script="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)/scripts/envcrypt"
work="$(mktemp -d)"
trap 'gpgconf --homedir "${work}/gnupg" --kill all 2> /dev/null || true; rm -rf -- "${work}"' EXIT

export GNUPGHOME="${work}/gnupg"
mkdir -m 700 "${GNUPGHOME}"
gpg --batch --quiet --passphrase '' --quick-gen-key 'envcrypt test <test@example.invalid>' ed25519 cert never 2> /dev/null
fpr="$(gpg --batch --with-colons --list-keys test@example.invalid | awk -F: '$1 == "fpr" { print $10; exit }')"
gpg --batch --quiet --passphrase '' --quick-add-key "${fpr}" cv25519 encr never 2> /dev/null
export ENVCRYPT_RECIPIENT="${fpr}"

repo="${work}/repo"
mkdir -p "${repo}/scripts" "${repo}/secrets"
chmod 700 "${repo}/secrets"
cp -- "${script}" "${repo}/scripts/envcrypt"
target="${repo}/secrets/env.toml"
plain='[users.test]
desc = "Test"
'

failures=0
pass() { printf 'ok   %s\n' "$1"; }
fail()
{
  printf 'FAIL %s\n' "$1"
  failures=$((failures + 1))
}
check() { if eval "$2"; then pass "$1"; else fail "$1"; fi; }
envcrypt() { bash "${repo}/scripts/envcrypt" "$@" < /dev/null; }
encrypted() { gpg --batch --list-only --list-packets -- "${target}" > /dev/null 2>&1; }

printf '%s' "${plain}" > "${work}/expected"
cp -- "${work}/expected" "${target}"

check "status reports plaintext" '[[ $(envcrypt --status) == "secrets/env.toml: plaintext" ]]'

out="$(envcrypt --encrypt)"
check "encrypt succeeds" 'encrypted && [[ ${out} == *"now encrypted"* ]]'
check "status reports encrypted" '[[ $(envcrypt --status) == "secrets/env.toml: encrypted"* ]]'

before="$(sha256sum < "${target}")"
out="$(envcrypt --encrypt)"
check "encrypt is a no-op on ciphertext" '[[ ${out} == *"already encrypted"* && $(sha256sum < "${target}") == "${before}" ]]'

out="$(envcrypt --decrypt)"
check "decrypt restores the plaintext" 'cmp -s "${target}" "${work}/expected" && [[ ${out} == *"now plaintext."* ]]'

out="$(envcrypt --decrypt)"
check "decrypt is a no-op on plaintext" '[[ ${out} == *"already plaintext"* ]]'

gpg --batch --yes --recipient "${fpr}" --output "${target}.1" --encrypt -- "${target}"
gpg --batch --yes --recipient "${fpr}" --output "${target}" --encrypt -- "${target}.1"
rm -f -- "${target}.1"
out="$(envcrypt --decrypt)"
check "decrypt peels a double encryption" 'cmp -s "${target}" "${work}/expected" && [[ ${out} == *"2 encryption layers removed"* ]]'

check "no temporary files are left" '[[ -z $(find "${repo}/secrets" -name "env.toml.*") ]]'

: > "${target}"
check "encrypt refuses an empty file" '! envcrypt --encrypt > /dev/null 2>&1'
cp -- "${work}/expected" "${target}"

check "encrypt fails for an unknown recipient" '! ENVCRYPT_RECIPIENT=0000000000000000000000000000000000000000 envcrypt --encrypt > /dev/null 2>&1 && ! encrypted'

mv -- "${target}" "${target}.real"
ln -s env.toml.real "${target}"
check "a symlinked target is refused" '! envcrypt --status > /dev/null 2>&1'
rm -f -- "${target}"
mv -- "${target}.real" "${target}"

chmod 777 "${repo}/secrets"
check "a group/world-writable secrets dir is refused" '! envcrypt --status > /dev/null 2>&1'
chmod 700 "${repo}/secrets"

set +e
envcrypt --bogus > /dev/null 2>&1
status=$?
envcrypt > /dev/null 2>&1
status_none=$?
set -e
check "usage errors exit with 2" '[[ ${status} -eq 2 && ${status_none} -eq 2 ]]'

if ((failures > 0)); then
  printf '%d check(s) failed\n' "${failures}"
  exit 1
fi
printf 'all envcrypt checks passed\n'
