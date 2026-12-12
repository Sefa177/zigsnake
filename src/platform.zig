const builtin = @import("builtin");
const std = @import("std");

extern "c" fn system(command: [*:0]const u8) c_int;
extern "c" fn read(fd: c_int, buffer: [*]u8, count: usize) isize;
extern "c" fn usleep(usec: c_uint) c_int;
extern "c" fn _kbhit() c_int;
extern "c" fn _getch() c_int;

const HANDLE = ?*anyopaque;
const COORD = extern struct { X: i16, Y: i16 };

extern "kernel32" fn Sleep(milliseconds: u32) callconv(.winapi) void;
extern "kernel32" fn GetStdHandle(handle: u32) callconv(.winapi) HANDLE;
extern "kernel32" fn GetConsoleMode(handle: HANDLE, mode: *u32) callconv(.winapi) i32;
extern "kernel32" fn SetConsoleMode(handle: HANDLE, mode: u32) callconv(.winapi) i32;
extern "kernel32" fn SetConsoleCursorPosition(handle: HANDLE, position: COORD) callconv(.winapi) i32;
extern "kernel32" fn SetConsoleTextAttribute(handle: HANDLE, attributes: u16) callconv(.winapi) i32;
extern "kernel32" fn FillConsoleOutputCharacterA(handle: HANDLE, character: u8, length: u32, position: COORD, written: *u32) callconv(.winapi) i32;

const STD_INPUT_HANDLE: u32 = @bitCast(@as(i32, -10));
const STD_ERROR_HANDLE: u32 = @bitCast(@as(i32, -12));
var input_handle: HANDLE = null;
var output_handle: HANDLE = null;
var old_input_mode: u32 = 0;
var saved_input_mode = false;

pub const Color = enum { reset, green, bright_green, red, yellow, cyan };

pub fn initTerminal() void {
    if (builtin.os.tag == .windows) {
        input_handle = GetStdHandle(STD_INPUT_HANDLE);
        output_handle = GetStdHandle(STD_ERROR_HANDLE);
        if (GetConsoleMode(input_handle, &old_input_mode) != 0) {
            saved_input_mode = true;
            _ = SetConsoleMode(input_handle, old_input_mode & ~@as(u32, 0x0002 | 0x0004));
        }
        return;
    }
    _ = system("stty -echo -icanon min 0 time 0");
    _ = system("stty -ixon");
}

pub fn restoreTerminal() void {
    if (builtin.os.tag == .windows) {
        if (saved_input_mode) _ = SetConsoleMode(input_handle, old_input_mode);
        setColor(.reset);
        return;
    }
    _ = system("stty sane");
    setColor(.reset);
}

pub fn clearScreen() void {
    if (builtin.os.tag == .windows) {
        var written: u32 = 0;
        _ = FillConsoleOutputCharacterA(output_handle, ' ', 4000, .{ .X = 0, .Y = 0 }, &written);
        _ = SetConsoleCursorPosition(output_handle, .{ .X = 0, .Y = 0 });
    } else {
        std.debug.print("\x1b[2J\x1b[H", .{});
    }
}

pub fn setColor(color: Color) void {
    if (builtin.os.tag == .windows) {
        const attr: u16 = switch (color) {
            .reset => 7, .green => 2, .bright_green => 10,
            .red => 12, .yellow => 14, .cyan => 11,
        };
        _ = SetConsoleTextAttribute(output_handle, attr);
    } else {
        const seq: []const u8 = switch (color) {
            .reset => "\x1b[0m", .green => "\x1b[32m",
            .bright_green => "\x1b[92m", .red => "\x1b[91m",
            .yellow => "\x1b[93m", .cyan => "\x1b[96m",
        };
        std.debug.print("{s}", .{seq});
    }
}

pub fn sleepMs(milliseconds: u32) void {
    if (builtin.os.tag == .windows) Sleep(milliseconds) else _ = usleep(milliseconds * 1000);
}

pub fn readKey() ?u8 {
    if (builtin.os.tag == .windows) {
        if (_kbhit() == 0) return null;
        const key = _getch();
        if (key == 0 or key == 224) {
            return switch (_getch()) { 72 => 'w', 80 => 's', 75 => 'a', 77 => 'd', else => null };
        }
        return @intCast(key);
    }
    var input: [3]u8 = undefined;
    const bytes = read(0, input[0..1].ptr, 1);
    if (bytes <= 0) return null;
    if (input[0] == 27) {
        sleepMs(1);
        if (read(0, input[1..3].ptr, 2) == 2 and input[1] == '[') {
            return switch (input[2]) { 'A' => 'w', 'B' => 's', 'C' => 'd', 'D' => 'a', else => null };
        }
        return null;
    }
    return input[0];
}
