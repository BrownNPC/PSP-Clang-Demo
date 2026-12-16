/* Minimal PSP module header + import stubs, ported from Zig-PSP's
 * src/utils/module.zig and src/c/macro.zig */
    .set noreorder
    .data
    .globl module_info
    .globl __syslib_exports
    .globl __library_exports

/* --- sentinel words the linker script keeps in order --- */
    .section .lib.ent.top, "a", @progbits
    .align 2
    .word 0
__lib_ent_top:
    .section .lib.ent.btm, "a", @progbits
    .align 2
__lib_ent_bottom:
    .word 0
    .section .lib.stub.top, "a", @progbits
    .align 2
    .word 0
__lib_stub_top:
    .section .lib.stub.btm, "a", @progbits
    .align 2
__lib_stub_bottom:
    .word 0

/* --- export table: tells the loader where module_start / module_info are --- */
    .section .rodata.sceResident, "a", @progbits
__syslib_exports:
    .word 0xD632ACDB          /* NID: module_start */
    .word 0xF01D73A7          /* NID: module_info  */
    .word module_start
    .word module_info

    .section .lib.ent, "a", @progbits
__library_exports:
    .word 0
    .hword 0
    .hword 0x8000             /* syslib flag */
    .byte 4
    .byte 1
    .hword 1
    .word __syslib_exports

/* --- sceModuleInfo (27-byte name) --- */
    .section .rodata.sceModuleInfo, "a", @progbits
    .align 5
module_info:
    .hword 0                  /* attributes: user mode */
    .byte 1, 0                /* version major, minor */
    .ascii "CHello"
    .space 27-6
    .byte 0
    .word _gp
    .word __lib_ent_top
    .word __lib_ent_bottom
    .word __lib_stub_top
    .word __lib_stub_bottom

/* --- imports ---------------------------------------------------------- */
.macro IMPORT_MODULE name, count
    .section .rodata.sceResident, "a"
__stub_modulestr_\name:
    .asciz "\name"
    .align 2
    .section .lib.stub, "a", @progbits
    .global __stub_module_\name
__stub_module_\name:
    .word __stub_modulestr_\name
    .word 0x40010000          /* flags|version */
    .hword 0x5                /* entry size in words */
    .hword \count             /* number of imported functions */
    .word __stub_idtable_\name
    .word __stub_text_\name
    .section .rodata.sceNid, "a"
__stub_idtable_\name:
    .section .sceStub.text, "ax", @progbits
__stub_text_\name:
.endm

.macro IMPORT_FUNC name, nid
    .section .sceStub.text, "ax", @progbits
    .globl \name
    .type  \name, @function
    .ent   \name, 0
\name:
    jr $ra
    nop
    .end   \name
    .size  \name, .-\name
    .section .rodata.sceNid, "a"
    .word \nid
.endm

IMPORT_MODULE IoFileMgrForUser, 1
IMPORT_FUNC   sceIoWrite, 0x42EC03AC

IMPORT_MODULE LoadExecForUser, 2
IMPORT_FUNC   sceKernelExitGame, 0x05572A5F
IMPORT_FUNC   sceKernelRegisterExitCallback, 0x4AC57943

IMPORT_MODULE ThreadManForUser, 3
IMPORT_FUNC   sceKernelCreateThread_stub, 0x446D8DE6
IMPORT_FUNC   sceKernelStartThread, 0xF475845D
IMPORT_FUNC   sceKernelCreateCallback, 0xE81CAF8F

IMPORT_MODULE sceDisplay, 3
IMPORT_FUNC   sceDisplaySetMode, 0x0E20F177
IMPORT_FUNC   sceDisplaySetFrameBuf, 0x289D82FE
IMPORT_FUNC   sceDisplayWaitVblankStartCB, 0x46F186C3

/* --- sceKernelCreateThread has 6 args. The PSP syscall ABI passes args 5+
 *     in $t0,$t1 (not on the stack like o32), so C callers go through this. --- */
    .text
    .globl sceKernelCreateThread
    .type  sceKernelCreateThread, @function
sceKernelCreateThread:
    lw   $t0, 16($sp)
    lw   $t1, 20($sp)
    j    sceKernelCreateThread_stub
    nop
    .size sceKernelCreateThread, .-sceKernelCreateThread

/* --- 8x8 font: 96 glyphs (ASCII 32..127), 8 bytes each, MSB = left pixel --- */
    .section .rodata, "a"
    .globl msxfont
msxfont:
    .incbin "msxfont.bin"
