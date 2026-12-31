# popcat-cli

An ASCII cat that opens and closes its mouth in your terminal.
Run `popcat` and press **Ctrl+C** to stop. A terminal at least 50 columns
wide and 28 lines tall gives the cat room to move.

## Download

Choose a file from [GitHub Releases](https://github.com/miniprime1/popcat-cli/releases).
The command is `popcat` on every platform.

### Debian and Ubuntu

Run `dpkg --print-architecture` to see which package to download.
Choose `_amd64.deb` for Intel or AMD 64-bit systems and `_arm64.deb` for
64-bit ARM. From the folder with the downloaded package, run the following
commands with the version number from the filename.

```sh
sudo apt install "./popcat-cli_1.0.0_$(dpkg --print-architecture).deb"
popcat
```

The package installs `/usr/bin/popcat`. If you've used an older release,
check `command -v popcat` for a previous copy in `/usr/local/bin`.

### Portable executables

The single `popcat-cli-<version>-executables.zip` archive contains every
platform. Extract it, open a terminal in the extracted folder and run
the command for your system.

| System | CPU | Command |
| --- | --- | --- |
| macOS 11+ | Apple silicon or Intel | `./macos/popcat` |
| Linux | x86-64 | `./linux/x86_64/popcat` |
| Linux | ARM64 | `./linux/arm64/popcat` |
| Windows (PowerShell) | x86-64 | `.\windows\x86_64\popcat.exe` |
| Windows (PowerShell) | ARM64 | `.\windows\arm64\popcat.exe` |
| Windows (PowerShell) | 32-bit x86 | `.\windows\x86\popcat.exe` |

macOS selects the native architecture automatically. The Linux binaries
use glibc 2.17 or later and the `clear` command. To run `popcat` from any
directory, add the folder containing your executable to `PATH`.

## Build from source

For a local build, use a C compiler and Make.

```sh
git clone https://github.com/miniprime1/popcat-cli.git
cd popcat-cli
make
./popcat
```

On Windows, run `cl /O2 main.c /Fe:popcat.exe` in a Visual Studio
Developer Command Prompt.

## Build release files

For all three files, use macOS with Xcode Command Line Tools, Zig 0.15.2,
`zip` and `dpkg-deb`. Zig provides the Linux and Windows cross-compilers.

```sh
brew install zig@0.15 dpkg
export PATH="$(brew --prefix zig@0.15)/bin:$PATH"
make release VERSION=1.0.0
```

The output in `dist/` contains one ZIP and two Debian packages. Use
`make zip` for the ZIP alone, or `make deb` for both packages. The latter
also works on Linux with Make, Zig and `dpkg-deb`. None of these commands
publish files or change existing GitHub releases.

Packaged by Kyumin Nam. Released under the [MIT License](license.txt).
