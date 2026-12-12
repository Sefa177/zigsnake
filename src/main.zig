const platform = @import("platform.zig");
const std = @import("std");

extern "c" fn rand() c_int;
extern "c" fn srand(seed: c_uint) void;
extern "c" fn time(timer: ?*i64) i64;

const WIDTH: usize = 30;
const HEIGHT: usize = 12;
const MAX_SNAKE: usize = WIDTH * HEIGHT;

const Point = struct {
    x: usize,
    y: usize,
};

const Color = struct {
    const reset = "\x1b[0m";
    const green = "\x1b[32m";
    const bright_green = "\x1b[92m";
    const red = "\x1b[91m";
    const yellow = "\x1b[93m";
    const cyan = "\x1b[96m";
    const white = "\x1b[97m";
    const gray = "\x1b[90m";
};

fn occupied(snake: *const [MAX_SNAKE]Point, length: usize, p: Point) bool {
    for (snake[0..length]) |segment| {
        if (segment.x == p.x and segment.y == p.y) {
            return true;
        }
    }
    return false;
}

fn spawnFood(snake: *const [MAX_SNAKE]Point, length: usize) Point {
    while (true) {
        const x: usize = @as(usize, @intCast(rand())) % (WIDTH - 2) + 1;
        const y: usize = @as(usize, @intCast(rand())) % (HEIGHT - 2) + 1;

        const food = Point{ .x = x, .y = y };

        if (!occupied(snake, length, food)) {
            return food;
        }
    }
}

fn render(snake: *const [MAX_SNAKE]Point, length: usize, food: Point, score: usize) void {
    std.debug.print("\x1b[2J\x1b[H", .{});

    std.debug.print(
        "{s}  ZIGSNAKE v0.3 {s}|{s} COLOR EDITION {s}\n\n",
        .{ Color.cyan, Color.yellow, Color.bright_green, Color.reset },
    );

    var y: usize = 0;
    while (y < HEIGHT) : (y += 1) {
        var x: usize = 0;

        while (x < WIDTH) : (x += 1) {
            if (y == 0 or y == HEIGHT - 1 or x == 0 or x == WIDTH - 1) {
                std.debug.print("{s}#{s}", .{ Color.cyan, Color.reset });
                continue;
            }

            if (x == snake[0].x and y == snake[0].y) {
                std.debug.print("{s}@{s}", .{ Color.bright_green, Color.reset });
                continue;
            }

            var found = false;

            for (snake[1..length]) |segment| {
                if (segment.x == x and segment.y == y) {
                    std.debug.print("{s}o{s}", .{ Color.green, Color.reset });
                    found = true;
                    break;
                }
            }

            if (found) continue;

            if (x == food.x and y == food.y) {
                std.debug.print("{s}*{s}", .{ Color.red, Color.reset });
            } else {
                std.debug.print(" ", .{});
            }
        }

        std.debug.print("\n", .{});
    }

    std.debug.print(
        "\n  {s}Score: {d}{s}  |  {s}WASD / Arrows: Move{s}  |  {s}Q: Quit{s}\n",
        .{
            Color.yellow, score, Color.reset,
            Color.cyan, Color.reset,
            Color.red, Color.reset,
        },
    );
}

pub fn main() void {
    platform.initTerminal();
    defer platform.restoreTerminal();

    

    srand(@intCast(time(null)));

    game: while (true) {
        var snake: [MAX_SNAKE]Point = undefined;
        var length: usize = 4;

        snake[0] = .{ .x = 8, .y = 5 };
        snake[1] = .{ .x = 7, .y = 5 };
        snake[2] = .{ .x = 6, .y = 5 };
        snake[3] = .{ .x = 5, .y = 5 };

        var dx: i32 = 1;
        var dy: i32 = 0;

        var food = spawnFood(&snake, length);
        var score: usize = 0;
        var running = true;

        while (running) {
            if (platform.readKey()) |key| {
                switch (key) {
                    'w', 'W' => {
                        if (dy != 1) {
                            dx = 0;
                            dy = -1;
                        }
                    },
                    's', 'S' => {
                        if (dy != -1) {
                            dx = 0;
                            dy = 1;
                        }
                    },
                    'a', 'A' => {
                        if (dx != 1) {
                            dx = -1;
                            dy = 0;
                        }
                    },
                    'd', 'D' => {
                        if (dx != -1) {
                            dx = 1;
                            dy = 0;
                        }
                    },
                    'q', 'Q' => running = false,
                    else => {},
                }
            }

            if (!running) break;

            const head = snake[0];

            const nx = @as(i32, @intCast(head.x)) + dx;
            const ny = @as(i32, @intCast(head.y)) + dy;

            if (nx <= 0 or ny <= 0 or
                nx >= WIDTH - 1 or ny >= HEIGHT - 1)
            {
                break;
            }

            const new_head = Point{
                .x = @intCast(nx),
                .y = @intCast(ny),
            };

            const growing = new_head.x == food.x and new_head.y == food.y;

            var collision = false;
            const collision_limit = if (growing) length else length - 1;

            for (snake[0..collision_limit]) |segment| {
                if (segment.x == new_head.x and segment.y == new_head.y) {
                    collision = true;
                    break;
                }
            }

            if (collision) break;

            if (growing) {
                score += 10;

                if (length < MAX_SNAKE) {
                    length += 1;
                }

                food = spawnFood(&snake, length - 1);
            }

            var i = length - 1;
            while (i > 0) : (i -= 1) {
                snake[i] = snake[i - 1];
            }

            snake[0] = new_head;

            render(&snake, length, food, score);

            const reduction: c_uint = @intCast(@min(score * 1000, 100000));
const delay: c_uint = 150000 - reduction;

            platform.sleepMs(delay / 1000);
        }

        if (running) {
            std.debug.print(
                "\n\n  {s}GAME OVER!{s} Final score: {s}{d}{s}\n",
                .{ Color.red, Color.reset, Color.yellow, score, Color.reset },
            );
        } else {
            std.debug.print("\n  {s}GAME EXITED.{s}\n", .{ Color.cyan, Color.reset });
            break :game;
        }

        std.debug.print(
            "\n  {s}R{s} - Restart    {s}Q{s} - Quit\n",
            .{ Color.green, Color.reset, Color.red, Color.reset },
        );

        while (true) {
            if (platform.readKey()) |pressed| {
                switch (pressed) {
                    'r', 'R' => continue :game,
                    'q', 'Q' => break :game,
                    else => {},
                }
            }

            platform.sleepMs(10);
        }
    }
}

