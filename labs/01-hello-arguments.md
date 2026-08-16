# Lab 01: Hello Arguments

## Concept

Programs are **transformations of supplied input**, not static scripts.

## Code

```bash
#!/usr/bin/env bash

echo "Program: $0"
echo "Arguments: $#"

for arg in "$@"; do
    echo "  $arg"
done
```

## What It Teaches

### `$0` - Program Name
### `$#` - Argument Count  
### `"$@"` - All Arguments (preserves spaces)

## Try It

```bash
chmod +x 01-hello-arguments.sh
./01-hello-arguments.sh one two "three words"
```

This is the foundation: **programs transform their inputs**.
