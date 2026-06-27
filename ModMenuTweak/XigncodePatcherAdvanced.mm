#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <mach/mach.h>
#import <sys/sysctl.h>
#import <objc/runtime.h>
#import <mach-o/dyld.h>
#import "fishhook.h"

// ── XIGNCODE 클라이언트 콜백 구조체 ────────────────
typedef struct {
    void *onRequestValidateApk;      // APK 검증 요청
    void *onReceiveValidateResult;   // 검증 결과 수신
    void *onHackDetected;            // 부정행위 탐지
    void *onError;                   // 에러 발생
    void *reserved[12];              // 예약됨
} XIGNCODE_CLIENT_CALLBACKS;

typedef struct {
    const char *data;
    int length;
} OBJECTIVE_NATIVE_BODY;

// ── 원본 함수 포인터 ───────────────────────────────
static int (*orig_NexInitialize)(void *, void *, void *, XIGNCODE_CLIENT_CALLBACKS *, OBJECTIVE_NATIVE_BODY *) = NULL;
static int (*orig_NexExecute)(void *, int) = NULL;
static void (*orig_OnHackDetected)(int, const char *) = NULL;

// ── 가짜 콜백 함수들 ───────────────────────────────
static void fake_onRequestValidateApk(void) {
    NSLog(@"[XigncodePatcher] onRequestValidateApk blocked");
}

static void fake_onReceiveValidateResult(int result) {
    NSLog(@"[XigncodePatcher] onReceiveValidateResult: %d (returning OK)", result);
}

static void fake_onHackDetected(int code, const char *msg) {
    NSLog(@"[XigncodePatcher] onHackDetected blocked: code=%d msg=%s", code, msg);
}

static void fake_onError(int code) {
    NSLog(@"[XigncodePatcher] onError: %d (ignored)", code);
}

// ── NexInitialize 후킹 - 콜백 교체 ────────────────
static int fake_NexInitialize(void *a, void *b, void *c, 
                               XIGNCODE_CLIENT_CALLBACKS *callbacks, 
                               OBJECTIVE_NATIVE_BODY *body) {
    
    NSLog(@"[XigncodePatcher] NexInitialize intercepted - patching callbacks");
    
    // 콜백 구조체 모두 무력화
    if (callbacks) {
        callbacks->onRequestValidateApk = (void*)fake_onRequestValidateApk;
        callbacks->onReceiveValidateResult = (void*)fake_onReceiveValidateResult;
        callbacks->onHackDetected = (void*)fake_onHackDetected;
        callbacks->onError = (void*)fake_onError;
    }
    
    // 원본 호출 (초기화는 정상적으로 하되, 콜백만 우리 함수로)
    int result = orig_NexInitialize ? orig_NexInitialize(a, b, c, callbacks, body) : 0;
    NSLog(@"[XigncodePatcher] NexInitialize result: %d", result);
    return 0;
}

// ── NexExecute 후킹 ────────────────────────────────
static int fake_NexExecute(void *a, int b) {
    NSLog(@"[XigncodePatcher] NexExecute called - returning OK");
    return 0;
}

// ── OnHackDetected 후킹 ────────────────────────────
static void fake_OnHackDetected(int code, const char *msg) {
    NSLog(@"[XigncodePatcher] OnHackDetected blocked: %d %s", code, msg ? msg : "");
}

// ── fishhook으로 함수 후킹 ─────────────────────────
static void rehook(void) {
    struct rebinding bindings[] = {
        {"_NexInitialize",  (void*)fake_NexInitialize,  (void**)&orig_NexInitialize},
        {"_NexExecute",     (void*)fake_NexExecute,     (void**)&orig_NexExecute},
        {"_OnHackDetected", (void*)fake_OnHackDetected, (void**)&orig_OnHackDetected},
    };
    rebind_symbols(bindings, sizeof(bindings)/sizeof(bindings[0]));
}

// ── 오프셋 패치 (NexExecute 메모리 직접 패칭) ────
static void patchByOffset(void) {
    uint64_t base = 0;
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *name = _dyld_get_image_name(i);
        if (name && strstr(name, "xigncode")) {
            base = (uint64_t)_dyld_get_image_header(i);
            NSLog(@"[XigncodePatcher] xigncode base: %p", (void*)base);
            break;
        }
    }
    
    if (!base) return;

    uint32_t ret = 0xD65F03C0;
    
    static const uint64_t offsets[] = {
        0xf828c,
        0xf80b8,
        0xf8074,
        0xdfe74,
    };

    for (int i = 0; i < sizeof(offsets)/sizeof(offsets[0]); i++) {
        void *target = (void *)(base + offsets[i]);

        kern_return_t kr = vm_protect(
            mach_task_self(),
            (vm_address_t)target,
            8, FALSE,
            VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY
        );

        if (kr == KERN_SUCCESS) {
            memcpy(target, &ret, 4);
            vm_protect(
                mach_task_self(),
                (vm_address_t)target,
                8, FALSE,
                VM_PROT_READ | VM_PROT_EXECUTE
            );
            NSLog(@"[XigncodePatcher] Patched offset[%d] @ %p ✓", i, target);
        }
    }
}

// ── exit/abort 차단 ────────────────────────────────
static void (*orig_exit)(int) = NULL;
static void (*orig_abort)(void) = NULL;

static void fake_exit(int status) {
    NSLog(@"[XigncodePatcher] exit(%d) blocked!", status);
}

static void fake_abort(void) {
    NSLog(@"[XigncodePatcher] abort() blocked!");
}

// ── Constructor ────────────────────────────────────
__attribute__((constructor))
static void XigncodePatcherAdvancedInit(void) {
    // fishhook
    struct rebinding hooks[] = {
        {"exit",  (void*)fake_exit,  (void**)&orig_exit},
        {"abort", (void*)fake_abort, (void**)&orig_abort},
    };
    rebind_symbols(hooks, sizeof(hooks)/sizeof(hooks[0]));

    // NexInitialize 등 후킹
    rehook();

    // 오프셋 패치
    patchByOffset();

    NSLog(@"[XigncodePatcher] Advanced mode initialized ✓");
}
