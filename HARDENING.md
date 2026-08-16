# Hardening Applied to Bash Lab Scripts

Based on excellent feedback about robustness and defensive programming patterns.

## What Was Improved

### 1. Shared Libraries Created

**`lib/log.sh`** — Centralized logging
- Consistent color codes across all scripts
- Timestamped log messages
- Optional file logging via `LOG_FILE` env var
- **All messages go to stderr** (fixes stdout pollution bug)

**`lib/utils.sh`** — Common utilities
- `on_error()` — Stack trace on error with line numbers and function call chain
- `require_cmd()` — Dependency checking with clear error messages
- `run_stage()` — Timed execution with logging

### 2. Hardened Scripts Created

**`typewriter-edge-hardened.sh`** — Production-ready version
- ✅ `set -Eeuo pipefail` with proper IFS
- ✅ ERR trap for stack traces
- ✅ `--trace` flag for optional debugging
- ✅ Dependency checks (`convert`, `identify`, `awk`)
- ✅ Input validation (file exists, readable, is valid image, width is positive int)
- ✅ Stage timing for all 5 ImageMagick passes
- ✅ Pixel count sanity check (warns if parsed ≠ expected)
- ✅ Proper exit codes (0, 2, 66, 69, 70)
- ✅ Structured logging throughout

**`cleanup-malformed-repos-hardened.sh`** — Safe destructive operations
- ✅ Same hardening as above
- ✅ Interactive confirmation (unless `--force`)
- ✅ Removed buggy `find_malformed()` function (return code wrap bug)
- ✅ Clear logging of what will be deleted
- ✅ Proper error handling

**`typewriter.py`** — Improved Python version
- ✅ Explicit Pillow import error handling
- ✅ Try/except around `Image.open()`
- ✅ Input validation (positive width/contrast/gamma)
- ✅ `--verbose` flag with logging module
- ✅ Proper exit codes (0, 1, 2, 66)
- ✅ Error messages to stderr

## Improvements Applied

### Baseline Hardening
```bash
#!/usr/bin/env bash
set -Eeuo pipefail   # -E propagates ERR trap
IFS=$'\n\t'           # safer word-splitting
```

### Error Tracing
```bash
on_error() {
    local exit_code=$1 line_no=$2
    echo "ERROR: exit ${exit_code} at line ${line_no}" >&2
    echo "  command: ${BASH_COMMAND}" >&2
    # ... stack trace ...
}
trap 'on_error $? $LINENO' ERR
```

### Debug Mode
```bash
DEBUG="${DEBUG:-0}"
[[ "$1" == "--trace" ]] && { DEBUG=1; shift; }
if (( DEBUG )); then
    PS4='+ ${BASH_SOURCE##*/}:${LINENO}:${FUNCNAME[0]:-main}(): '
    set -x
fi
```

### Dependency Checks
```bash
require_cmd convert identify awk || exit 127
```

### Input Validation
```bash
[[ -f "$image" ]] || { log_error "No such file: $image"; exit 66; }
[[ -r "$image" ]] || { log_error "File not readable: $image"; exit 66; }
identify "$image" &>/dev/null || { log_error "Not a valid image"; exit 66; }
[[ "$width" =~ ^[0-9]+$ ]] && (( width > 0 )) || { log_error "Width must be positive"; exit 2; }
```

### Stage Timing
```bash
run_stage "grayscale" convert "$image" -colorspace Gray ... > "$output"
# Logs: "Starting stage: grayscale"
# Logs: "Stage 'grayscale' completed in 0.45s"
```

### Exit Code Discipline
```bash
readonly EX_OK=0
readonly EX_USAGE=2
readonly EX_NOINPUT=66
readonly EX_UNAVAIL=69
readonly EX_SOFTWARE=70
```

## Bugs Fixed

1. **`cleanup-malformed-repos.sh`**: 
   - Removed dead `find_malformed()` with return code wrap bug (255 max)
   - Added interactive confirmation before destructive rm -rf
   - Fixed log functions writing to stdout instead of stderr

2. **`typewriter-edge.sh`**:
   - Added pixel count sanity check (warns if ImageMagick output format changes)
   - Added file validation before processing
   - Stage-by-stage error tracking

3. **`typewriter.py`**:
   - Graceful Pillow import failure
   - Try/except around Image.open()
   - Numeric argument validation

## Usage Examples

### Hardened Typewriter Script
```bash
# Basic usage
./typewriter-edge-hardened.sh photo.jpg 140 > output.txt

# With trace debugging
./typewriter-edge-hardened.sh --trace photo.jpg 140

# With file logging
LOG_FILE=processing.log ./typewriter-edge-hardened.sh photo.jpg 140
```

### Hardened Cleanup Script
```bash
# Dry run (safe preview)
./cleanup-malformed-repos-hardened.sh --dry-run

# Interactive confirmation (default)
./cleanup-malformed-repos-hardened.sh

# Force without confirmation
./cleanup-malformed-repos-hardened.sh --force
```

### Python with Logging
```bash
# Quiet mode (default)
python3 typewriter.py photo.jpg -w 140

# Verbose logging
python3 typewriter.py --verbose photo.jpg -w 140
```

## Files Created

```
lib/
├── log.sh                                # Shared logging functions
└── utils.sh                              # Shared utilities (error tracing, deps, timing)

typewriter-edge-hardened.sh               # Production typewriter art (hardened)
cleanup-malformed-repos-hardened.sh       # Safe cleanup tool (hardened)

# Backups of originals
*.backup                                  # Original versions preserved
```

## Remaining Improvements Not Yet Applied

These improvements are documented but not yet implemented:

1. **Test harness** (`tests/run-tests.sh`) for the lab scripts
2. **Hardening all 30 lab scripts** with the same patterns
3. **icepick.sh** atomic write pattern
4. **safe-git-clone.sh** URL validation
5. **Python empirical version** font fallback logging

## How to Use

The hardened scripts are drop-in replacements:

```bash
# Use hardened versions
chmod +x typewriter-edge-hardened.sh cleanup-malformed-repos-hardened.sh

# Or replace originals (backups exist)
mv typewriter-edge-hardened.sh typewriter-edge.sh
mv cleanup-malformed-repos-hardened.sh cleanup-malformed-repos.sh
```

## Key Takeaways

1. **Error tracing is cheap** — ERR trap gives stack traces for free
2. **Dependency checks up front** — Fail fast with clear messages
3. **Input validation matters** — Check file exists/readable/valid before processing
4. **Logging to stderr** — Keeps stdout clean for pipeline composition
5. **Structured exit codes** — Enables smarter error handling in calling scripts
6. **Timing/profiling** — Almost free, hugely valuable for multi-stage pipelines
7. **Debug flags > editing files** — Runtime --trace flag beats set -x editing

## References

- Exit codes: BSD sysexits.h convention
- Bash strict mode: http://redsymbol.net/articles/unofficial-bash-strict-mode/
- Error handling: Google Shell Style Guide
