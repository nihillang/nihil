// src1/nhlibc.c — the few functions of a C library that the runtime of -native (src1/native.nihil)
// calls, for Linux on ARM64, written over Linux's calls: no C library, nothing to link but this.
//
// The runtime was written for macOS's C library, and calls these by the names it has there (_malloc,
// ___error, …); the few numbers that differ between the two systems keep macOS's meaning here, so the
// common part of the runtime does not change: mmap's flags, clock_gettime's clocks and getrusage's
// ru_maxrss (bytes). errno holds Linux's numbers (the layer of the system, native_linux.nihil, makes
// its calls itself, through nh_sys).
//
// src1/nhlibc.s is made from this file (it goes into the compiler as NHLIBC_TEXT, Makefile):
//   make src1/nhlibc.s      (needs clang; only after a change here)

typedef unsigned long size_t;
typedef unsigned char u8;

#define EXPORT(name) __asm__(name) __attribute__((used))

static long sys6(long n, long a, long b, long c, long d, long e, long f) {
    register long x8 __asm__("x8") = n;
    register long x0 __asm__("x0") = a;
    register long x1 __asm__("x1") = b;
    register long x2 __asm__("x2") = c;
    register long x3 __asm__("x3") = d;
    register long x4 __asm__("x4") = e;
    register long x5 __asm__("x5") = f;
    __asm__ volatile("svc #0" : "+r"(x0) : "r"(x8), "r"(x1), "r"(x2), "r"(x3), "r"(x4), "r"(x5) : "memory");
    return x0;
}

// ---- errno, the start, the environment ----
static int err_no;
static char **environ_;
static long page_size = 4096;

int *nh_error(void) EXPORT("___error");
int *nh_error(void) { return &err_no; }

// a call's result as C gives it: -1 and errno for an error
static long ret(long r) {
    if (r < 0 && r > -4096) { err_no = (int)-r; return -1; }
    return r;
}

// the process's first stack (argc, argv, envp, auxv), before anything else (the program's _start)
void nh_start(long *sp) EXPORT("__nh_start");
void nh_start(long *sp) {
    long argc = sp[0];
    char **envp = (char **)(sp + 1 + argc + 1);
    environ_ = envp;
    long *aux = (long *)envp;
    while (*aux) aux++;
    for (aux++; aux[0]; aux += 2)
        if (aux[0] == 6) page_size = aux[1];             // AT_PAGESZ
}

// any call of Linux on ARM64: its number and arguments → its result, -errno for an error
long nh_sys(long n, long a, long b, long c, long d, long e, long f) EXPORT("_nh_sys");
long nh_sys(long n, long a, long b, long c, long d, long e, long f) { return sys6(n, a, b, c, d, e, f); }

void nh_exit(int code) EXPORT("__exit");
void nh_exit(int code) { for (;;) sys6(94, code, 0, 0, 0, 0, 0); }      // exit_group

char *nh_getenv(const char *name) EXPORT("_getenv");
char *nh_getenv(const char *name) {
    for (char **e = environ_; e && *e; e++) {
        const char *a = name, *b = *e;
        while (*a && *a == *b) a++, b++;
        if (!*a && *b == '=') return (char *)b + 1;
    }
    return 0;
}

int nh_getpagesize(void) EXPORT("_getpagesize");
int nh_getpagesize(void) { return (int)page_size; }

// ---- calls ----
long nh_write(int fd, const void *p, size_t n) EXPORT("_write");
long nh_write(int fd, const void *p, size_t n) { return ret(sys6(64, fd, (long)p, (long)n, 0, 0, 0)); }

int nh_close(int fd) EXPORT("_close");
int nh_close(int fd) { return (int)ret(sys6(57, fd, 0, 0, 0, 0, 0)); }

int nh_kill(int pid, int sig) EXPORT("_kill");
int nh_kill(int pid, int sig) { return (int)ret(sys6(129, pid, sig, 0, 0, 0, 0)); }

int nh_fork(void) EXPORT("_fork");
int nh_fork(void) { return (int)ret(sys6(220, 17, 0, 0, 0, 0, 0)); }   // clone(SIGCHLD)

int nh_waitpid(int pid, int *status, int options) EXPORT("_waitpid");
int nh_waitpid(int pid, int *status, int options) { return (int)ret(sys6(260, pid, (long)status, options, 0, 0, 0)); }

int nh_mincore(void *p, size_t n, u8 *vec) EXPORT("_mincore");
int nh_mincore(void *p, size_t n, u8 *vec) { return (int)ret(sys6(232, (long)p, (long)n, (long)vec, 0, 0, 0)); }

