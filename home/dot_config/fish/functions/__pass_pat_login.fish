function __pass_pat_login --description 'Logga in pass-cli med chezmoi-token vid behov'
    pass-cli info >/dev/null 2>&1; and return 0
    set -l token (security find-generic-password -s proton-pass-chezmoi -w); or return 1
    env PROTON_PASS_PERSONAL_ACCESS_TOKEN=$token pass-cli login >/dev/null
end
