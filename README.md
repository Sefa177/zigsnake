# 🐍 ZigSnake

A lightweight, cross-platform Snake game written in Zig. Play directly in your terminal on Linux or Windows.

## ✨ Features

- WASD controls
- Arrow key support
- Random food spawning
- Score tracking
- Increasing difficulty as your score grows
- Colored terminal interface
- Restart after Game Over

## 🛠️ Requirements

### To play

- Linux terminal or Windows console
- No Zig compiler is needed when using a prebuilt release binary.

Download the build for your operating system from [GitHub Releases](https://github.com/Sefa177/zigsnake/releases).

### To build from source

- [Zig](https://ziglang.org/) compiler

## 🚀 Build

Clone the repository:

```bash
git clone https://github.com/Sefa177/zigsnake.git
cd zigsnake
```

### Linux

Compile:

```bash
zig build-exe src/main.zig -O ReleaseFast -lc -femit-bin=zigsnake-linux-x86_64
```

Run:

```bash
./zigsnake-linux-x86_64
```

### Windows

Compile from Windows or cross-compile from Linux:

```bash
zig build-exe src/main.zig -O ReleaseFast -target x86_64-windows-gnu -lc -femit-bin=zigsnake-windows-x86_64.exe
```

Run the executable in a Windows console.

### Running the Windows build with Wine

Use `wineconsole` to provide a Windows console:

```bash
wineconsole ./zigsnake-windows-x86_64.exe
```

The regular `wine` command may not provide the console behavior this game expects.

## 🎮 Controls

| Key | Action |
|---|---|
| W / ↑ | Move up |
| A / ← | Move left |
| S / ↓ | Move down |
| D / → | Move right |
| R | Restart after Game Over |
| Q | Quit |

## 📦 Version

v0.3.0 — Cross-platform console edition

## 📄 License

[MIT License](LICENSE)