// mmap with macOS's flags: MAP_ANON 0x1000 → 0x20, MAP_NORESERVE 0x40 → 0x4000 (SHARED, PRIVATE, FIXED: the same)
void *nh_mmap(void *p, size_t n, int prot, int flags, int fd, long off) EXPORT("_mmap");
void *nh_mmap(void *p, size_t n, int prot, int flags, int fd, long off) {
    int f = flags & 0x13;
    if (flags & 0x1000) f |= 0x20;
    if (flags & 0x40) f |= 0x4000;
    return (void *)ret(sys6(222, (long)p, (long)n, prot, f, fd, off));
}

// mprotect: the guard below the program's stack (src1/42_arm.nihil, native_start)
int nh_mprotect(void *p, size_t n, int prot) EXPORT("_mprotect");
int nh_mprotect(void *p, size_t n, int prot) { return (int)ret(sys6(226, (long)p, (long)n, prot, 0, 0, 0)); }

// sigaction with macOS's struct (the handler; the mask, 4 bytes; the flags, 4 bytes) and numbers:
// SIGBUS 10 → 7, SA_SIGINFO 0x40 → 4. Only the handler of a stack too deep uses it (native_start)
__attribute__((naked)) static void nh_sigreturn(void) { __asm__ volatile("mov x8, #139\n\tsvc #0"); }
int nh_sigaction(int sig, const long *act, long *old) EXPORT("_sigaction");
int nh_sigaction(int sig, const long *act, long *old) {
    (void)old;
    long k[4];
    int flags = ((const int *)act)[3];
    k[0] = act[0];
    k[1] = 0x04000000 | (flags & 0x40 ? 4 : 0);                             // SA_RESTORER
    k[2] = (long)nh_sigreturn;
    k[3] = 0;
    return (int)ret(sys6(134, sig == 10 ? 7 : sig, (long)k, 0, 8, 0, 0));
}

// clock_gettime with macOS's clocks: 6 monotonic → 1, 12 the process's time → 2, 0 realtime
int nh_clock_gettime(int clock, void *ts) EXPORT("_clock_gettime");
int nh_clock_gettime(int clock, void *ts) {
    int c = clock == 6 ? 1 : clock == 12 ? 2 : clock;
    return (int)ret(sys6(113, c, (long)ts, 0, 0, 0, 0));
}

// getrusage with ru_maxrss in bytes, as macOS gives it (Linux: KiB)
int nh_getrusage(int who, long *u) EXPORT("_getrusage");
int nh_getrusage(int who, long *u) {
    int r = (int)ret(sys6(165, who, (long)u, 0, 0, 0, 0));
    if (r == 0) u[4] *= 1024;
    return r;
}

// ---- memory ----
void *nh_memcpy(void *d, const void *s, size_t n) EXPORT("_memcpy");
void *nh_memmove(void *d, const void *s, size_t n) EXPORT("_memmove");
void *nh_memset(void *d, int c, size_t n) EXPORT("_memset");

__attribute__((no_builtin)) void *nh_memcpy(void *d, const void *s, size_t n) {
    u8 *a = d; const u8 *b = s;
    if ((((long)a | (long)b) & 7) == 0) {
        for (; n >= 32; n -= 32, a += 32, b += 32) {
            unsigned long w0 = ((const unsigned long *)b)[0], w1 = ((const unsigned long *)b)[1];
            unsigned long w2 = ((const unsigned long *)b)[2], w3 = ((const unsigned long *)b)[3];
            ((unsigned long *)a)[0] = w0; ((unsigned long *)a)[1] = w1;
            ((unsigned long *)a)[2] = w2; ((unsigned long *)a)[3] = w3;
        }
        for (; n >= 8; n -= 8, a += 8, b += 8) *(unsigned long *)a = *(const unsigned long *)b;
    }
    while (n--) *a++ = *b++;
    return d;
}

__attribute__((no_builtin)) void *nh_memmove(void *d, const void *s, size_t n) {
    u8 *a = d; const u8 *b = s;
    if (a <= b || a >= b + n) return nh_memcpy(d, s, n);
    a += n; b += n;
    while (n--) *--a = *--b;
    return d;
}

__attribute__((no_builtin)) void *nh_memset(void *d, int c, size_t n) {
    u8 *a = d;
    unsigned long w = (u8)c * 0x0101010101010101UL;
    while (n && ((long)a & 7)) *a++ = (u8)c, n--;
    for (; n >= 8; n -= 8, a += 8) *(unsigned long *)a = w;
    while (n--) *a++ = (u8)c;
    return d;
}

