# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## v1.0.0

**Released:** December 17th, 2025

### Added

- Initial release of **lschmod**
- Displays directories and files in a tree structure with numeric chmod values
- Respects `.gitignore` by default (excludes matching files/directories)
- Excludes hidden files/directories by default
- Supports depth limiting with `-l`/`--levels` option
- Option to show hidden files with `-a`/`--all` option
- Option to ignore `.gitignore` with `-n`/`--no-gitignore` option
- Color-coded output with `-c`/`--color` option (directories in blue, symlinks in cyan)
- JSON output format with `-j`/`--json` option for programmatic use
- Sort by permissions with `-s`/`--sort-perms` option
- Progress indicator support with `-p`/`--progress` option
- Proper tree structure with correct last-item symbols (`└──` vs `├──`)
- Explicit symlink handling with target display
- Handles both single files and directories
- Help option (`-h`, `--help`) for usage information
- Version option (`-v`, `--version`) to display version
- Enhanced input validation to prevent command injection
- Path sanitization to prevent directory traversal attacks
- Null-byte checking in all path inputs
- Improved error handling with proper error messages
- Proper file permission validation before processing
- Safe temporary file handling with automatic cleanup using traps
- Cross-platform support for both Linux and macOS

### Changed

- Updated error handling to use `set -euo pipefail` for better error detection
- Improved `stat` command detection for both Linux and macOS/BSD systems
- Removed overly restrictive path validation regex
- Enhanced security by using absolute paths in trap cleanup handlers
- Better temporary file creation using mktemp without template for improved security
- Improved performance using null-terminated strings (`-print0`, `-z`) in find operations
- Enhanced .gitignore parsing with better pattern matching
- Optimized tree symbol determination for accurate visual structure
- Improved documentation in README.md