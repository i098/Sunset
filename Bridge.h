#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import "sunset.h"

bool startPad(void);
void stopPad(void);
double touchIdle(void);

@protocol SunsetKeyboard <NSObject>
- (NSArray<NSNumber *> * _Nullable)copyKeyboardBacklightIDs NS_SWIFT_NAME(identifiers());
- (BOOL)isKeyboardBuiltIn:(uint64_t)key NS_SWIFT_NAME(isKeyboardBuiltIn(_:));
- (float)brightnessForKeyboard:(uint64_t)key NS_SWIFT_NAME(level(_:));
- (BOOL)setBrightness:(float)value fadeSpeed:(int)speed commit:(BOOL)commit forKeyboard:(uint64_t)key NS_SWIFT_NAME(write(_:speed:commit:key:));
- (BOOL)isAutoBrightnessEnabledForKeyboard:(uint64_t)key NS_SWIFT_NAME(automatic(_:));
- (BOOL)enableAutoBrightness:(BOOL)flag forKeyboard:(uint64_t)key NS_SWIFT_NAME(autoMode(_:key:));
- (BOOL)isIdleDimmingSuspendedOnKeyboard:(uint64_t)key NS_SWIFT_NAME(suspended(_:));
- (BOOL)suspendIdleDimming:(BOOL)flag forKeyboard:(uint64_t)key NS_SWIFT_NAME(suspend(_:key:));
@end

static inline id<SunsetKeyboard> _Nullable openKeyboard(void) {
    NSBundle *bundle = [NSBundle bundleWithPath:@"/System/Library/PrivateFrameworks/CoreBrightness.framework"];
    if (![bundle load]) return nil;
    id client = [NSClassFromString(@"KeyboardBrightnessClient") new];
    unsigned count = 0;
    struct objc_method_description *methods = protocol_copyMethodDescriptionList(@protocol(SunsetKeyboard), YES, YES, &count);
    for (unsigned i = 0; i < count; i++) {
        if (![client respondsToSelector:methods[i].name]) {
            client = nil;
            break;
        }
    }
    free(methods);
    return client;
}
