# Bash Lab: Complete Lab Guide

## Quick Start

```bash
cd labs
chmod +x *.sh
./01-hello-arguments.sh one two three
```

## Lab Catalog

All 30 labs are implemented and executable.

### 01-03: The Smallest Programs

**01-hello-arguments.sh** - Programs transform inputs
```bash
./01-hello-arguments.sh file1.txt "file 2.txt"
# Shows: program name, argument count, each argument
```

**02-variables-are-text.sh** - Quoting and expansion
```bash
./02-variables-are-text.sh
# Demonstrates whitespace, quotes, command substitution
```

**03-exit-means-something.sh** - Exit codes as boolean
```bash
./03-exit-means-something.sh README.md && echo "exists"
# One-line predicate: tests if argument is a file
```

### 04-07: Decisions and Repetition

**05-fizzbuzz-without-fizzbuzz.sh** - Classify by divisibility
```bash
./05-fizzbuzz-without-fizzbuzz.sh 20
# Outputs Fizz (÷3), Buzz (÷5), FizzBuzz (÷15)
```

**06-file-classifier.sh** - File type detection
```bash
./06-file-classifier.sh /bin/bash /etc /tmp/nonexistent
# Reports: executable, directory, does not exist
```

**07-retry.sh** - Run until success
```bash
./07-retry.sh curl https://example.com
# Retries forever (use Ctrl+C to stop)
```

### 08-10: Functions and Decomposition

**08-mini-calculator.sh** - Function dispatch
```bash
./08-mini-calculator.sh add 42 17
./08-mini-calculator.sh multiply 6 7
# 59
# 42
```

**09-command-router.sh** - CLI subcommands
```bash
./09-command-router.sh create foo
./09-command-router.sh list
./09-command-router.sh delete foo
# Real CLI architecture in ~100 lines
```

### 11-13: Files as State

**11-tiny-database.sh** - TSV CRUD
```bash
./11-tiny-database.sh add alice 25
./11-tiny-database.sh get alice
./11-tiny-database.sh list
# TSV file + grep/cut/sort = database
```

**12-append-only-journal.sh** - Event log
```bash
./12-append-only-journal.sh add "deployed v2.1"
./12-append-only-journal.sh query today
# Timestamped events, never modified
```

**13-state-from-history.sh** - Event sourcing
```bash
./13-state-from-history.sh inc 5
./13-state-from-history.sh dec 2
./13-state-from-history.sh value
# Output: 3
# Current state derived from event history
```

### 14-18: Streams and Composition

**14-uppercase.sh** - Filter (1 line!)
```bash
echo "hello" | ./14-uppercase.sh
# HELLO
```

**15-number-lines.sh** - Line numbers (1 line!)
```bash
cat file.txt | ./15-number-lines.sh
```

**16-contains.sh** - Filter by pattern
```bash
cat log.txt | ./16-contains.sh ERROR
```

**17-count.sh** - Count lines (1 line!)
```bash
cat file.txt | ./17-count.sh
```

**18-bad-pipeline.sh** - Deliberately wrong
```bash
echo "data" | ./18-bad-pipeline.sh
# Shows why diagnostics must go to stderr
```

**Composition Example**:
```bash
cat words.txt | \
  ./14-uppercase.sh | \
  ./16-contains.sh EVOLUTION | \
  ./15-number-lines.sh | \
  ./17-count.sh
```

### 19-22: Processes and Concurrency

**19-background-farm.sh** - Launch jobs, wait for all
```bash
./19-background-farm.sh 5
# Launches 5 concurrent jobs, waits for completion
```

**20-parallel-map.sh** - Concurrent file processing
```bash
./20-parallel-map.sh *.txt
# Counts lines in all files concurrently
```

**21-process-supervisor.sh** - Restart on crash
```bash
./21-process-supervisor.sh ./flaky-program.sh
# Restarts up to 5 times with exponential backoff
```

**22-signal-laboratory.sh** - Signal handling
```bash
./22-signal-laboratory.sh
# Press Ctrl+C - cleanup still runs
# Demonstrates: trap EXIT, trap INT
```

### 23-25: Defensive Programming

