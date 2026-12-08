# git-snap-alias

A Git alias that turns your repository history into browsable, per-commit snapshots.

`git snap` walks a branch and exports each commit's full tree into its own folder, so you can inspect, compare, or archive your project at any point in time — no checkouts required.

![screenshot](./screenshot.png)

## Installation

Run the installer directly:

```bash
curl -fsSL https://raw.githubusercontent.com/ifdiego/git-snap-alias/refs/heads/main/install.sh | bash
```

Or download it first if you prefer to inspect it before running:

```bash
curl -O https://raw.githubusercontent.com/ifdiego/git-snap-alias/refs/heads/main/install.sh
bash install.sh
```

The installer registers a global Git alias (`git config --global alias.snap`), so it works in every repository on your machine.

## Usage

```bash
git snap             # Export HEAD history to .snapshots/ (project root)
git snap -r main     # Export history from a specific ref/branch
git snap -d          # Delete .snapshots/ and remove it from .gitignore
git snap -u          # Uninstall the alias from the global git config"
```

## Output

Snapshots are written to `.snapshots/` at the root of the current repository, one direction per commit:

```
.snapshots/
├── 2025-01-14_093012_a1b2c3d/
├── 2025-01-15_141530_e4f5g6h/
└── 2025-01-18_102245_i7j8k9l/
```

Each folder name uses the commit date (`YYYY-MM-DD_HHMMSS`) followed by the short hash.

## How it works

1. Finds the repository'm main folder and saves the output directory to `.snapshots/`.
2. Automatically adds `.snapshots/` to `.gitignore` so the exported files are not tracked.
3. Lists commits reachable from the chosen ref, oldest first, with `git rev-list --reverse`.
4. For each commit, creates a snapshot at `.snapshots/<date>_<short-hash>/` and extracts that commit's tree there.

Running `git snap` again replaces the existing `.snapshots/` folder, so each run produces a fresh report.
