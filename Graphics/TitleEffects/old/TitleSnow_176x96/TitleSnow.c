//self contained
//Title screen halo only (no snow). 176x96 canvas (22 x 12 tiles), glow applies to the whole canvas.
//The function names are unchanged so TitleSnow.event keeps working.
typedef unsigned char  u8;
typedef unsigned short u16;
typedef signed short   s16;
typedef unsigned int   u32;

// use png2dmp lol
// The 176x96 image is stored as two 176x48 halves so each half fits in the 0x2000-byte generic buffer
// (one 176x96 image is 22*12*32 = 8448 bytes, which is 256 bytes too big).
extern const u8  TitleHaloGfxTop[]; //rows 0-5
extern const u8  TitleHaloGfxBot[]; //rows 6-11
extern const u16 TitleHaloPal[];    //palette of the top half (both halves must share the same palette)

//position it (176x96 at the bottom right corner of the 240x160 screen)
#define HALO_X            64
#define HALO_Y            64
#define HALO_TILE_BASE    0x220
#define HALO_PAL_ID       0x19
#define HALO_OAM_PRIO     0

#define HALO_TILES_W      22   // 176 / 8
#define HALO_HALF_ROWS    6    // 48 / 8 tile rows per half

#define HALO_STATE_OFFSET 0x2C // proc byte used as the loader state (this part of the proc is free)

#define ADDR_GENERIC_BUF  ((u8*)        0x02020188)

// vanilla funcs
#define DrawTitleSprites_Init_Orig  ((void (*)(void* proc))0x080C5431)
#define DrawTitleSprites_Loop_Orig  ((void (*)(void* proc))0x080C5441)
#define Decompress_Fn               ((void (*)(const void* src, void* dst))0x08012F51)
#define RegisterTileGraphics_Fn     ((void (*)(const void* src, void* dst, unsigned size))0x08002015)
#define CopyToPaletteBuffer_Fn      ((void (*)(const u16* src, unsigned offset, unsigned size))0x08000DB9)
#define EnablePaletteSync_Fn        ((void (*)(void))0x08001F95)
#define PushToHiOAM_Fn              ((void (*)(int x, int y, const void* objData, int tileBase))0x08002BB9)
#define SetColorEffectsParams_Fn    ((void (*)(int effect, int eva, int evb, int evy))0x08001EA1)
#define gSinLookupRaw               ((const s16*)0x080D751C)
#define gLCDIO_BLDCNT               (*(const u16*)0x030030BC) //gLCDIOBuffer + 0x3C

//make this semitransparent: EVERY piece has bit 10 (0x0400) set, so the whole 176x96 canvas glows.
//Nine pieces: top band 64x64, 64x64, 32x64, 16x32, 16x32 and bottom band 64x32, 64x32, 32x32, 16x32.
//attr2 is the tile offset: column + row * 32 (tile rows are 32 apart in sprite VRAM).
static const u16 sObj_Halo176x96[1 + 9 * 3] = {
    9,
    0x0400, 0xC000, 0x0000, // 64x64 at (0,0)
    0x0400, 0xC040, 0x0008, // 64x64 at (64,0)
    0x8400, 0xC080, 0x0010, // 32x64 at (128,0)
    0x8400, 0x80A0, 0x0014, // 16x32 at (160,0)
    0x8420, 0x80A0, 0x0094, // 16x32 at (160,32)
    0x4440, 0xC000, 0x0100, // 64x32 at (0,64)
    0x4440, 0xC040, 0x0108, // 64x32 at (64,64)
    0x0440, 0x8080, 0x0110, // 32x32 at (128,64)
    0x8440, 0x80A0, 0x0114, // 16x32 at (160,64)
};

//decompress one 176x48 half and queue its 6 tile rows into sprite VRAM
static void LoadHaloHalf(const u8* gfx, int firstRow) {
    u8* buf = ADDR_GENERIC_BUF;
    Decompress_Fn(gfx, buf);
    for (int row = 0; row < HALO_HALF_ROWS; row++) {
        RegisterTileGraphics_Fn(
            buf + (row * HALO_TILES_W * 32),
            (void*)(0x06014400 + ((firstRow + row) * 32 * 32)),
            HALO_TILES_W * 32
        );
    }
}

void TitleSnow_Init(void* proc) {
    DrawTitleSprites_Init_Orig(proc);

    LoadHaloHalf(TitleHaloGfxTop, 0);
    CopyToPaletteBuffer_Fn(TitleHaloPal, 0x20 * HALO_PAL_ID, 0x20);
    EnablePaletteSync_Fn();

    *((u8*)proc + HALO_STATE_OFFSET) = 0;
}

void TitleSnow_Loop(void* proc) {
    DrawTitleSprites_Loop_Orig(proc);

    u8* base = (u8*)proc;
    u8* state = base + HALO_STATE_OFFSET;

    //the queued tile copies read from the buffer later, so the bottom half is loaded a couple of frames
    //after the top half, once the top half has been copied to VRAM. The halo is not drawn until then.
    if (*state < 3) {
        if (*state == 2) {
            LoadHaloHalf(TitleHaloGfxBot, HALO_HALF_ROWS);
        }
        (*state)++;
        return;
    }

    int timer = *(u16*)(base + 0x4C);

    int haloAttr = HALO_TILE_BASE | (9 << 12) | (HALO_OAM_PRIO << 10);
    PushToHiOAM_Fn(HALO_X & 0x1FF, HALO_Y & 0xFF, sObj_Halo176x96, haloAttr);

    if ((gLCDIO_BLDCNT & 0x00C0) == 0x0040) {
        // 256 frames
        int s = gSinLookupRaw[(timer - 64) & 0xFF];
        int eva = ((s + 0x1000) * 11 + 0x1000) >> 13;
        if (eva > 11) eva = 11;
        if (eva < 0)  eva = 0;
        SetColorEffectsParams_Fn(1, eva, 16 - eva, 0);
    }
}
