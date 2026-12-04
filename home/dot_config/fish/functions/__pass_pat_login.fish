function __pass_pat_login --description 'Log in pass-cli with the chezmoi token when needed (Touch ID)'
    pass-cli vault list >/dev/null 2>&1; and return 0
    set -l token (age -d -i ~/.config/age/pass-chezmoi.key ~/.config/age/pass-chezmoi-token.age); or return 1
    env PROTON_PASS_PERSONAL_ACCESS_TOKEN=$token pass-cli login >/dev/null
    and pass-cli vault list >/dev/null
end
