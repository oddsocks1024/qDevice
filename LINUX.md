# Building Q-Device on Linux

Q-Device can be cross-compiled on Linux using [vamos](https://github.com/cnvogelg/amitools) (Virtual AmigaOS) and the EVO Amiga E compiler.

## Prerequisites

Install the required tools:

```bash
# Python 3 and pip
sudo apt install python3 python3-pip

# lha archive tool
sudo apt install lha

# Install amitools (provides vamos)
pip install amitools
```

**Note**: vamos requires a patch to support `graphics.library` (needed by E runtime). See the amitools repository for details or use a patched version.

## Setting up the Toolchain

The Makefile can automatically download and set up the E compiler toolchain from Aminet:

```bash
make toolchain
```

This downloads and extracts:
- **EVO** - Amiga E compiler (from `dev/e/evo.lha`)
- **AmiTCP modules** - TCP/IP support for E (from `dev/e/AmiTCP_beta.lha`)
- **BetterString** - MUI custom class module (from `dev/e/BetterString_E.lha`)
- **MUI 3.8 dev** - MUI development modules (from `dev/mui/mui38dev-E.lha`)
- **MiamiSDK** - BSD socket library support (from `comm/tcp/MiamiSDK211.lha`)

The toolchain is installed to the `E/` directory.

## Building

Once the toolchain is set up:

```bash
make
```

This compiles all modules and produces `src/Q-Device`.

## Makefile Targets

| Target | Description |
|--------|-------------|
| `make` | Build Q-Device |
| `make clean` | Remove compiled modules and binary |
| `make toolchain` | Download and set up E compiler toolchain |
| `make toolchain-clean` | Remove entire `E/` directory |

## Directory Structure

After running `make toolchain`:

```
E/
├── EVO/
│   ├── Bin/           # EVO compiler binaries
│   ├── Modules/       # E modules
│   │   ├── AmiTCP/    # AmiTCP network modules
│   │   ├── libraries/ # MUI modules
│   │   ├── miami/     # Miami socket modules
│   │   └── mui/       # MUI custom class modules
│   └── ...
└── MiamiSDK/          # Miami SDK (FD files, docs)
```

## Troubleshooting

### E programs produce no output

The E runtime requires `graphics.library` to initialize. If vamos doesn't have this library implemented, E programs will exit silently. A minimal stub implementation is sufficient - the E runtime just needs `OpenLibrary()` to return a non-zero base pointer.

### Module not found errors

Ensure the toolchain is set up (`make toolchain`) and that `EMODULES:` is correctly assigned in the vamos command. The Makefile handles this automatically.

### Path resolution issues with `*/` imports

The E compiler's `*/` module path prefix (parent directory) requires proper working directory setup. The Makefile handles this by setting `--cwd` appropriately for each compilation unit.
