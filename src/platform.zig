const builtin = @import("builtin");

extern "c" fn system(command: [*:0]const u8) c_int;
extern "c" fn read(fd: c_int, buffer: [*]u8, count: usize) isize;
extern "c" fn usleep(usec: c_uint) c_int;

extern "c" fn _kbhit() c_int;
extern "c" fn _getch() c_int;

extern "kernel32" fn Sleep(milliseconds: u32) callconv(.winapi) void;

pub fn initTerminal() void {
    if (builtin.os.tag == .windows) return;

    _ = system("stty -echo -icanon min 0 time 0");
    _ = system("stty -ixon");
}

pub fn restoreTerminal() void {
    if (builtin.os.tag == .windows) return;

    _ = system("stty sane");
}

pub fn sleepMs(milliseconds: u32) void {
    if (builtin.os.tag == .windows) {
        Sleep(milliseconds);
    } else {
        _ = usleep(milliseconds * 1000);
    }
}

pub fn readKey() ?u8 {
    if (builtin.os.tag == .windows) {
        if (_kbhit() == 0) return null;

        const key = _getch();

        if (key == 0 or key == 224) {
            const arrow = _getch();

            return switch (arrow) {
                72 => 'w',
                80 => 's',
                75 => 'a',
                77 => 'd',
                else => null,
            };
        }

        return @intCast(key);
    }

    var input: [3]u8 = undefined;
    const bytes = read(0, input[0..1].ptr, 1);

    if (bytes <= 0) return null;

    if (input[0] == 27) {
        sleepMs(1);

        if (read(0, input[1..3].ptr, 2) == 2) {
            if (input[1] == '[') {
                return switch (input[2]) {
                    'A' => 'w',
                    'B' => 's',
                    'C' => 'd',
                    'D' => 'a',
                    else => null,
                };
            }
        }

        return null;
    }

    return input[0];
}
