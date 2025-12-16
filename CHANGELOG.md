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
- Handles both single files and directories
- Help option (`-h`, `--help`) for usage information
- Version option (`-v`, `--version`) to display version
- Enhanced input validation to prevent command injection
- Path sanitization to prevent directory traversal attacks
- Improved error handling with proper error messages
- Proper file permission validation before processing
- Safe temporary file handling with automatic cleanup using traps

### Changed

- Updated error handling to use `set -euo pipefail` for better error detection
- Improved performance using null-terminated strings (`-print0`, `-z`) in find operations
- Enhanced security by validating file paths before processing
- Better temporary file creation with secure naming patterns
- Improved documentation in README.md