const std = @import("std");
const builtin = @import("builtin");

pub fn build(b: *std.Build) !void {
    const optimize = b.standardOptimizeOption(.{
        .preferred_optimize_mode = .ReleaseSafe,
    });

    const asm_file = b.option(
        []const u8,
        "asm",
        "The path to your shitty assembly source file",
    ) orelse "src/shellcode.plain.S";

    const sc_entry = b.option(
        []const u8,
        "entry",
        "That magic symbol - so much entry",
    ) orelse "_magic";
    const asm_path = b.path(asm_file);

    const ld_path = b.path("linker.ld");

    // build an elf file for gdb/execution
    const standalone_elf = b.addExecutable(.{
        .name = "standalone",
        .linkage = .static,
        .root_module = b.createModule(.{
            .root_source_file = null,
            .target = b.resolveTargetQuery(.{
                .cpu_arch = .x86_64,
                .os_tag = .linux,
                .abi = .none,
            }),
            .optimize = optimize,
            .pic = true,
        }),
    });
    standalone_elf.entry = .{
        .symbol_name = sc_entry,
    };
    standalone_elf.root_module.addCMacro("ENTRY", sc_entry); // wow, C was of use
    standalone_elf.root_module.addAssemblyFile(asm_path);
    try standalone_elf.step.addWatchInput(asm_path); // ensure `zig build run --watch` works as expected
    b.installArtifact(standalone_elf);

    const sc_elf = b.addExecutable(.{
        .name = "shellcode.elf",
        .root_module = b.createModule(.{
            .root_source_file = null,
            .target = b.resolveTargetQuery(.{
                .cpu_arch = .x86_64,
                .os_tag = .freestanding,
                .abi = .none,
            }),
            .optimize = optimize,
            .pic = true,
        }),
    });
    sc_elf.root_module.addCMacro("ENTRY", sc_entry); // wow, C was of use
    sc_elf.entry = .{
        .symbol_name = sc_entry,
    };
    sc_elf.root_module.addAssemblyFile(asm_path);
    sc_elf.setLinkerScript(ld_path);

    try sc_elf.step.addWatchInput(asm_path); // ensure `zig build run --watch` works as expected
    try sc_elf.step.addWatchInput(ld_path); // ensure `zig build run --watch` works as expected

    // yeah...just objdump...not sure how else todo - parse and rip out elf .text section - use stdlib ldd api?
    const bin = sc_elf.addObjCopy(.{ .format = .bin });
    const install_bin = b.addInstallBinFile(
        bin.getOutput(),
        "shellcode.bin",
    );
    b.getInstallStep().dependOn(&install_bin.step);

    // because I'm lazy...a runner
    const runner = b.addExecutable(.{
        .name = "runner",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/runner.zig"),
            .target = b.graph.host,
            .optimize = optimize,
        }),
    });
    b.installArtifact(runner);

    // ensure zig build run - executes the runner.zig (could have targeted the standalone...but w/e...)
    const run_cmd = b.addRunArtifact(standalone_elf);
    // const run_cmd = b.addRunArtifact(runner); // could be a runner, but I like to standalone
    // run_cmd.addFileArg(bin.getOutput());
    // run_cmd.step.dependOn(&install_bin.step);
    run_cmd.step.dependOn(&standalone_elf.step);

    const run_step = b.step("run", "Standalone eats that sexy shellcode");
    run_step.dependOn(&run_cmd.step);
}

comptime {
    const required_zig = "0.16.0";
    const current_zig = builtin.zig_version;
    const min_zig = std.SemanticVersion.parse(required_zig) catch unreachable;
    if (current_zig.order(min_zig) == .lt) {
        const error_message =
            \\Sorry, it looks like your version of zig is too old :-(
            \\
            \\Please download from:
            \\  https://ziglang.org/download/
            \\
            \\
        ;
        @compileError(std.fmt.comptimePrint(error_message, .{min_zig}));
    }
}
