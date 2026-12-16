#!/bin/sh
# Minimal PSP build: clang (C) -> lld (ELF) -> zPRXGen (PRX) -> zSFOTool + zPBPTool (EBOOT.PBP)
# TOOLS = dir holding zPRXGen/zSFOTool/zPBPTool (built via `zig build tools` in Zig-PSP)
set -e
TOOLS=${TOOLS:-../Zig-PSP/zig-out/bin}
CF="--target=mipsel-none-elf -mcpu=mips2 -msingle-float -mno-abicalls -fno-pic \
    -mno-check-zero-division -G0 -ffreestanding -fno-builtin -O2 -fno-asynchronous-unwind-tables"

clang $CF -c psp_crt.S -o psp_crt.o      # runs in this dir so .incbin finds msxfont.bin
clang $CF -c gfx.c  -o gfx.o
clang $CF -c main.c -o main.o
ld.lld -T linkfile.ld --emit-relocs -nostdlib -o app.elf psp_crt.o gfx.o main.o
$TOOLS/zPRXGen app.elf app.prx
$TOOLS/zSFOTool write "C Screen" PARAM.SFO
$TOOLS/zPBPTool pack EBOOT.PBP PARAM.SFO NULL NULL NULL NULL NULL app.prx NULL
echo "built: EBOOT.PBP ($(stat -c%s EBOOT.PBP) bytes)"
