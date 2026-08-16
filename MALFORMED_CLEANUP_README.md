# Malformed Repository Cleanup Tools

This directory contains tools to detect, clean up, and prevent malformed files/directories created by repository cloning errors.

## The Problem

When git clone operations fail or produce errors, sometimes error messages get redirected into filenames instead of stderr/stdout. This creates files or directories with names like:

```
"Local repository already exists: /home/user/github/repo-name
/home/user/github/repo-name/.github/ISSUE_TEMPLATE/bug.yml"
```

This can happen when:
- Output redirection is misconfigured
- Shell scripts don't properly handle git clone errors
- Error messages are captured as filenames
- Batch operations fail silently

## Tools Included

### 1. `cleanup-malformed-repos.sh`

**Purpose:** Detect and remove malformed files/directories

**Usage:**
```bash
# Dry run (preview what would be deleted)
./cleanup-malformed-repos.sh --dry-run

# Actually delete malformed items
./cleanup-malformed-repos.sh

# Scan a specific path
./cleanup-malformed-repos.sh --scan-path /home/user/github

# Combine options
./cleanup-malformed-repos.sh --dry-run --scan-path ~/projects
```

**Features:**
- Safe dry-run mode to preview changes
- Colored output for easy reading
- Shows file/directory sizes before deletion
- Handles spaces and special characters in names
- Scans for common error patterns

### 2. `safe-git-clone.sh`

**Purpose:** Wrapper around git clone with proper error handling

**Usage:**
```bash
# Clone with auto-detected directory name
./safe-git-clone.sh https://github.com/user/repo.git

# Clone to specific directory
./safe-git-clone.sh https://github.com/user/repo.git custom-name

# Works with SSH URLs too
./safe-git-clone.sh git@github.com:user/repo.git
```

**Features:**
- Proper error handling for git clone
- Auto-detects repository name from URL
- Checks if target directory already exists
- Cleans up partial clones on failure
- Clear error messages and logging

### 3. `pre-commit-check-malformed.sh`

**Purpose:** Git pre-commit hook to prevent committing malformed files

**Installation:**
```bash
# For a specific repository
cp pre-commit-check-malformed.sh /path/to/repo/.git/hooks/pre-commit
chmod +x /path/to/repo/.git/hooks/pre-commit

# Or create a symlink
ln -s $(pwd)/pre-commit-check-malformed.sh /path/to/repo/.git/hooks/pre-commit
```

**Features:**
- Automatically runs before each commit
- Detects malformed filenames in staged files
- Blocks commits containing malformed files
- Provides helpful error messages

## Quick Start

1. **Clean up existing malformed files:**
   ```bash
   ./cleanup-malformed-repos.sh --dry-run  # Preview
   ./cleanup-malformed-repos.sh             # Execute
   ```

2. **Use safe cloning going forward:**
   ```bash
   # Instead of: git clone <url>
   # Use:
   ./safe-git-clone.sh <url>
   ```

3. **Protect your repositories:**
   ```bash
   # Install pre-commit hook in your repo
   cp pre-commit-check-malformed.sh .git/hooks/pre-commit
   chmod +x .git/hooks/pre-commit
   ```

## Common Scenarios

### Scenario 1: Cleaning up after a batch clone failure

```bash
cd ~/github
./cleanup-malformed-repos.sh --dry-run
# Review what would be deleted
./cleanup-malformed-repos.sh
# Execute the cleanup
```

### Scenario 2: Preventing future issues in a script

```bash
#!/bin/bash
# Instead of:
# git clone https://github.com/user/repo1.git
# git clone https://github.com/user/repo2.git

# Use:
./safe-git-clone.sh https://github.com/user/repo1.git
./safe-git-clone.sh https://github.com/user/repo2.git
```

### Scenario 3: Protecting multiple repositories

```bash
# Install pre-commit hook in all your repos
for repo in ~/github/*/; do
    if [ -d "$repo/.git" ]; then
        cp pre-commit-check-malformed.sh "$repo/.git/hooks/pre-commit"
        chmod +x "$repo/.git/hooks/pre-commit"
        echo "Installed hook in $repo"
    fi
done
```

## Error Patterns Detected

The tools detect these common error patterns:
- `Local repository already exists:`
- `cannot preserve mount namespace`
- `unexpected eof from helper process`

## Troubleshooting

### "Permission denied" errors
```bash
chmod +x cleanup-malformed-repos.sh
chmod +x safe-git-clone.sh
chmod +x pre-commit-check-malformed.sh
```

### Scripts not found
Make sure you're in the correct directory or use full paths:
```bash
/home/bonobo/github/bash-lab/cleanup-malformed-repos.sh
```

### Need to customize patterns
Edit the scripts and modify the `PATTERN` or `MALFORMED_PATTERNS` variables to match your specific error messages.

## Best Practices

1. **Always use `--dry-run` first** before deleting files
2. **Review the list** of files to be deleted carefully
3. **Keep backups** of important directories before cleanup
4. **Use safe-git-clone.sh** for scripted clone operations
5. **Install pre-commit hooks** in critical repositories
6. **Check git output** when cloning repositories manually

## Contributing

If you encounter other malformed filename patterns, please add them to the detection arrays in the scripts.

## License

These tools are provided as-is for cleanup and prevention purposes.
