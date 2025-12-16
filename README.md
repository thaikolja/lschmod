# lschmod

[![Shell](https://img.shields.io/badge/Shell-Bash-blue)](https://www.gnu.org/software/bash/) [![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20macOS-informational)](https://github.com/) [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**lschmod** is a helpful Bash script for macOS and Linux that displays files and directories in a tree structure with their numeric `chmod` permissions (e.g,: `755`, `600`, etc.). This makes it easy to check permissions across multiple directories and avoid misreading permissions shown by `ls -la`, such as `drwxr-xr-x@`.

## ✨ Features

- Displays files' and folders' permissions in a numeric style as a tree
- Uses all OS-native tools
- Respects `.gitignore` (if exists) by default (can be changed)
- Excludes hidden files/directories by default (can be changed)
- Supports depth limiting with `-l`/`--levels` option
- Option to show hidden files with `-a`/`--all` option
- Option to ignore .gitignore with `-n`/`--no-gitignore` option
- **Color-coded output** for directories and symlinks with `-c`/`--color` option
- **JSON output format** for programmatic use with `-j`/`--json` option
- **Sort by permissions** with `-s`/`--sort-perms` option
- **Proper tree structure** with correct last-item symbols (`└──` vs `├──`)
- **Symlink support** with target display
- Handles both single files and directories
- Enhanced security with path validation and null-byte checking
- Cross-platform support (Linux and macOS)

## 💾 Installation

### Homebrew (macOS)

The recommended method to install **lschmod** is to install it via [Homebrew](https://brew.sh/):

```bash
# Tap into the formula
brew tap thaikolja/lschmod

# Install system-wide
brew install lschmod
```

### Guided

Run the following command in your console:

```bash
curl -fsSL https://gitlab.com/thaikolja/lschmod/-/raw/main/install.sh | bash
```

This script will guide you through the brief installation.

### Manually

* [x] 1. Download or clone this repository
* [x] 2. Make the file executable: `chmod +x lschmod.sh`
* [x] 3. Rename and move it so it can be accessed globally: `mv lschmod.sh /usr/local/bin/lschmod`

## 👨‍💻 Usage

```bash
lschmod [OPTIONS] PATH
```

`[OPTIONS]`: See below

`PATH`: The path to the file or directory you'd like to analyze

### Options

- `-a`, `--all`: Include hidden files and directories (starting with `.`)
- `-l`, `--levels [NUMBER]`: Limit the recursive depth of the search to `[NUMBER]` levels
- `-n`, `--no-gitignore`: Do not respect `.gitignore` file
- `-c`, `--color`: Use colors for output (directories in blue, symlinks in cyan)
- `-s`, `--sort-perms`: Sort entries by permissions
- `-j`, `--json`: Output in JSON format for programmatic use
- `-p`, `--progress`: Show progress indicator (for large directories)
- `-h`, `--help`: Show help message
- `-v`, `--version`: Show version information

### Examples

**Note:** The following examples use the `lschmod` binary globally.

```bash
# Show files in a directory (excluding hidden files and respecting .gitignore)
lschmod /path/to/directory

# Show all files, including hidden ones
lschmod -a /path/to/directory

# Show files up to 2 levels deep with color
lschmod -l 2 -c /path/to/directory

# Show files but ignoring `.gitignore`
lschmod -n /path/to/directory

# Show all files up to 3 levels deep, ignoring `.gitignore`
lschmod -a -l 3 -n /path/to/directory

# Sort files by permissions
lschmod -s /path/to/directory

# Output in JSON format
lschmod -j /path/to/directory

# Combine options: color, sort by permissions, limit depth
lschmod -c -s -l 2 /path/to/directory

# Show help
lschmod --help

# Show version
lschmod --version
```

## ⚙️ Example Output

This is the root of a WordPress website.

```bash
❯ lschmod . # Use `.` for the current directory
755 .
        ├── 644 index.php
        ├── 644 license.txt
        ├── 644 readme.html
        ├── 644 wp-activate.php
        ├── 755 wp-admin/
    ├── 644 about.php
    ├── 644 admin-ajax.php
    ├── 644 admin-footer.php
    ├── 644 admin-functions.php
    ├── 644 admin-header.php
    ├── 644 admin-post.php
    ├── 644 admin.php
    ├── 644 async-upload.php
    ├── 644 authorize-application.php
    ├── 644 comment.php
    ├── 644 contribute.php
    ├── 644 credits.php
    ├── 755 css/
        ├── 644 about-rtl.css
        ├── 644 about-rtl.min.css
```

## 🔒 Security

**This script includes several security enhancements:**

- Input validation to prevent command injection
- Path sanitization to prevent directory traversal attacks
- Null-byte checking in all path inputs
- Proper file permission checks before processing
- Safe temporary file handling with secure mktemp and automatic cleanup
- Absolute path resolution for trap cleanup handlers

## 👨🏼‍💼Author

* Kolja Nolte (kolja.nolte@gmail.com)

## ⚖️ License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.