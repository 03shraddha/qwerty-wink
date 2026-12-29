// qwerty-wink: blink the built-in Mac keyboard backlight, then restore it.
// Usage: qwerty-wink [count]   (1 to 10, default 3)
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <signal.h>

// Private Apple API, from CoreBrightness.framework. A macOS update can break it.
@interface KeyboardBrightnessClient : NSObject
- (NSArray *)copyKeyboardBacklightIDs;
- (BOOL)isKeyboardBuiltIn:(unsigned long long)keyboard;
- (float)brightnessForKeyboard:(unsigned long long)keyboard;
- (BOOL)setBrightness:(float)level forKeyboard:(unsigned long long)keyboard;
@end

static volatile sig_atomic_t stopped = 0;
static void stop(int sig) { stopped = 1; }

int main(int argc, char **argv) {
    @autoreleasepool {
        int count = 3;
        if (argc > 1) {
            char *end;
            long n = strtol(argv[1], &end, 10);
            if (argc > 2 || *end || n < 1 || n > 10) {
                fprintf(stderr, "usage: qwerty-wink [count, 1 to 10]\n");
                return 2;
            }
            count = (int)n;
        }

        dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness", RTLD_NOW);
        Class cls = NSClassFromString(@"KeyboardBrightnessClient");
        KeyboardBrightnessClient *client = [cls new];
        NSNumber *found = nil;
        for (NSNumber *k in [client copyKeyboardBacklightIDs])
            if ([client isKeyboardBuiltIn:k.unsignedLongLongValue]) { found = k; break; }
        if (!found) {
            fprintf(stderr, "qwerty-wink: no built-in backlit keyboard found\n");
            return 1;
        }

        unsigned long long keyboard = found.unsignedLongLongValue;
        float original = [client brightnessForKeyboard:keyboard];
        signal(SIGINT, stop);   // Ctrl-C still restores the light
        signal(SIGTERM, stop);

        BOOL ok = YES;
        for (int i = 0; i < count && !stopped; i++) {
            ok &= [client setBrightness:1 forKeyboard:keyboard];
            usleep(350000);
            ok &= [client setBrightness:0 forKeyboard:keyboard];
            usleep(350000);
        }
        ok &= [client setBrightness:original forKeyboard:keyboard];
        usleep(300000);   // let the last change finish before we exit
        if (!ok) fprintf(stderr, "qwerty-wink: macOS refused a brightness change\n");
        return ok ? 0 : 1;
    }
}
