# Clang + PSP (No PSPSDK)

A simple demo using clang and a linker script to generate PSP executables.

Yes, it's vibecoded.

# Getting started:


1. Clone [Zig-PSP](https://github.com/zPSP-Dev/Zig-PSP)
2. Clone **this** repo in the same folder where Zig-PSP is.
3. Download zig prebuilt binary: https://ziglang.org/download/ & extract the contents.
4. Copy the contents of the `lib` folder into `~/.local/lib` and put `zig` in `~/.local/bin`
5. `cd Zig-PSP && zig build tools -Doptimize=ReleaseFast`
6. run `./build.sh` from this repo. you will need to install `lld` linker and `clang`
7. Run the `EBOOT.PBP` file using PPSSPP emulator. You can get the AppImage from [here](https://github.com/hrydgard/ppsspp/releases/tag/v2.0)


I have not tested this on a real PSP, but it probably, maybe, likely, hopefully works.

**sue me** :D