// memset_pattern8 (macOS): the 8 bytes at pat, again and again
void nh_memset_pattern8(void *d, const void *pat, size_t n) EXPORT("_memset_pattern8");
__attribute__((no_builtin)) void nh_memset_pattern8(void *d, const void *pat, size_t n) {
    u8 *a = d; const u8 *p = pat;
    unsigned long w = 0;
    for (int i = 7; i >= 0; i--) w = (w << 8) | p[i];
    if (((long)a & 7) == 0) for (; n >= 8; n -= 8, a += 8) *(unsigned long *)a = w;
    for (size_t i = 0; i < n; i++) a[i] = p[i & 7];
}

int nh_memcmp(const void *x, const void *y, size_t n) EXPORT("_memcmp");
__attribute__((no_builtin)) int nh_memcmp(const void *x, const void *y, size_t n) {
    const u8 *a = x, *b = y;
    for (; n; n--, a++, b++) if (*a != *b) return *a - *b;
    return 0;
}

void *nh_memchr(const void *s, int c, size_t n) EXPORT("_memchr");
__attribute__((no_builtin)) void *nh_memchr(const void *s, int c, size_t n) {
    const u8 *a = s;
    for (; n; n--, a++) if (*a == (u8)c) return (void *)a;
    return 0;
}

size_t nh_strlen(const char *s) EXPORT("_strlen");
__attribute__((no_builtin)) size_t nh_strlen(const char *s) {
    const char *p = s;
    while (*p) p++;
    return (size_t)(p - s);
}

int nh_strcmp(const char *a, const char *b) EXPORT("_strcmp");
__attribute__((no_builtin)) int nh_strcmp(const char *a, const char *b) {
    while (*a && *a == *b) a++, b++;
    return (u8)*a - (u8)*b;
}

// ---- malloc: blocks of 16 · 2^k bytes up to 64 KiB, kept on a free list each; larger ones mmap'd ----
// Each block has a header of 16 bytes: its class (0 … 12), or for a large one its mapped length.
#define CLASSES 13
static void *free_list[CLASSES];
static u8 *arena, *arena_end;

static void *map(size_t n) {
    long p = sys6(222, 0, (long)n, 3, 0x22, -1, 0);    // PROT_READ | WRITE, MAP_PRIVATE | ANONYMOUS
    return p < 0 && p > -4096 ? 0 : (void *)p;
}

void *nh_malloc(size_t n) EXPORT("_malloc");
void nh_free(void *p) EXPORT("_free");
void *nh_calloc(size_t k, size_t n) EXPORT("_calloc");
void *nh_realloc(void *p, size_t n) EXPORT("_realloc");

void *nh_malloc(size_t n) {
    if (n > 65536 - 16) {
        size_t len = (n + 16 + 4095) & ~(size_t)4095;
        long *b = map(len);
        if (!b) { err_no = 12; return 0; }
        b[0] = (long)len;
        b[1] = -1;
        return b + 2;
    }
    int c = 0;
    while ((16UL << c) < n + 16) c++;
    long *b = free_list[c];
    if (b) { free_list[c] = *(void **)(b + 2); return b + 2; }
    size_t size = 16UL << c;
    if (arena + size > arena_end) {
        arena = map(1 << 20);
        if (!arena) { err_no = 12; return 0; }
        arena_end = arena + (1 << 20);
    }
    b = (long *)arena;
    arena += size;
    b[0] = c;
    b[1] = 0;
    return b + 2;
}

void nh_free(void *p) {
    if (!p) return;
    long *b = (long *)p - 2;
    if (b[1] == -1) { sys6(215, (long)b, b[0], 0, 0, 0, 0); return; }
    *(void **)p = free_list[b[0]];
    free_list[b[0]] = b;
}

void *nh_calloc(size_t k, size_t n) {
    size_t t = k * n;
    if (n && t / n != k) { err_no = 12; return 0; }
    void *p = nh_malloc(t);
    if (p) nh_memset(p, 0, t);
    return p;
}

void *nh_realloc(void *p, size_t n) {
    if (!p) return nh_malloc(n);
    long *b = (long *)p - 2;
    size_t had = b[1] == -1 ? (size_t)b[0] - 16 : (16UL << b[0]) - 16;
    if (n <= had) return p;
    void *q = nh_malloc(n);
    if (!q) return 0;
    nh_memcpy(q, p, had);
    nh_free(p);
    return q;
}
