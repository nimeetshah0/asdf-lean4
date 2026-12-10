# asdf-lean4

[![CI](https://github.com/nimeetshah0/asdf-lean4/actions/workflows/ci.yml/badge.svg)](https://github.com/nimeetshah0/asdf-lean4/actions/workflows/ci.yml)

[Lean 4](https://github.com/leanprover/lean4) (`lean`, `lake`, `leanc`) plugin for the [asdf](https://asdf-vm.com) version manager and [mise](https://mise.jdx.dev).

## Dependencies

- `bash`
- `curl`
- `git`
- `unzip`

## Install

Plugin:

```bash
asdf plugin add lean4 https://github.com/nimeetshah0/asdf-lean4.git
```

Or with `mise`:

```bash
mise plugin install lean4 https://github.com/nimeetshah0/asdf-lean4.git
```

Install Lean 4:

```bash
# List all available Lean 4 versions
asdf list all lean4

# Install latest stable Lean 4
asdf install lean4 latest

# Install a specific version
asdf install lean4 4.36.0

# Set version in .tool-versions
asdf set lean4 4.36.0
```

Example `.tool-versions`:

```text
lean4 4.36.0
```

## Legacy Version File (`lean-toolchain`)

`asdf-lean4` supports reading standard Lean `lean-toolchain` files (such as `leanprover/lean4:v4.36.0` or `v4.36.0`). Enable legacy version files in `~/.asdfrc`:

```text
legacy_version_file = yes
```

## Supported Platforms

| OS | Architecture | Release Asset Suffix |
| --- | --- | --- |
| macOS | Apple Silicon (`arm64` / `aarch64`) | `darwin_aarch64` |
| macOS | Intel (`x86_64`) | `darwin` |
| Linux | `x86_64` | `linux` |
| Linux | `arm64` / `aarch64` | `linux_aarch64` |

## License

MIT © [Nimeet Shah](https://github.com/nimeetshah0)
