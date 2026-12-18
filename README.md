# Shellcode

A bit'o'foo to test shellcode out (and develop it quicker)!

## Usage

Pick a `.S` file to compile and execute.

```bash
zig build run -Dasm=src/shellcode.null.S
```

Work on a `.S` file.

```bash
zig build run --watch -Dasm=src/shellcode.plain.S
```

## Debugger

Because `GEF` rocks.

```bash
wget -O ~/.gdbinit-gef.py -q https://gef.blah.cat/py
echo source ~/.gdbinit-gef.py > ~/.gdbinit
```

And because it's nice to be able to...that's why...

```bash
gdb -x debug/standalone.gdb
```

### Ye'Good'ol'bastard'ye'ar C...

You must end your assembly files with a capital *S* otherwise the preprocessor will refuse - like the stub'ern'ol'fucker'i'tis - to expand the ENTRY...
