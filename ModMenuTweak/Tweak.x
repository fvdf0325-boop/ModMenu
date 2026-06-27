#import <UIKit/UIKit.h>
#import "fishhook.h"
#import <dobby.h>
#include <dlfcn.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>

extern void ShowModMenu(void);

// --- 1. Dobby: 메모리 보안 검사 무력화 영역 ---
bool (*orig_integrity_check)(long, long, long, long, long, long, long, long) = NULL;

long hooked_integrity_check(long a1, long a2, long a3, long a4, long a5, long a6, long a7, long a8) {
    return 1; // 무조건 성공 리턴
}

// --- 2. Fishhook: 네트워크 통신 변조 영역 ---
static int (*orig_connect)(int, const struct sockaddr *, socklen_t) = NULL;
static ssize_t (*orig_recv)(int, void *, size_t, int) = NULL;
static int xigncode_sock = -1;

static int fake_connect(int sockfd, const struct sockaddr *addr, socklen_t addrlen) {
    if (addr->sa_family == AF_INET) {
        struct sockaddr_in *sin = (struct sockaddr_in *)addr;
        char ip[INET_ADDRSTRLEN];
        inet_ntop(AF_INET, &sin->sin_addr, ip, INET_ADDRSTRLEN);
        if (strcmp(ip, "13.113.125.63") == 0) {
            xigncode_sock = sockfd;
            NSLog(@"[Patcher] Xigncode socket marked: %d", sockfd);
        }
    }
    return orig_connect(sockfd, addr, addrlen);
}

static ssize_t fake_recv(int sockfd, void *buf, size_t len, int flags) {
    ssize_t result = orig_recv(sockfd, buf, len, flags);
    if (sockfd == xigncode_sock && result > 0) {
        const unsigned char fake_res[] = {0x48, 0x54, 0x54, 0x50, 0x2f, 0x31, 0x2e, 0x31, 0x20, 0x32, 0x30, 0x30, 0x20, 0x4f, 0x4b, 0x0d, 0x0a};
        memcpy(buf, fake_res, MIN(sizeof(fake_res), len));
        return MIN(sizeof(fake_res), len);
    }
    return result;
}

// --- 3. 통합 실행부 ---
%hook UIApplication
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)options {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        ShowModMenu();
    });
    return %orig;
}
%end

%ctor {
    // 1. Fishhook 네트워크 후킹 적용
    struct rebinding bindings[] = {
        {"connect", fake_connect, (void**)&orig_connect},
        {"recv", fake_recv, (void**)&orig_recv},
    };
    rebind_symbols(bindings, 2);

    // 2. Dobby 메모리 후킹 적용 (libil2cpp 기반)
    void* handle = dlopen("libil2cpp.so", RTLD_NOW);
    if (handle) {
        // __attribute__((unused))를 추가하여 컴파일러의 경고를 방지
        uintptr_t base __attribute__((unused)) = (uintptr_t)handle; 
        uintptr_t target = (uintptr_t)handle + 0x15DEC; 
        
        DobbyHook((void*)target, (void*)hooked_integrity_check, (void**)&orig_integrity_check);
        dlclose(handle);
    }
    NSLog(@"[FullPatcher] Both Network & Memory hooks active");
}
