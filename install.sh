#!/usr/bin/env bash

# The git alias definition
ALIAS_DEFINITION='!f() {
    root=$(git rev-parse --show-toplevel) || return 1
    output_dir="$root/.snapshots"
    ref="HEAD"
    delete=false
    uninstall=false

    # parse options
    while getopts "dr:u" opt; do
        case $opt in
            d) delete=true ;;
            r) ref=$OPTARG ;;
            u) uninstall=true ;;
            \?) echo "invalid option: -$OPTARG" >&2; return 1 ;;
        esac
    done

    # shift past the options
    shift $((OPTIND-1))

    gitignore="$root/.gitignore"

    # remove .snapshots entry from .gitignore
    remove_from_gitignore() {
        if [ -f "$gitignore" ]; then
            tmpfile=$(mktemp)
            grep -vxF -e ".snapshots" -e ".snapshots/" -e "/.snapshots" -e "/.snapshots/" "$gitignore" > "$tmpfile" || true
            mv "$tmpfile" "$gitignore"
        fi
    }

    # add .snapshots entry to .gitignore (if missing)
    add_to_gitignore() {
        if [ -f "$gitignore" ] && grep -qxF -e ".snapshots" -e ".snapshots/" -e "/.snapshots" -e "/.snapshots/" "$gitignore"; then
            return 0
        fi
        if [ -f "$gitignore" ] && [ -s "$gitignore" ] && [ "$(tail -c 1 "$gitignore" | wc -l)" -eq 0 ]; then
            printf "\n" >> "$gitignore"
        fi
        printf ".snapshots/\n" >> "$gitignore"
    }

    if [ "$delete" = true ]; then
        if [ -d "$output_dir" ]; then
            rm -rf "$output_dir"
            echo "removed $output_dir"
        else
            echo "nothing to remove: $output_dir does not exist"
        fi
        remove_from_gitignore
        echo "removed .snapshots from .gitignore"
        return 0
    fi

    if [ "$uninstall" = true ]; then
        if git config --global --unset alias.snap 2>/dev/null; then
            echo "git snap alias has been uninstalled from the global git config"
        else
            echo "nothing to uninstall: alias.snap is not set in the global git config"
        fi
        return 0
    fi

    rm -rf "$output_dir"
    mkdir -p "$output_dir"
    add_to_gitignore

    count=0
    for commit in $(git rev-list --reverse "$ref"); do
        name=$(git show -s --format="%cd_%h" --date=format:"%Y-%m-%d_%H%M%S" "$commit")
        dest="$output_dir/$name"
        mkdir -p "$dest"
        git archive "$commit" | tar -x -C "$dest"
        count=$((count+1))
    done

    echo "exported $count commits to $output_dir/"
}; f'

# Function to add the alias to git config
install_git_alias() {
    # Escape single quotes in the alias definition
    ESCAPED_ALIAS=$(echo "$ALIAS_DEFINITION" | sed "s/'/'\\\\''/g")

    # Add the alias to git config
    git config --global alias.snap "$ESCAPED_ALIAS"

    echo "Git snap alias has been installed successfully!"
    echo "You can now use 'git snap' with the following options:"
    echo "  git snap             # export HEAD history to .snapshots/ (project root)"
    echo "  git snap -r main     # export history from a specific ref/branch"
    echo "  git snap -d          # delete .snapshots/ and remove it from .gitignore"
    echo "  git snap -u          # uninstall the alias from the global git config"
}

# Run the installation
install_git_alias
