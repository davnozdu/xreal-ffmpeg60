#include "libavcodec/h2645_parse.h"
#include "libavutil/mem.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
int main(int a, char **v) {
    static uint8_t b[70000 + 64]; H2645RBSP r = {0}; H2645NAL n = {0}; r.rbsp_buffer = calloc(1, 90000); uint64_t H = 1469598103934665603ull; long esc = 0, runs = a > 1 ? 60000 : 0;
#define A(x) H = (H ^ (uint64_t)(x)) * 1099511628211ull
    for (long s = 0; s < runs; s++) { srand(s); int len = s % 50 ? 1 + rand() % 300 : rand() % 20000, m = s % 4; memset(b, 0xaa, len + 64);
        for (int i = 0; i < len; i++) { int q = rand(); b[i] = m == 0 ? q >> 8 : m == 1 ? (q % 5 ? q >> 8 : 0) : m == 2 ? (q % 3 ? 0 : (q >> 8) % 5) : (q % 40 ? q >> 8 | 1 : 0); if (!(q % 97) && i > 2) { b[i] = 3; b[i - 1] = b[i - 2] = 0; } }
        n.skipped_bytes_pos_size = 64; av_freep(&n.skipped_bytes_pos); n.skipped_bytes_pos = s & 8 ? av_malloc(256) : NULL; r.rbsp_buffer_size = 0; memset(r.rbsp_buffer, 0x55, 400);
        A(ff_h2645_extract_rbsp(b, len, &r, &n, s >> 4 & 1)); A(n.size); A(n.raw_size); A(r.rbsp_buffer_size); A(n.data == b); esc += n.size != n.raw_size; for (int i = 0; i < n.size + (n.data == b ? 0 : 64); i++) A(n.data[i]);
        if (n.skipped_bytes_pos) for (int i = 0; i < n.skipped_bytes; i++) A(n.skipped_bytes_pos[i]); }
    srand(1); for (int i = 0; i < 70000; i++) b[i] = rand() >> 8; b[100] = b[101] = 0; b[102] = 3; for (int i = 200; i < 70000; i++) if (!b[i] && !b[i - 1]) b[i] = 9;
    n.skipped_bytes_pos = NULL; clock_t t = clock(); for (int i = 0; i < 3000; i++) { r.rbsp_buffer_size = 0; ff_h2645_extract_rbsp(b, 58000, &r, &n, 1); } double e = (clock() - t) * 1e6 / CLOCKS_PER_SEC / 3000;
    if (runs) printf("%ld runs, %ld with escapes, %llx\n", runs, esc, (unsigned long long)H); fprintf(stderr, "58 KB frame: %.1f us\n", e); return 0;
}
