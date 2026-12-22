set -gx NVM_DIR "$HOME/.nvm"
if status is-interactive; and test -s "$NVM_DIR/nvm.sh"
    # nvm aliases can point to other aliases, e.g. default -> lts/* -> lts/<name> -> v1.2.3
    set -l default_version default
    for _hop in (seq 5)
        test -f "$NVM_DIR/alias/$default_version"; or break
        read default_version <"$NVM_DIR/alias/$default_version"
    end
    set -l default_root "$NVM_DIR/versions/node/v"(string replace -r '^v' '' -- "$default_version")
    if test -x "$default_root/bin/node"
        set -gx NVM_BIN "$default_root/bin"
        set -gx NVM_INC "$default_root/include/node"
        fish_add_path --path --prepend --move "$NVM_BIN"
    else
        bass source "$NVM_DIR/nvm.sh" --no-use ';' nvm use default >/dev/null 2>&1
    end
end
