/* Plain C, no libc, no PSPSDK: prints to the PSP screen. */
typedef unsigned int u32;

int  sceKernelCreateThread(const char *name, int (*entry)(unsigned, void *),
                           int prio, int stack, u32 attr, void *opt);
int  sceKernelStartThread(int thid, unsigned argc, void *argv);
int  sceKernelCreateCallback(const char *name, int (*fn)(int, int, void *), void *arg);
int  sceKernelRegisterExitCallback(int cbid);
void sceKernelExitGame(void);
int  sceDisplaySetMode(int mode, int w, int h);
int  sceDisplaySetFrameBuf(void *fb, int stride, int pixfmt, int sync);
int  sceDisplayWaitVblankStartCB(void);

void gfx_clear(volatile u32 *fb, u32 color);
void gfx_text(volatile u32 *fb, int x, int y, const char *s, u32 color, int scale);
void gfx_uint(volatile u32 *fb, int x, int y, u32 v, u32 color, int scale);

#define VRAM_PHYS   0x04000000u
#define VRAM_UNCACHED ((volatile u32 *)0x44000000u)   /* uncached mirror: no cache flushing needed */
#define RGB(r,g,b)  (0xFF000000u | ((b) << 16) | ((g) << 8) | (r))   /* pixel format 3 = ABGR8888 */

static int exit_cb(int a, int b, void *c) { sceKernelExitGame(); return 0; }

static int main_thread(unsigned args, void *argp)
{
    /* HOME button -> exit */
    sceKernelRegisterExitCallback(sceKernelCreateCallback("exit", exit_cb, 0));

    sceDisplaySetMode(0, 480, 272);
    sceDisplaySetFrameBuf((void *)VRAM_UNCACHED, 512, 3 /* 8888 */, 1 /* next vblank */);

    volatile u32 *fb = VRAM_UNCACHED;
    gfx_clear(fb, RGB(0, 0, 40));
    gfx_text(fb, 16, 16, "Hello from plain C!", RGB(255, 255, 255), 3);
    gfx_text(fb, 16, 56, "clang -> lld -> zPRXGen -> EBOOT.PBP", RGB(120, 200, 255), 1);
    gfx_text(fb, 16, 72, "No PSPSDK, no libc.", RGB(120, 255, 160), 1);
    gfx_text(fb, 16, 120, "frames:", RGB(255, 220, 0), 2);

    for (u32 frame = 0;; frame++) {
        /* repaint the counter area, then draw the number */
        for (int y = 120; y < 136; y++)
            for (int x = 140; x < 300; x++) fb[y * 512 + x] = RGB(0, 0, 40);
        gfx_uint(fb, 140, 120, frame, RGB(255, 220, 0), 2);
        sceDisplayWaitVblankStartCB();      /* ~60 Hz, also services the exit callback */
    }
    return 0;
}

/* Don't block the loader: start a thread and return. */
int module_start(unsigned argc, void *argv)
{
    int t = sceKernelCreateThread("main", main_thread, 0x20, 0x10000, 0x80000000u, 0);
    if (t >= 0) sceKernelStartThread(t, 0, 0);
    return 0;
}
