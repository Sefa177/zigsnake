🐍 ZigSnake

A lightweight Snake game written in Zig, playable directly in your Linux terminal.
✨ Features

    WASD controls

    Arrow key support

    Random food spawning

    Score tracking

    Increasing difficulty as your score grows

    Colored terminal interface

    Restart after Game Over

🛠️ Requirements

    Linux

    Zig compiler

    A terminal that supports ANSI escape sequences

🚀 Build

Clone the repository:

git clone https://github.com/Sefa177/zigsnake.git
cd zigsnake

Compile:

zig build-exe src/main.zig -O ReleaseFast -lc -femit-bin=zigsnake

Run:

./zigsnake

🎮 Controls

Key

Action

W / ↑

Move up

A / ←

Move left

S / ↓

Move down

D / →

Move right

R

Restart after Game Over

Q

Quit after Game Over

📦 Version

v0.3.0 — Color Edition

📄 License

MIT License
