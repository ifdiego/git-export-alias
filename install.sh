#!/usr/bin/env bash

# The git alias definition
ALIAS_DEFINITION='!f() {
    OUTPUT_DIR="history"
    mkdir -p "$OUTPUT_DIR"

    count=1
    for commit in $(git rev-list --reverse HEAD); do
        mkdir "$OUTPUT_DIR/commit_$count"
        git archive $commit | tar -x -C "$OUTPUT_DIR/commit_$count"
        count=$((count+1))
    done
}; f'

# Function to add the alias to git config
install_git_alias() {
    # Escape single quotes in the alias definition
    ESCAPED_ALIAS=$(echo "$ALIAS_DEFINITION" | sed "s/'/'\\\\''/g")

    # Add the alias to git config
    git config --global alias.snap "$ESCAPED_ALIAS"

    echo "Git snap alias has been installed successfully!"
    echo "You can now use 'git snap'"
}

# Run the installation
install_git_alias
