#import <UIKit/UIKit.h>

// ── XIGNCODE 함수 더미 구현 ────────────────────────────
extern "C" {
    __attribute__((visibility("default")))
    int NexInitialize(void *a, void *b, void *c, void *d, void *e) {
        NSLog(@"[DummyXigncode] NexInitialize called");
        return 0;
    }
    
    __attribute__((visibility("default")))
    int NexExecute(void *a, int b) {
        NSLog(@"[DummyXigncode] NexExecute called");
        return 0;
    }
    
    __attribute__((visibility("default")))
    int NexExecuteEx(void *a, int b) {
        NSLog(@"[DummyXigncode] NexExecuteEx called");
        return 0;
    }
    
    __attribute__((visibility("default")))
    void NexCleanup(void *a) {
        NSLog(@"[DummyXigncode] NexCleanup called");
    }
    
    __attribute__((visibility("default")))
    void OnHackDetected(int code, const char *msg) {
        NSLog(@"[DummyXigncode] OnHackDetected blocked");
    }
    
    // underscore prefix 버전도
    __attribute__((visibility("default")))
    int _NexInitialize(void *a, void *b, void *c, void *d, void *e) {
        return 0;
    }
    
    __attribute__((visibility("default")))
    int _NexExecute(void *a, int b) {
        return 0;
    }
    
    __attribute__((visibility("default")))
    int _NexExecuteEx(void *a, int b) {
        return 0;
    }
    
    __attribute__((visibility("default")))
    void _NexCleanup(void *a) {
    }
    
    __attribute__((visibility("default")))
    void _OnHackDetected(int code, const char *msg) {
    }
}
