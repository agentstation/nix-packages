# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose

This repository provides Nix packages for AgentStation CLI tools, enabling distribution via Nix, Devbox, and other Nix-compatible systems. It contains Nix derivations that build and package the tools from their GitHub releases.

## Repository Structure

- `flake.nix` - Main flake file that exports all packages
- `flake.lock` - Lock file for reproducible builds (auto-generated)
- `packages/` - Individual package definitions
  - `pocket/default.nix` - Go-based graph execution engine
  - `tydirium/default.nix` - Shell script email authentication checker
- `README.md` - User-facing installation instructions
- `CLAUDE.md` - This file

## Common Commands

### Testing Package Builds

```bash
# Test individual package builds
nix build .#pocket
nix build .#tydirium

# Test running the packages
nix run .#pocket -- --help
nix run .#tydirium -- --help

# Enter development shell
nix develop
```

### Updating Package Versions

When updating a package to a new version:

1. **Update the version number** in the package's `default.nix`
2. **Update the source hash**:
   ```bash
   # Get the new hash by setting a fake hash and building
   # The error message will show the correct hash
   nix build .#pocket
   ```
3. **For Go packages, update the vendorHash**:
   ```bash
   # Similar process - set fake hash and build to get correct one
   ```
4. **Test the updated package** thoroughly
5. **Update flake.lock**: `nix flake update`

### Flake Management

```bash
# Update all flake inputs
nix flake update

# Check flake metadata
nix flake metadata

# Show flake outputs
nix flake show
```

## Package-Specific Notes

### pocket (Go Package)
- Uses `buildGoModule` for building from source
- Requires both `src.hash` and `vendorHash` to be updated
- Builds from `cmd/pocket` subdirectory
- Includes shell completions and examples

### tydirium (Shell Script)
- Uses `stdenv.mkDerivation` for simple script installation
- Depends on `dnsutils` for the `dig` command
- Uses `makeWrapper` to ensure runtime dependencies are available
- Includes completions, man pages, and documentation

## Important Considerations

- Always test packages after updates to ensure they work correctly
- The placeholder hashes (`sha256-AAA...`) must be replaced with real values
- Check that shell completions and documentation are properly installed
- Ensure runtime dependencies (like `dig` for tydirium) are available
- Follow Nix best practices for reproducible builds

## Integration with Homebrew Tap

This repository complements the `agentstation/homebrew-tap` repository:
- Homebrew provides system-wide installation on macOS/Linux
- Nix provides reproducible, project-specific environments
- Both should be kept in sync for version updates

## Troubleshooting

### Hash Mismatch Errors
When you see "hash mismatch" errors, update the hash in the derivation with the "got" value from the error message.

### Missing Dependencies
If a package fails due to missing dependencies at runtime, ensure they're included in `buildInputs` and properly wrapped.

### Flake Evaluation Errors
Run `nix flake check` to validate the flake structure and catch common errors.