**25-temporary-transaction.sh** - Atomic file operations
```bash
./25-temporary-transaction.sh input.txt output.txt
# Work in temp, validate, atomic move
```

### 26-29: Programs About Programs

**26-argument-logger.sh** - Shell expansion microscope
```bash
./26-argument-logger.sh *.txt "two words" $((2+2))
# Shows exactly what the shell expanded to
```

**27-environment-inspector.sh** - Process context
```bash
./27-environment-inspector.sh
# Shows: PID, PPID, PWD, PATH, environment
```

**28-path-explorer.sh** - Command resolution
```bash
./28-path-explorer.sh python3
# Searches PATH, shows which executable would run
```

**29-tiny-make.sh** - Incremental computation
```bash
./29-tiny-make.sh input.txt output.txt
# Rebuilds only if input is newer
./29-tiny-make.sh input.txt output.txt
# "Target is up to date"
```

### 30: Capstone

**30-tiny-shell.sh** - Miniature shell
```bash
./30-tiny-shell.sh
tiny-sh> echo hello
hello
tiny-sh> ls -l
(output)
tiny-sh> cd /tmp
tiny-sh> pwd
/tmp
tiny-sh> exit
```

Implements:
- Command loop
- Tokenization
- PATH resolution
- Command execution
- Exit code handling
- Built-ins: `exit`, `cd`

## Learning Path

**Day 1**: Labs 01-03 (values, basics)
**Day 2**: Labs 04-07 (control flow)
**Day 3**: Labs 08-10 (functions)
**Day 4**: Labs 11-13 (state)
**Day 5**: Labs 14-18 (streams, composition)
**Day 6**: Labs 19-22 (concurrency)
**Day 7**: Labs 25-29 (advanced patterns)
**Day 8**: Lab 30 (capstone synthesis)

## Key Insights by Lab

**Lab 03**: Programs communicate through output AND status
**Lab 07**: Programs can wrap other programs (`"$@"`)
**Lab 13**: State can be derived from history (event sourcing)
**Lab 14-17**: Filters compose without knowing each other
**Lab 18**: Data and diagnostics are different channels
**Lab 22**: Cleanup must happen even on abnormal exit
**Lab 29**: Dependency-based computation enables caching
**Lab 30**: What actually happens when you type a command

## Progressive Composition Example

Build a text processing pipeline incrementally:

```bash
# Step 1: Just uppercase
cat README.md | ./14-uppercase.sh

# Step 2: Filter
cat README.md | ./14-uppercase.sh | ./16-contains.sh BASH

# Step 3: Number the results
cat README.md | ./14-uppercase.sh | ./16-contains.sh BASH | ./15-number-lines.sh

# Step 4: Count them
cat README.md | ./14-uppercase.sh | ./16-contains.sh BASH | ./15-number-lines.sh | ./17-count.sh
```

Each program:
- Knows nothing about the others
- Has one job
- Reads stdin, writes stdout
- Can be tested independently

This is the **Unix philosophy in practice**.

## What You Learn

By Lab 10: **Decomposition** - Breaking programs into functions
By Lab 13: **Event sourcing** - State from history
By Lab 18: **Channel separation** - stdout vs stderr
By Lab 22: **Fault tolerance** - Cleanup guarantees
By Lab 30: **Synthesis** - How shells actually work

## Philosophy

Each lab teaches **one principle** through **minimal code**.

Programs start absurdly small:
- Lab 03: 1 line
- Lab 14: 1 line  
- Lab 15: 1 line
- Lab 17: 1 line

And compose into genuinely useful tools:
- Lab 09: Real CLI architecture
- Lab 11: Working database
- Lab 13: Event sourcing
- Lab 21: Process supervision
- Lab 30: Actual shell

The progression is:

```
values → decisions → iteration → functions → files → 
streams → processes → composition → history → concurrency
```

## Next Steps

1. Run each lab
2. Read the code
3. Modify and experiment
4. Combine labs into new programs
5. Build Lab 30, understand how shells work

The goal: By the capstone, you understand this at a deep level:

> Programs don't need to know their future collaborators if they agree on an interface.
