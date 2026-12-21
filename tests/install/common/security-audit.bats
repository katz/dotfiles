#!/usr/bin/env bats

readonly SCRIPT_PATH="./install/common/security-audit.sh"

function setup() {
    source "${SCRIPT_PATH}"
}

function teardown() {
    uninstall_security_audit
}

@test "[common] security-audit script exists" {
    [ -f "${SCRIPT_PATH}" ]
}

@test "[common] security-audit skill is installed to opencode and claude skills" {
    DOTFILES_DEBUG=1 bash "${SCRIPT_PATH}"

    for skills_dir in "${HOME}/.config/opencode/skills" "${HOME}/.claude/skills"; do
        [ -f "${skills_dir}/security-audit/SKILL.md" ]
        [ -f "${skills_dir}/security-audit/advise.cjs" ]
        [ -f "${skills_dir}/security-audit/safe-git.cjs" ]
        [ ! -L "${skills_dir}/security-audit" ]
    done
}

@test "[common] security-audit install is idempotent" {
    DOTFILES_DEBUG=1 bash "${SCRIPT_PATH}"
    DOTFILES_DEBUG=1 bash "${SCRIPT_PATH}"

    for skills_dir in "${HOME}/.config/opencode/skills" "${HOME}/.claude/skills"; do
        [ -f "${skills_dir}/security-audit/SKILL.md" ]
        [ ! -L "${skills_dir}/security-audit" ]
    done
}

@test "[common] security-audit is removed from both skills dirs on uninstall" {
    DOTFILES_DEBUG=1 bash "${SCRIPT_PATH}"
    uninstall_security_audit

    [ ! -e "${HOME}/.config/opencode/skills/security-audit" ]
    [ ! -e "${HOME}/.claude/skills/security-audit" ]
}
