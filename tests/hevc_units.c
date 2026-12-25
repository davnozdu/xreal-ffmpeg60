#include <libavcodec/avcodec.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
static uint64_t H = 1469598103934665603ull; static long units; static double T;
static void add(uint64_t v) { H = (H ^ v) * 1099511628211ull; }
static void run(const uint8_t *d, size_t n, unsigned seed) {
    AVCodecParserContext *p = av_parser_init(AV_CODEC_ID_HEVC); AVCodecContext *c = avcodec_alloc_context3(NULL); c->codec_id = AV_CODEC_ID_HEVC;
    static uint8_t in[70000]; srand(seed);
    for (size_t at = 0;;) {
        int part = at < n ? 1 + rand() % (seed & 1 ? 60 : 16384) : 0; if ((size_t)part > n - at) part = n - at;
        memcpy(in, d + at, part); memset(in + part, 0, 64); int pos = 0;
        do { uint8_t *o; int os; clock_t t = clock(); pos += av_parser_parse2(p, c, &o, &os, in + pos, part - pos, AV_NOPTS_VALUE, AV_NOPTS_VALUE, -1); T += clock() - t;
            if (os) { units++; add(os); add(p->key_frame); for (int i = 0; i < os && i < 64; i++) add(o[i]); add(o[os - 1]); } } while (pos < part);
        at += part; if (!part) break;
    }
    av_parser_close(p); avcodec_free_context(&c);
}
int main(int a, char **v) {
    av_log_set_level(AV_LOG_QUIET);
    for (int i = 1; i < a; i++) { FILE *f = fopen(v[i], "rb"); fseek(f, 0, 2); size_t n = ftell(f); rewind(f); uint8_t *d = malloc(n); fread(d, 1, n, f); fclose(f); for (int s = 0; s < 4; s++) run(d, n, s); free(d); printf("%s %ld units %llx\n", strrchr(v[i],'/')?strrchr(v[i],'/')+1:v[i], units, (unsigned long long)H); }
    fprintf(stderr, "parser cpu %.3f s\n", T / CLOCKS_PER_SEC);
    static uint8_t r[6000];
    for (unsigned s = 10; s < 20010; s++) { srand(s); size_t n = 200 + rand() % 5000; for (size_t i = 0; i < n; i++) r[i] = rand() % 3 ? (s & 2 ? rand() | 1 : 0) : rand() % 2 ? 1 : rand();
        for (int k = 0; k < 40; k++) { size_t at = rand() % (n - 8); uint8_t u[6] = {0, 0, 1, (rand() % 64) << 1, 1, rand()}; memcpy(r + at, u, 6); } run(r, n, s); }
    printf("random %ld units %llx\n", units, (unsigned long long)H); return 0;
}
