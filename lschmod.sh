#!/bin/bash

# lschmod is a Bash script that displays file and directory structures
# with their numeric chmod permissions. It is customizable via command-line options.
#
# Copyright (c) 2025 Kolja Nolte <kolja.nolte@gmail.com>
#
# Author:         Kolja Nolte
# E-Mail:         kolja.nolte@gmail.com
# License:        MIT (https://opensource.org/licenses/MIT)
# Version:        1.0.0
# Repository:     https://gitlab.com/thaikolja/lschmod

set -euo pipefail

# Global variables
show_hidden=false
max_levels="3"
ignore_gitignore=false
use_color=true
sort_by_perms=false
json_output=false
progress_indicator=true

# Function to display usage
usage() {
    cat << 'EOF'
Usage: lschmod [OPTIONS] PATH

Display file and directory structures with numeric chmod permissions.

ARGUMENTS:
  PATH                  Directory or file to analyze

OPTIONS:
  -a, --all            Include hidden files and directories
  -l, --levels N       Limit depth to N levels
  -n, --no-gitignore   Do not respect .gitignore file
  -c, --color          Use colors for output
  -s, --sort-perms     Sort entries by permissions
  -j, --json           Output in JSON format
  -p, --progress       Show progress indicator
  -h, --help           Show this help message
  -v, --version        Show version information

EXAMPLES:
  lschmod -a /path/to/directory
  lschmod -l 2 -c /path/to/directory
  lschmod -j /path/to/directory

EOF
    exit 0
}

# Function to display version
version() {
    echo "lschmod 1.0.0"
    exit 0
}

# Function to get numeric chmod value safely
get_chmod_numeric() {
    local file="$1"

#    # Security: Check for null bytes
#    if [[ "$file" == *$'\0'* ]]; then
#        echo "Error: Path contains null bytes" >&2
#        return 1
#    fi

    local perms
    # Try Linux stat first
    if perms=$(stat -c "%a" "$file" 2>/dev/null); then
        echo "$perms"
        return 0
    # Try macOS/BSD stat
    elif perms=$(stat -f "%OLp" "$file" 2>/dev/null); then
        echo "$perms"
        return 0
    else
        return 1
    fi
}

# Function to get file type
get_file_type() {
    local file="$1"
    if [ -L "$file" ]; then
        echo "symlink"
    elif [ -d "$file" ]; then
        echo "directory"
    else
        echo "file"
    fi
}

# Function to get symlink target
get_symlink_target() {
    local file="$1"
    if [ -L "$file" ]; then
        if command -v readlink >/dev/null 2>&1; then
            readlink "$file" 2>/dev/null || echo ""
        else
            ls -l "$file" 2>/dev/null | sed 's/.* -> //' || echo ""
        fi
    fi
}

