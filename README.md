# git-snap-alias

A Git alias to export your repository history into per-commit snapshots.

![screenshot](./screenshot.png)

### Installation

```bash
# Download the installer
curl -O https://raw.githubusercontent.com/ifdiego/git-snap-alias/refs/heads/main/install.sh

# Run it
bash install.sh
```

## Usage

After installation, you can use the following commands:

```bash
git snap             # Export HEAD history to .snapshots/ (project root)
git snap -r main     # Export history from a specific ref/branch
git snap -d          # Delete .snapshots/ and remove it from .gitignore
```

## How it works

1. Finds the repository'm main folder and saves the output directory to `.snapshots/`.
2. Automatically adds `.snapshots/` to `.gitignore` so the exported files are not tracked.
3. Lists commits reachable from the chosen ref, oldest first, with `git rev-list --reverse`.
4. For each commit, creates a snapshot at `.snapshots/<date>_<short-hash>/` and extracts that commit's tree there.
