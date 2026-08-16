# Examples: Bash Lab in Action

Real-world patterns demonstrated through minimal programs.

## Example 1: Pipeline Composition

**Problem**: Find all TODO comments in code, uppercase them, number them.

**Solution**:
```bash
grep -r "TODO" src/ | \
  ./labs/14-uppercase.sh | \
  ./labs/15-number-lines.sh
```

**What happens**:
1. `grep` finds matches, outputs to stdout
2. `14-uppercase.sh` reads stdin, transforms, writes stdout
3. `15-number-lines.sh` reads stdin, adds numbers, writes stdout

Each program is **< 5 lines** but they compose into powerful tools.

## Example 2: Retry Until Success

**Problem**: Wait for a service to be ready.

**Solution**:
```bash
./labs/07-retry.sh curl -f http://localhost:8080/health
```

**What it does**:
- Runs `curl -f http://localhost:8080/health`
- If it fails (non-zero exit), waits 1s and retries
- Continues until success
- All retry messages go to stderr (won't pollute output)

**Real usage**:
```bash
# Start server in background
npm start &

# Wait for it to be ready
./labs/07-retry.sh curl -f http://localhost:8080/health

# Now run tests
npm test
```

## Example 3: Event Sourcing

**Problem**: Track a counter, but keep full history.

**Wrong way** (mutable state):
```bash
echo "17" > counter.txt  # Lost history!
```

**Right way** (event sourcing):
```bash
./labs/13-state-from-history.sh inc 5    # +5
./labs/13-state-from-history.sh inc 10   # +10
./labs/13-state-from-history.sh dec 3    # -3
./labs/13-state-from-history.sh value    # 12
./labs/13-state-from-history.sh history  # See all events
```

**Why this matters**:
- Can replay history
- Can debug "how did we get here?"
- Can implement undo
- Can derive multiple views from same events

This is the pattern behind:
- Git (events = commits)
- Databases (events = transactions)
- Event sourcing systems

**All in ~80 lines of Bash.**

## Example 4: Transactional File Updates

**Problem**: Update a file safely (don't corrupt if interrupted).

**Wrong way**:
```bash
process < input.txt > output.txt
# If killed mid-write, output.txt is corrupted!
```

**Right way**:
```bash
./labs/25-temporary-transaction.sh input.txt output.txt
```

**What it does**:
1. Create temp file
2. Write to temp
3. Validate temp
4. Atomic move temp → output
5. If anything fails, output.txt is unchanged

**Guarantees**:
- Output is either old (complete) or new (complete)
- Never partially written
- Cleanup happens even if interrupted

## Example 5: Parallel Processing

**Problem**: Count lines in 100 files, but it's slow.

**Sequential**:
```bash
for file in *.txt; do
    wc -l < "$file"
done
# Takes 100 seconds if each takes 1s
```

**Parallel**:
```bash
./labs/20-parallel-map.sh *.txt
# Takes ~1 second (all run concurrently)
```

**The code** (simplified):
```bash
for file in "$@"; do
    (wc -l < "$file") &  # Launch in background
done
wait  # Wait for all to complete
```

## Example 6: Process Supervision

**Problem**: Keep a server running even if it crashes.

**Solution**:
```bash
./labs/21-process-supervisor.sh ./my-server.sh
```

**What happens**:
1. Starts `./my-server.sh`
2. Waits for it
3. If exits with error, restarts
4. Exponential backoff: 1s, 2s, 4s, 8s, 16s
5. Gives up after 5 attempts

**This is what systemd, supervisord, and Docker restart policies do.**

## Example 7: Understanding Shell Expansion

**Problem**: Why does this fail?

```bash
filename="my document.txt"
cat $filename
# cat: my: No such file
# cat: document.txt: No such file
```

**Diagnosis**:
```bash
./labs/26-argument-logger.sh $filename
# Arg 1: [my]
# Arg 2: [document.txt]

./labs/26-argument-logger.sh "$filename"
# Arg 1: [my document.txt]
```

**The fix**: Always quote variables: `"$filename"`

## Example 8: Incremental Builds

**Problem**: Don't rebuild if source hasn't changed.

**Solution**:
```bash
./labs/29-tiny-make.sh input.txt output.txt
# Building 'output.txt' from 'input.txt'...
# Success: Built 'output.txt'

./labs/29-make.sh input.txt output.txt
# Target 'output.txt' is up to date

touch input.txt  # Change source

./labs/29-tiny-make.sh input.txt output.txt
# Building 'output.txt' from 'input.txt'...
```

**Real usage**:
```bash
# Build only if source changed
./labs/29-tiny-make.sh README.md docs/README.html

# Build chain
./labs/29-tiny-make.sh source.c object.o
./labs/29-tiny-make.sh object.o executable
```

## Example 9: PATH Resolution

**Problem**: Which Python runs when I type `python`?

**Solution**:
```bash
./labs/28-path-explorer.sh python
# Searches PATH in order
# Shows all matches
# Explains which one would execute
```

**Why this matters**:
- Debug "command not found"
- Understand which version runs
- See PATH shadowing

## Example 10: Building a CLI Tool

Combine multiple labs into a real tool:

```bash
#!/usr/bin/env bash
# wordcount-service.sh - CLI for text analysis

case "$1" in
    count)
        cat "$2" | ./labs/17-count.sh
        ;;
    upper)
        cat "$2" | ./labs/14-uppercase.sh
        ;;
    search)
        cat "$2" | ./labs/16-contains.sh "$3"
        ;;
    numbered)
        cat "$2" | ./labs/15-number-lines.sh
        ;;
    analyze)
        cat "$2" | \
          ./labs/14-uppercase.sh | \
          ./labs/16-contains.sh "$3" | \
          ./labs/15-number-lines.sh
        ;;
esac
```

**Usage**:
```bash
./wordcount-service.sh count README.md
./wordcount-service.sh search README.md BASH
./wordcount-service.sh analyze README.md TODO
```

This uses:
- Lab 09 pattern (command routing)
- Labs 14-17 (stream filters)
- Composition

## Pattern Library

### Retry Pattern
```bash
until COMMAND; do
    sleep DELAY
done
```
See: Lab 07

### Transaction Pattern
```bash
temp=$(mktemp)
trap "rm -f '$temp'" EXIT
WORK > "$temp"
mv "$temp" "$output"
```
See: Lab 25

### Background Jobs Pattern
```bash
pids=()
for item in "${items[@]}"; do
    (WORK "$item") &
    pids+=($!)
done
for pid in "${pids[@]}"; do
    wait "$pid"
done
```
See: Labs 19, 20

### Event Sourcing Pattern
```bash
# Append events
echo "+5" >> events.log
echo "-2" >> events.log

# Derive current state
total=0
while read event; do
    total=$((total + event))
done < events.log
echo "$total"
```
See: Lab 13

### Supervision Pattern
```bash
while (( attempts < max )); do
    COMMAND &
    wait $!
    if (( $? == 0 )); then
        break
    fi
    ((attempts++))
    sleep "$backoff"
    ((backoff *= 2))
done
```
See: Lab 21

## Key Insights

**From Lab 03**: Exit codes enable boolean composition
```bash
test -f file && echo "exists" || echo "missing"
```

**From Lab 07**: Commands are first-class arguments
```bash
./retry.sh ANY COMMAND HERE
```

**From Lab 13**: State can be derived
```bash
# Don't store state, store events
# Compute state by replaying events
```

**From Lab 18**: Separate data and diagnostics
```bash
echo "actual data"           # stdout
echo "diagnostic info" >&2   # stderr
```

**From Lab 22**: Cleanup must be guaranteed
```bash
trap cleanup EXIT
# Now cleanup runs no matter how we exit
```

**From Lab 29**: Caching via dependency tracking
```bash
if [[ output -nt input ]]; then
    skip  # Already up to date
fi
```

**From Lab 30**: Shells are just programs
```bash
# Read command
# Parse it
# Resolve executable via PATH
# Execute with arguments
# Show exit code
```

## Unix Philosophy in Practice

Each lab demonstrates:

1. **Do one thing well**
   - Lab 14: uppercase
   - Lab 15: number lines
   - Lab 16: filter
   - Lab 17: count

2. **Compose via interfaces**
   ```bash
   lab14 | lab16 | lab15 | lab17
   ```

3. **Text as universal interface**
   - All labs read/write text
   - Therefore all can compose

4. **Programs as building blocks**
   - Small programs (1-100 lines)
   - Combine into larger systems
   - Each testable independently

This is what makes Unix powerful.
