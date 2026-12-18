const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    const args = try init.minimal.args.toSlice(arena);
    if (args.len < 2) {
        std.debug.print("Usage: {s} <path/to/payload.bin>\n", .{args[0]});
        std.process.exit(1);
    }

    const bin_path = args[1];

    const payload = try std.Io.Dir.cwd().readFileAlloc(
        io,
        bin_path,
        arena,
        .limited(16 * 1024 * 1024), // 16MB
    );
    if (payload.len == 0) return error.EmptyPayload;

    const mem = try std.posix.mmap(
        null,
        payload.len,
        .{
            .READ = true,
            .WRITE = true,
            .EXEC = true,
        },
        .{
            .TYPE = .PRIVATE,
            .ANONYMOUS = true,
        },
        -1,
        0,
    );
    defer std.posix.munmap(mem);

    @memcpy(
        mem[0..payload.len],
        payload,
    );

    const entry: *const fn () callconv(.c) void = @ptrCast(mem.ptr);

    entry();
}
