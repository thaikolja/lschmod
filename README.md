# lschmod

[![Shell](https://img.shields.io/badge/Shell-Bash-blue)](https://www.gnu.org/software/bash/) [![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20macOS-informational)](https://github.com/) [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**lschmod** is a helpful Bash script for macOS and Linux that displays files and directories in a tree structure with their numeric `chmod` permissions (e.g,: `755`, `600`, etc.). This makes it easy to check permissions across multiple directories and avoid misreading permissions shown by `ls -la`, such as `drwxr-xr-x@`.

## ✨ Features

- Displays directories and files in a tree structure (without the `tree` command) with numeric `chmod` values, e.g., `755`, `644`, etc.
- Respects `.gitignore` (if exists) by default (can be changed)
- Excludes hidden files/directories by default (can be changed)
- Supports depth limiting with `-l`/`--levels` option
- Option to show hidden files with `-a`/`--all` option
- Option to ignore .gitignore with `-n`/`--no-gitignore` option
- Handles both single files and directories

## 💾 Installation

### Homebrew (macOS)

The recommended method to install **lschmod** is to install it via [Homebrew](https://brew.sh/):

```bash
# Tap into the formula
brew tap thaikolja/lschmod

# Install system-wide
brew install lschmod
```

### Manually

1. Download the binary `lschmod`, which is a Bash script and can be opened with any code editor
2. Make it executable: `chmod +x lschmod`
3. (Optional) Make the command globally available by using **one** method:
   1. `cp lschmod /usr/local/bin` or
   2. Open `nano .zshrc` (macOS) / `nano .bashrc` (Linux) and add the **directory path** (not the path to the executable itself) to the `$PATH variable`

```bash
export PATH="~/Scripts/Bash/lschmod:$PATH"
```

## 👨‍💻 Usage

If the `lschmod` executable is within your `$PATH`, run:

```bash
lschmod [OPTIONS] PATH
```

Otherwise, use `cd` to change to the directory of the binary and run:

```bash
./lschmod [OPTIONS] PATH
```

`[OPTIONS]`: See below

`PATH`: The path to the file or directory you'd like to analyze

### Options

- `-a`, `--all`: Include hidden files and directories (starting with `.`)
- `-l`, `--levels [NUMBER]`: Limit the recursive depth of the search to `[NUMBER]` levels
- `-n`, `--no-gitignore`: Do not respect `.gitignore` file
- `-h`, `--help`: Show help message
- `-v`, `--version`: Show version information

### Examples

**Note:** The following examples use the `lschmod` binary globally.

```bash
# Show files in a directory (excluding hidden files and respecting .gitignore)
lschmod /path/to/directory

# Show all files, including hidden ones
lschmod -a /path/to/directory

# Show files up to 2 levels deep
lschmod -l 2 /path/to/directory

# Show files but ignoring `.gitignore`
lschmod -n /path/to/directory

# Show all files up to 3 levels deep, ignoring `.gitignore`
lschmod -a -l 3 -n /path/to/directory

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

This script includes several security enhancements:
- Input validation to prevent command injection
- Path sanitization to prevent directory traversal attacks
- Proper file permission checks before processing
- Safe temporary file handling with automatic cleanup

## 👨🏼‍💼Author

* Kolja Nolte (kolja.nolte@gmail.com)

## ⚖️ License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.