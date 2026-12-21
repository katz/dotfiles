#!/usr/bin/env bash
set -Eeuo pipefail

if [ "${DOTFILES_DEBUG:-}" ]; then
    set -x
fi

# upstream には tag / release が無いため commit SHA で固定する。
# 更新は Renovate (github-digest) で追従する。
readonly SECURITY_AUDIT_REPO="cloudflare/security-audit-skill"
readonly SECURITY_AUDIT_COMMIT="ff8913ca900023b4b50b7d0db54fb9c321d7d29f"
# bash 3.2 (macOS) では function 内で `readonly ARR=(...)` と書くと配列がローカル扱いになり、
# bats の setup() から source した場合に teardown から参照できないため、代入後に readonly を付ける。
SECURITY_AUDIT_SKILL_DIRS=(
    "${HOME}/.config/opencode/skills"
    "${HOME}/.claude/skills"
)
readonly SECURITY_AUDIT_SKILL_DIRS

function install_security_audit() {
    local tmp_dir
    tmp_dir="$(mktemp -d)"
    (
        set -Eeuo pipefail
        # 呼び出し元 (source 元) の EXIT trap を壊さないよう subshell 内で後始末する
        trap 'rm -rf "${tmp_dir}"' EXIT

        local tarball="${tmp_dir}/security-audit.tar.gz"
        local extract_dir="${tmp_dir}/extract"
        mkdir -p "${extract_dir}"

        curl -fsSL \
            "https://github.com/${SECURITY_AUDIT_REPO}/archive/${SECURITY_AUDIT_COMMIT}.tar.gz" \
            -o "${tarball}"
        tar -xzf "${tarball}" -C "${extract_dir}"

        local src_dir
        src_dir="$(find "${extract_dir}" -type d -path '*/skills/security-audit' -print -quit)"
        if [ -z "${src_dir}" ]; then
            echo "skills/security-audit not found in ${SECURITY_AUDIT_REPO}@${SECURITY_AUDIT_COMMIT}" >&2
            exit 1
        fi

        # upstream は audit 中に内容が変わると版が混ざるため symlink を禁止している。
        # そのため実体をコピーして配置する。
        local skills_dir
        for skills_dir in "${SECURITY_AUDIT_SKILL_DIRS[@]}"; do
            mkdir -p "${skills_dir}"
            rm -rf "${skills_dir}/security-audit"
            cp -rL "${src_dir}" "${skills_dir}/security-audit"
        done
    )
}

function uninstall_security_audit() {
    local skills_dir
    for skills_dir in "${SECURITY_AUDIT_SKILL_DIRS[@]}"; do
        rm -rf "${skills_dir}/security-audit"
    done
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    install_security_audit
fi
