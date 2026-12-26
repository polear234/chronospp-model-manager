<h1 align="center">Chronospp Model Manager</h1>

<p align="center">
  <strong>A small, dependency-free package manager for Chronospp modules.</strong>
</p>

<p align="center">
  <a href="https://github.com/polear234/chronospp-model-manager/releases">Releases</a>
  ·
  <a href="https://github.com/polear234/chronospp">Chronospp</a>
  ·
  <a href="https://github.com/polear234/chronospp-packages">Package repository</a>
</p>

<p align="center">
  <img src="docs/logo.svg" alt="Chronospp Model Manager" width="180" />
</p>

---

## What is Chronospp Model Manager?

Chronospp Model Manager is the `chmm` command-line tool for installing, updating, and removing Chronospp modules. It fetches packages from a GitHub repository, a direct URL, or a local `.chm` file, resolves their dependencies, and installs them into `~/.chronos/packages/<import>` where the interpreter, AOT, and CBE module resolvers look for them.

Packages are self-contained `.chm` archives with a `chm.json` manifest. `chmm` validates the archive and manifest before anything is installed.

## Features

- **Pip-style commands** — `--install`, `--remove`, `--update`, `--list`, `--search`, `--info`, `--version`, and `--help`; subcommands such as `install` and `remove` are accepted too.
- **Three package sources** — Install by package name from the configured repository, from an `https://` URL, or from a local `.chm` file.
- **Dependency resolution** — Reads `requires` from `chm.json`, installs dependencies recursively, detects dependency cycles, and checks version constraints and conflicts before replacing an installed package.
- **Safe archive handling** — Accepts ZIP `.chm` files (and legacy tar.gz archives), requires a valid root `chm.json`, rejects path traversal, duplicate paths, and symlinks, and enforces 64 MB per file and 256 MB total extraction limits.
- **Install registry** — Records each package's source, version, and import name in `~/.chronos/packages/.chmm-registry.json`; packages installed by older Chronospp versions are discovered automatically.
- **Repository search and package info** — Lists installed packages, searches the repository index, and prints a package's description and bundled Markdown description files.
- **Import-aware layout** — Installs each package under its `import` name so `import "name"` works directly in Chronospp.
- **Installers and portable binaries** — Windows MSI installers and Linux deb packages add `chmm` to `PATH`; standalone binaries are also provided for Linux, macOS, and Windows on amd64 and arm64.

## Installation

### Windows (MSI)

Download `chmm-0.2.0-windows-amd64.msi` (or `chmm-0.2.0-windows-arm64.msi`) from [Releases](https://github.com/polear234/chronospp-model-manager/releases) and run it. The installer places `chmm.exe` in `Program Files\Chronospp Model Manager`, adds it to the system `PATH`, and can be upgraded or uninstalled from Windows Settings.

### Linux (deb)

Download `chmm_0.2.0_amd64.deb` (or `chmm_0.2.0_arm64.deb`) and install it with:

```bash
sudo apt install ./chmm_0.2.0_amd64.deb
chmm --version
```

`sudo dpkg -i ./chmm_0.2.0_amd64.deb` works as well.

### Portable binary

Download the binary for your platform from [Releases](https://github.com/polear234/chronospp-model-manager/releases), then put it on your `PATH`:

```bash
# Linux / macOS (amd64 shown; use arm64 on Apple Silicon or arm64 Linux)
chmod +x chmm-linux-amd64
sudo mv chmm-linux-amd64 /usr/local/bin/chmm
chmm --version
```

On Windows, download `chmm-windows-amd64.exe` (or `chmm-windows-arm64.exe`), rename it to `chmm.exe`, and place it in a directory on your `PATH`.

The Chronospp CLI checks for `chmm` when it starts and installs the latest release automatically if it is missing. Chronospp's Windows MSI/portable ZIP and Linux deb packages also bundle `chmm`, so a normal Chronospp installation includes the model manager.

To build from source instead:

```bash
git clone https://github.com/polear234/chronospp-model-manager.git
cd chronospp-model-manager
go build -trimpath -ldflags "-s -w -X main.version=0.2.0" -o chmm ./cmd/chmm
./chmm --version
```

## Usage

Install a package by name from the repository, from a URL, or from a local file:

```bash
chmm --install string
chmm --install https://example.com/mypkg.chm
chmm --install ./mypkg.chm
```

Manage the installed packages:

```bash
chmm --list                 # list installed packages
chmm --update               # update every installed package
chmm --update string        # update one package
chmm --remove string        # remove a package
```

Inspect the repository without installing anything:

```bash
chmm --search json          # list repository packages matching "json"
chmm --info string          # show details and bundled descriptions
```

The same operations work as subcommands:

```bash
chmm install string
chmm list
chmm remove string
```

### Commands and options

| Command | What it does |
|---|---|
| `chmm --install <target>` | Install a package by name, URL, or local `.chm` path |
| `chmm --remove <name>` | Remove an installed package |
| `chmm --update [name]` | Update one package, or all packages when `name` is omitted |
| `chmm --list` | List installed packages with version, import name, and source |
| `chmm --search [keyword]` | Search repository package names |
| `chmm --info <name>` | Show installed or repository package details |
| `chmm --version` | Print the `chmm` version |
| `chmm --help` | Show command help |

## Package format

A `.chm` file is a ZIP archive (legacy tar.gz archives are also accepted) whose root contains `chm.json`:

```json
{
  "name": "mypkg",
  "import": "mypkg",
  "version": [1, 0, 0],
  "main": ["main/mypkg.chpp"],
  "requires": ["json"],
  "descriptions": ["README.md"]
}
```

| Field | Required | Purpose |
|---|---|---|
| `name` | Yes | Package name used by `--remove`, `--update`, and the repository |
| `import` | Yes | Module name and install directory under `~/.chronos/packages/` |
| `version` | No | Integer array such as `[1, 0, 0]`, or a legacy string |
| `main` | Recommended | Entry file path(s); the first entry is the import entry. Defaults to `index.chpp`, `index.chr`, or `index.px` if present |
| `requires` | No | Package-name array, or an object mapping names to version constraints |
| `descriptions` | No | Markdown files listed and printed by `chmm --info` |

Version constraints accept exact versions plus `!=`, `>=`, `<=`, `>`, `<`, `=`, `^`, and `~`. Multiple constraints can be joined with spaces (all must match) or `||` (either branch may match).

## Package locations and environment

Installed packages live in `~/.chronos/packages/<import>`. Override the defaults with these environment variables:

| Variable | Purpose |
|---|---|
| `CHMM_PACKAGES_DIR` | Override the package installation directory |
| `CHMM_REPO` | Override the package repository (`owner/repo`; comma-separated repositories are accepted) |
| `CHMM_GITHUB_API` | Override the GitHub API base URL used for repository requests |

The default package repository is [polear234/chronospp-packages](https://github.com/polear234/chronospp-packages), with [polear234/chronos-packages](https://github.com/polear234/chronos-packages) as a fallback.

## Development

The project uses only the Go standard library and requires Go 1.21 or newer.

```bash
go test ./...
go vet ./...
go build -o chmm ./cmd/chmm
make dist                  # build all six release binaries into dist/
```

## License

[MIT](LICENSE) — you can use, modify, and redistribute this project, including commercially, as long as the copyright and permission notice are included.

---

<p align="center">
  Built by <a href="https://github.com/polear234">@polear234</a> and the Chronos Contributors
</p>
