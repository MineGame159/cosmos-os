#include <stdint.h>

#define LIMINE_BASE_REVISION(N) { 0xf9562b2d5c95a6c8, 0x6a7b384944536bdc, (N) }
#define LIMINE_COMMON_MAGIC 0xc7b1dd30df4c8b88, 0x0a82e883a194f07b
#define LIMINE_FRAMEBUFFER_REQUEST_ID { LIMINE_COMMON_MAGIC, 0x9d5827dcd881dd75, 0xa3148604f6fab11b }

typedef struct {
    uint64_t pitch;
    uint64_t width;
    uint64_t height;
    uint16_t bpp;
    uint8_t memory_model;
    uint8_t red_mask_size;
    uint8_t red_mask_shift;
    uint8_t green_mask_size;
    uint8_t green_mask_shift;
    uint8_t blue_mask_size;
    uint8_t blue_mask_shift;
} limine_video_mode_t;

typedef struct {
    void *address;
    uint64_t width;
    uint64_t height;
    uint64_t pitch;
    uint16_t bpp; // Bits per pixel
    uint8_t memory_model;
    uint8_t red_mask_size;
    uint8_t red_mask_shift;
    uint8_t green_mask_size;
    uint8_t green_mask_shift;
    uint8_t blue_mask_size;
    uint8_t blue_mask_shift;
    uint8_t unused[7];
    uint64_t edid_size;
    void *edid;

    /* Response revision 1 */
    uint64_t mode_count;
    limine_video_mode_t **modes;

    /* Response revision 2 */
    uint64_t upright_rotation;
} limine_framebuffer_t;

typedef struct {
    uint64_t revision;
    uint64_t framebuffer_count;
    limine_framebuffer_t **framebuffers;
} limine_framebuffer_response_t;

typedef struct {
    uint64_t id[4];
    uint64_t revision;
    limine_framebuffer_response_t *response;
} limine_framebuffer_request_t;

typedef struct {
    uint64_t start[4];
    uint64_t base_revision[3];

    limine_framebuffer_request_t framebuffer;

    uint64_t end[2];
} limine_t;

__attribute__((used))
static volatile limine_t limine = {
    .start = { 0xf6b8f4b39de7d1ae, 0xfab91a6940fcb9cf, 0x785c6ed015d3e316, 0x181e920a7852b9d9 },
    .base_revision = LIMINE_BASE_REVISION(7),
    .framebuffer = {
        .id = LIMINE_FRAMEBUFFER_REQUEST_ID,
    },
    .end = { 0xadc0e0531bb10d03, 0x9572709f31764c62 },
};

void kernel_main() {
    limine_framebuffer_t *fb = limine.framebuffer.response->framebuffers[0];
    volatile uint32_t *pixels = fb->address;

    uint64_t stride = fb->pitch / 4;

    if (fb->bpp == 32) {
        for (uint64_t y = 50; y < 150 && y < fb->height; y++) {
            for (uint64_t x = 50; x < 150 && x < fb->width; x++) {
                pixels[y * stride + x] = 0x00FFFFFF;
            }
        }
    }

    for(;;) {
        __asm__ volatile ("hlt");
    }
}