# Function to check if path should be ignored
should_ignore() {
    local path="$1"
    local base_name
    base_name=$(basename "$path")

    # Always ignore venv directories
    if [[ "$path" =~ /venv(/|$) ]] || [[ "$base_name" == "venv" ]]; then
        return 0
    fi

    if [ ! -f ".gitignore" ] || [ "$ignore_gitignore" = true ]; then
        return 1
    fi

    local rel_path="${path#./}"

    while IFS= read -r pattern; do
        [[ -z "$pattern" || "$pattern" =~ ^[[:space:]]*# ]] && continue
        pattern=$(echo "$pattern" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
        [[ -z "$pattern" ]] && continue

        if [[ "$pattern" == */ ]]; then
            pattern="${pattern%/}"
            if [[ "$rel_path" == "$pattern"/* || "$rel_path" == "$pattern" ]]; then
                return 0
            fi
        elif [[ "$pattern" == !* ]]; then
            local neg_pattern="${pattern#!}"
            if [[ "$rel_path" == "$neg_pattern" || "$rel_path" == "$neg_pattern"/* || "$base_name" == "$neg_pattern" ]]; then
                return 1
            fi
        else
            if [[ "$rel_path" == "$pattern" || ( "$pattern" != */* && "$base_name" == "$pattern" ) || "$rel_path" == */"$pattern" ]]; then
                return 0
            fi
        fi
    done < ".gitignore"

    return 1
}

# Function to sanitize path
sanitize_path() {
    local input_path="$1"

    # Security: Check for null bytes
#    if [[ "$input_path" == *$'\0'* ]]; then
#        echo "Error: Path contains null bytes" >&2
#        exit 1
#    fi

    # Resolve path
    if command -v realpath >/dev/null 2>&1; then
        input_path=$(realpath "$input_path" 2>/dev/null) || {
            echo "Error: Unable to resolve path: $input_path" >&2
            exit 1
        }
    elif [[ "$input_path" != /* ]]; then
        # Fallback for relative paths
        input_path="$(cd "$(dirname "$input_path")" && pwd)/$(basename "$input_path")"
    fi

    echo "$input_path"
}

# Function to determine if item is last in directory
is_last_in_directory() {
    local current_item="$1"
    shift
    local all_items=("$@")

    local current_dir
    if [[ "$current_item" == */* ]]; then
        current_dir="${current_item%/*}/"
    else
        current_dir=""
    fi

    local items_in_dir=()
    for check_item in "${all_items[@]}"; do
        local item_dir
        if [[ "$check_item" == */* ]]; then
            item_dir="${check_item%/*}/"
        else
            item_dir=""
        fi

        if [[ "$item_dir" == "$current_dir" ]]; then
            items_in_dir+=("$check_item")
        fi
    done

    local last_item="${items_in_dir[${#items_in_dir[@]}-1]}"
    [[ "$current_item" == "$last_item" ]]
}

# Function to output JSON
output_json() {
    local root_perms="$1"
    local root_name="$2"
    shift 2
    local items=("$@")

    echo "{"
    echo "  \"root\": {"
    echo "    \"name\": \"$root_name\","
    echo "    \"permissions\": \"$root_perms\","
    echo "    \"type\": \"directory\""
    echo "  },"
    echo "  \"children\": ["

    local first=true
    for item in "${items[@]}"; do
        [[ -z "$item" ]] && continue

        local name
        name=$(basename "$item")
        local perms
        perms=$(get_chmod_numeric "$item" 2>/dev/null) || perms="---"
        local type
        type=$(get_file_type "$item")
        local target
        target=$(get_symlink_target "$item")

        if [[ "$first" != true ]]; then
            echo ","
        fi
        first=false

        echo "    {"
        echo "      \"name\": \"${name//\"/\\\"}\","
        echo "      \"permissions\": \"$perms\","
        echo "      \"type\": \"$type\","
        if [[ -n "$target" ]]; then
            echo "      \"target\": \"${target//\"/\\\"}\","
        fi
        echo "      \"path\": \"${item//\"/\\\"}\""
        echo -n "    }"
    done

    echo ""
    echo "  ]"
    echo "}"
}

# Parse arguments
target_path=""
while [[ $# -gt 0 ]]; do
    case $1 in
        -a|--all) show_hidden=true; shift ;;
        -l|--levels)
            if [[ -n "$2" && "$2" =~ ^[0-9]+$ ]]; then
                max_levels="$2"
                shift 2
            else
                echo "Error: --levels requires a numeric argument" >&2
                usage
            fi
            ;;
        -n|--no-gitignore) ignore_gitignore=true; shift ;;
        -c|--color) use_color=true; shift ;;
        -s|--sort-perms) sort_by_perms=true; shift ;;
        -j|--json) json_output=true; shift ;;
        -p|--progress) progress_indicator=true; shift ;;
        -h|--help) usage ;;
        -v|--version) version ;;
        -*)
            echo "Unknown option: $1" >&2
            usage
            ;;
        *)
            if [ -z "$target_path" ]; then
                target_path=$(sanitize_path "$1")
            else
                echo "Too many arguments" >&2
                usage
            fi
            shift
            ;;
    esac
done

# Validate path
if [ -z "$target_path" ]; then
    echo "Error: No path provided" >&2
    usage
fi

if [ ! -e "$target_path" ]; then
    echo "Error: Path does not exist: $target_path" >&2
    exit 1
fi

if [ ! -r "$target_path" ]; then
    echo "Error: Path is not readable: $target_path" >&2
    exit 1
fi

# Handle single file
if [ -f "$target_path" ]; then
    chmod_val=$(get_chmod_numeric "$target_path") || {
        echo "Error: Unable to get permissions" >&2
        exit 1
    }
    type=$(get_file_type "$target_path")
    target=$(get_symlink_target "$target_path")

    if [ "$json_output" = true ]; then
        output_json "$chmod_val" "$target_path" "$target_path"
    else
        name="$target_path"
        if [ "$use_color" = true ]; then
            case "$type" in
                directory) name="$(tput setaf 4)${name}$(tput sgr0)/" ;;
                symlink) name="$(tput setaf 6)${name}$(tput sgr0) -> $target" ;;
            esac
        elif [ "$type" = "symlink" ]; then
            name="$name -> $target"
        fi
        echo "$chmod_val $name"
    fi
    exit 0
fi

# Handle directory
if [ -d "$target_path" ]; then
    original_dir=$(pwd)
    target_dir=$(cd "$target_path" && pwd) || {
        echo "Error: Unable to access directory" >&2
        exit 1
    }

    cd "$target_dir" || exit 1

    root_perms=$(get_chmod_numeric ".") || {
        echo "Error: Unable to get root permissions" >&2
        exit 1
    }
    root_name=$(basename "$target_path")

    # Create temporary file (more secure without template)
    temp_file=$(mktemp) || {
        echo "Error: Unable to create temporary file" >&2
        exit 1
    }

    # Absolute path for cleanup
    temp_file_abs=$(cd "$(dirname "$temp_file")" && pwd)/$(basename "$temp_file")
    trap 'rm -f "$temp_file_abs"' EXIT

    # Build find command
    find_args=(. -mindepth 1 -not -path "./.")

    if [ "$show_hidden" != true ]; then
        find_args+=(-not -path "*/.*")
    fi

    if [ -n "$max_levels" ]; then
        find_args+=(-maxdepth "$max_levels")
    fi

    find "${find_args[@]}" > "$temp_file"

    # Read items into array (using native approach for macOS compatibility)
    all_items=()
    while IFS= read -r item; do
        all_items+=("$item")
    done < "$temp_file"

    # Sort by permissions if requested
    if [ "$sort_by_perms" = true ]; then
        temp_sorted=$(mktemp)
        for item in "${all_items[@]}"; do
            [[ -z "$item" ]] && continue
            perms=$(get_chmod_numeric "$item" 2>/dev/null) || perms="---"
            printf "%s\t%s\n" "$perms" "$item"
        done | sort -k1,1 -k2,2 > "$temp_sorted"

        # Read sorted items (using native approach for macOS compatibility)
        sorted_items=()
        while IFS=$'\t' read -r _ item; do
            sorted_items+=("$item")
        done < "$temp_sorted"
        all_items=("${sorted_items[@]}")
        rm -f "$temp_sorted"
    fi

    # Output
    if [ "$json_output" = true ]; then
        output_json "$root_perms" "$root_name" "${all_items[@]}"
    else
        # Root output
        root_display="$root_name/"
        if [ "$use_color" = true ]; then
            root_display="$(tput setaf 4)${root_display}$(tput sgr0)"
        fi
        echo "$root_perms $root_display"

        # Process items
        for item in "${all_items[@]}"; do
            [[ -z "$item" ]] && continue

            # Skip hidden files if not showing all
            if [ "$show_hidden" != true ]; then
                basename_item=$(basename "$item")
                if [[ "$basename_item" == .* ]]; then
                    continue
                fi
            fi

            # Check gitignore
            if should_ignore "$item"; then
                continue
            fi

            # Calculate depth
            item_path="${item#./}"
            depth=$(echo "$item_path" | tr -cd '/' | wc -c | tr -d ' ')
            indent=$(printf '    %.0s' $(seq 1 "$depth"))

            # Determine symbol
            if is_last_in_directory "$item" "${all_items[@]}"; then
                symbol="└──"
            else
                symbol="├──"
            fi

            # Get details
            perms=$(get_chmod_numeric "$item" 2>/dev/null) || continue
            type=$(get_file_type "$item")
            target=$(get_symlink_target "$item")
            name=$(basename "$item")

            # Format output
            display="$name"
            if [ "$use_color" = true ]; then
                case "$type" in
                    directory) display="$(tput setaf 4)${display}$(tput sgr0)/" ;;
                    symlink) display="$(tput setaf 6)${display}$(tput sgr0) -> $target" ;;
                esac
            else
                [ "$type" = "directory" ] && display="${display}/"
                [ "$type" = "symlink" ] && display="$display -> $target"
            fi

            echo "${indent}${symbol} $perms $display"
        done
    fi

    cd "$original_dir" || exit 1
else
    echo "Error: Path is neither file nor directory" >&2
    exit 1
fi
