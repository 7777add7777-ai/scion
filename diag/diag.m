// Temporary diagnostics for #164 and #165: drives the app from inside.
#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>

static void say(NSString *s) { fprintf(stderr, "[diag] %s\n", s.UTF8String); fflush(stderr); }

static void about(void) {
    id d = [NSApp delegate];
    Ivar v = class_getInstanceVariable([d class], "_vc");
    id vc = v ? object_getIvar(d, v) : nil;
    say([NSString stringWithFormat:@"delegate %@ vc %@", [d class], [vc class]]);
    [vc performSelector:@selector(showAbout:) withObject:nil];
    say(@"showAbout: returned");
}

static int step;
static void page(void) {
    NSWindow *w = nil;
    for (NSWindow *x in [NSApp windows]) if (x.isVisible) { w = x; break; }
    BOOL down = (step / 40) % 2 == 0;
    NSString *k = down ? @"\uF72D" : @"\uF72C";
    NSDate *t = [NSDate date];
    [w sendEvent:[NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:w.windowNumber
                                   context:nil characters:k charactersIgnoringModifiers:k isARepeat:NO keyCode:down ? 121 : 116]];
    [w display];
    if (step % 10 == 0) say([NSString stringWithFormat:@"page %d %s: %.0f ms, first responder %@", step, down ? "down" : "up",
                             -t.timeIntervalSinceNow * 1000, [w.firstResponder class]]);
    if (++step < 160) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 50 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ page(); });
    else say(@"scrolling done");
}

__attribute__((constructor)) static void start(void) {
    const char *m = getenv("DIAG");
    if (!m) return;
    BOOL it = m[0] == 'a';
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 8 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ if (it) about(); else page(); });
}
