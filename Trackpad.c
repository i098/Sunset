#include <CoreFoundation/CoreFoundation.h>
#include <dlfcn.h>
#include <stdatomic.h>
#include <time.h>

static CFArrayRef devices;
static const void *pad;
static _Atomic uint64_t lastTouch;
static _Atomic bool touching;

static void contact(const void *device, const void *points, size_t count, double time, size_t frame) {
    if (count || atomic_load(&touching)) lastTouch = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    touching = count != 0;
}

double touchIdle(void) {
    if (touching) return 0;
    uint64_t last = lastTouch;
    return last ? (clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - last) / 1e9 : INFINITY;
}

static void (*stopDevice)(const void *);
static void (*removeContact)(const void *, __typeof__(&contact));

void stopPad(void) {
    if (!pad) return;
    removeContact(pad, contact);
    stopDevice(pad);
    CFRelease(devices);
    devices = NULL;
    pad = NULL;
    touching = false;
    lastTouch = 0;
}

bool startPad(void) {
    if (pad) return true;
    static void *lib;
    if (!lib) lib = dlopen("/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport", RTLD_NOW);
    if (!lib) return false;
    CFArrayRef (*list)(void) = dlsym(lib, "MTDeviceCreateList");
    bool (*builtIn)(const void *) = dlsym(lib, "MTDeviceIsBuiltIn");
    void (*start)(const void *, int) = dlsym(lib, "MTDeviceStart");
    bool (*running)(const void *) = dlsym(lib, "MTDeviceIsRunning");
    void (*addContact)(const void *, __typeof__(&contact)) = dlsym(lib, "MTRegisterContactFrameCallback");
    removeContact = dlsym(lib, "MTUnregisterContactFrameCallback");
    stopDevice = dlsym(lib, "MTDeviceStop");
    if (!list || !builtIn || !start || !running || !stopDevice || !addContact || !removeContact) return false;
    devices = list();
    if (!devices) return false;
    for (CFIndex i = 0; i < CFArrayGetCount(devices); i++) {
        const void *device = CFArrayGetValueAtIndex(devices, i);
        if (!builtIn(device)) continue;
        pad = device;
        addContact(pad, contact);
        start(pad, 0);
        if (running(pad)) return true;
        stopPad();
        return false;
    }
    CFRelease(devices);
    devices = NULL;
    return false;
}
