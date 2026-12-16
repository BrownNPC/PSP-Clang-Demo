/* Pure drawing code: no PSP calls, so it can be tested on the host. */
typedef unsigned int u32;
extern const unsigned char msxfont[];   /* 96 glyphs * 8 bytes, ASCII 32.. */

#define SCR_W   480
#define SCR_H   272
#define STRIDE  512                     /* pixels per VRAM row */

void gfx_clear(volatile u32 *fb, u32 color)
{
    for (int y = 0; y < SCR_H; y++)
        for (int x = 0; x < SCR_W; x++)
            fb[y * STRIDE + x] = color;
}

void gfx_char(volatile u32 *fb, int cx, int cy, char ch, u32 color, int scale)
{
    if (ch < 32 || ch > 127) ch = '?';
    const unsigned char *g = &msxfont[(ch - 32) * 8];
    for (int row = 0; row < 8; row++)
        for (int col = 0; col < 8; col++)
            if (g[row] & (0x80 >> col))
                for (int dy = 0; dy < scale; dy++)
                    for (int dx = 0; dx < scale; dx++) {
                        int px = cx + col * scale + dx, py = cy + row * scale + dy;
                        if (px < SCR_W && py < SCR_H) fb[py * STRIDE + px] = color;
                    }
}

void gfx_text(volatile u32 *fb, int x, int y, const char *s, u32 color, int scale)
{
    for (; *s; s++, x += 8 * scale) gfx_char(fb, x, y, *s, color, scale);
}

/* decimal without libc */
void gfx_uint(volatile u32 *fb, int x, int y, u32 v, u32 color, int scale)
{
    char buf[11]; int n = 0;
    do { buf[n++] = '0' + v % 10; v /= 10; } while (v);
    for (int i = n - 1; i >= 0; i--, x += 8 * scale) gfx_char(fb, x, y, buf[i], color, scale);
}
