set disassembly-flavor intel
set pagination off

file ./zig-out/bin/standalone

starti

x/15i $rip
info registers rax rdi rsi rdx rsp rip
