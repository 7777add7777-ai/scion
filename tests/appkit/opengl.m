/* Exercise direct swaps and the cached bottom view on hosts with WGL. */
#import <AppKit/AppKit.h>
#include "../../src/uibridge.h"
#include <stdio.h>
#include <math.h>

int64_t _scion_ui(int, uint64_t, uint64_t, uint64_t, uint64_t, uint64_t);
void glClearColor(float, float, float, float);
void glClear(unsigned);
void glViewport(int, int, int, int);
@interface NSOpenGLContext : NSObject
- (void)makeCurrentContext;
- (void)flushBuffer;
@end
@interface NSOpenGLView : NSView
- (instancetype)initWithFrame:(NSRect)frame pixelFormat:(id)format;
- (NSOpenGLContext *)openGLContext;
@end
@interface Surface : NSOpenGLView @end
@implementation Surface
- (void)drawRect:(NSRect)rect {
    NSRect pixels = [self convertRectToBacking:self.bounds];
    [[self openGLContext] makeCurrentContext];
    glViewport(0, 0, lround(pixels.size.width), lround(pixels.size.height));
    glClearColor(1, 0, 0, 1);
    glClear(0x4000); /* GL_COLOR_BUFFER_BIT */
    [[self openGLContext] flushBuffer];
}
@end
@interface Strip : NSView
@property BOOL blue;
@end
@implementation Strip
- (void)drawRect:(NSRect)rect {
    [(_blue ? [NSColor blueColor] : [NSColor greenColor]) setFill];
    NSRectFill(self.bounds);
}
@end
int main(void) {
    @autoreleasepool {
        if (_scion_ui(MW_GL_TEST, 0, 0, 0, 0, 0) != 1) {
            puts("OPENGL OK (host has no WGL test hook)");
            return 0;
        }
        [NSApplication sharedApplication];
        NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(80, 80, 320, 240)
            styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
        Surface *surface = [[Surface alloc] initWithFrame:NSMakeRect(0, 24, 320, 216) pixelFormat:nil];
        Strip *strip = [[Strip alloc] initWithFrame:NSMakeRect(0, 0, 320, 24)];
        [w.contentView addSubview:surface];
        [w.contentView addSubview:strip];
        [w makeKeyAndOrderFront:nil];
        for (int i = 0; i < 3; ++i) {
            if (i == 2) { strip.blue = YES; strip.needsDisplay = YES; }
            _scion_ui(MW_GL_TEST, 0, 0, 0, 0, 0);
            [w display];
            if (_scion_ui(MW_GL_TEST, 1, 0, 0, 0, 0) != (i == 2 ? 5 : 3)) return 1;
        }
        puts("OPENGL OK");
    }
    return 0;
}
