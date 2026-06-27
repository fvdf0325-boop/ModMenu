#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <mach/mach.h>
#import <sys/sysctl.h>
#import <objc/runtime.h>
#import <mach-o/dyld.h>
#import "fishhook.h"

// ── 오프셋 패치 ───────────────────────────────────────
static const uint64_t kOffsets[] = {
    0xf7fc8,  // _NexInitialize
    0xf828c,  // _NexExecute
    0xf80b8,  // _NexExecuteEx
    0xf8074,  // _NexCleanup
    0xdfe74,  // _OnHackDetected
    0xc3f94,  // _OnHackDetected (XRpBase)
    0xdfdd4,  // exit 호출 지점
    0xdfff8,  // IxSystem 소멸자
};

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
    if (!base) {
        NSLog(@"[XigncodePatcher] xigncode not found!");
        return;
    }

    uint32_t ret = 0xD65F03C0;
    int count = sizeof(kOffsets) / sizeof(kOffsets[0]);

    for (int i = 0; i < count; i++) {
        void *target = (void *)(base + kOffsets[i]);

        kern_return_t kr = vm_protect(
            mach_task_self(),
            (vm_address_t)target,
            (vm_size_t)8,
            FALSE,
            VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY
        );

        if (kr != KERN_SUCCESS) {
            NSLog(@"[XigncodePatcher] vm_protect failed [%d]: %d", i, kr);
            continue;
        }

        memcpy(target, &ret, 4);

        vm_protect(
            mach_task_self(),
            (vm_address_t)target,
            (vm_size_t)8,
            FALSE,
            VM_PROT_READ | VM_PROT_EXECUTE
        );
        NSLog(@"[XigncodePatcher] Patched [%d] @ %p ✓", i, target);
    }
}

// ── fishhook ──────────────────────────────────────────
static void (*orig_exit)(int)   = NULL;
static void (*orig_abort)(void) = NULL;
static int  (*orig_ptrace)(int, pid_t, caddr_t, int) = NULL;
static int  (*orig_sysctl)(int *, u_int, void *, size_t *, void *, size_t) = NULL;

static void fake_exit(int status) {
    NSLog(@"[XigncodePatcher] exit(%d) blocked!", status);
}
static void fake_abort(void) {
    NSLog(@"[XigncodePatcher] abort() blocked!");
}
static int fake_ptrace(int req, pid_t pid, caddr_t addr, int data) {
    if (req == 31) return 0;
    return orig_ptrace ? orig_ptrace(req, pid, addr, data) : 0;
}
static int fake_sysctl(int *name, u_int namelen, void *oldp,
                       size_t *oldlenp, void *newp, size_t newlen) {
    int ret = orig_sysctl ? orig_sysctl(name,namelen,oldp,oldlenp,newp,newlen) : 0;
    if (namelen==4 && name[0]==CTL_KERN && name[3]==KERN_PROC_PID) {
        if (oldp && oldlenp && *oldlenp >= sizeof(struct kinfo_proc)) {
            struct kinfo_proc *p = (struct kinfo_proc *)oldp;
            p->kp_proc.p_flag &= ~P_TRACED;
        }
    }
    return ret;
}

// ── _deactivateForReason 후킹 ─────────────────────────
static void (*orig_deactivate)(id, SEL, NSUInteger, BOOL) = NULL;
static void fake_deactivate(id self, SEL _cmd, NSUInteger reason, BOOL notify) {
    if (reason == 3 || reason == 1) {
        NSLog(@"[XigncodePatcher] _deactivateForReason blocked (reason:%lu)", reason);
        return;
    }
    if (orig_deactivate) orig_deactivate(self, _cmd, reason, notify);
}

static void rehook(void) {
    struct rebinding hooks[] = {
        {"exit",   (void*)fake_exit,   (void**)&orig_exit},
        {"abort",  (void*)fake_abort,  (void**)&orig_abort},
        {"ptrace", (void*)fake_ptrace, (void**)&orig_ptrace},
        {"sysctl", (void*)fake_sysctl, (void**)&orig_sysctl},
    };
    rebind_symbols(hooks, sizeof(hooks)/sizeof(hooks[0]));
}

__attribute__((constructor))
static void XigncodePatcherInit(void) {
    rehook();

    patchByOffset();
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        patchByOffset();
    });

    Method m = class_getInstanceMethod([UIApplication class],
        NSSelectorFromString(@"_deactivateForReason:notify:"));
    if (m) {
        orig_deactivate = (void(*)(id,SEL,NSUInteger,BOOL))method_getImplementation(m);
        method_setImplementation(m, (IMP)fake_deactivate);
        NSLog(@"[XigncodePatcher] _deactivateForReason hooked ✓");
    }

    NSLog(@"[XigncodePatcher] Done ✓");
}

