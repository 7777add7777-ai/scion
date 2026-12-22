#include <GL/gl.h>
#include <GL/glu.h>
#include "glcalls.h"
static A scion_gl(A op, A b, A c) {
    if (op == MW_GL_CONTEXT) {
        switch (b) {
        case 0: {
            HWND hwnd = (HWND)c;
            if (!IsWindow(hwnd)) return 0;
            HDC dc = GetDC(hwnd);
            if (!dc) return 0;
            PIXELFORMATDESCRIPTOR p = {};
            p.nSize = sizeof p; p.nVersion = 1;
            p.dwFlags = PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER;
            p.iPixelType = PFD_TYPE_RGBA; p.cColorBits = 32; p.cDepthBits = 24;
            int format = GetPixelFormat(dc);
            if (!format) { format = ChoosePixelFormat(dc, &p); if (!format || !SetPixelFormat(dc, format, &p)) { ReleaseDC(hwnd, dc); return 0; } }
            HGLRC ctx = wglCreateContext(dc);
            if (getenv("SCION_TRACE_GL")) frame_trace("scion: GL context %p window %p error=%lu\n", ctx, hwnd, GetLastError());
            ReleaseDC(hwnd, dc);
            return (A)ctx;
        }
        case 2: return wglDeleteContext((HGLRC)c);
        }
    }
    switch (op) {
    case MW_GL_COMMAND:
        switch (b) {
        case 0: { auto *s = (const struct gl_Begin *)c; glBegin(s->a0); return 0; }
        case 1: { auto *s = (const struct gl_BlendFunc *)c; glBlendFunc(s->a0,s->a1); return 0; }
        case 2: { auto *s = (const struct gl_Clear *)c; glClear(s->a0); return 0; }
        case 3: { auto *s = (const struct gl_ClearColor *)c; glClearColor(s->a0,s->a1,s->a2,s->a3); return 0; }
        case 4: { auto *s = (const struct gl_Color3f *)c; glColor3f(s->a0,s->a1,s->a2); return 0; }
        case 5: { auto *s = (const struct gl_ColorPointer *)c; glColorPointer(s->a0,s->a1,s->a2,s->a3); return 0; }
        case 6: { auto *s = (const struct gl_Disable *)c; glDisable(s->a0); return 0; }
        case 7: { auto *s = (const struct gl_DisableClientState *)c; glDisableClientState(s->a0); return 0; }
        case 8: { auto *s = (const struct gl_DrawArrays *)c; glDrawArrays(s->a0,s->a1,s->a2); return 0; }
        case 9: { auto *s = (const struct gl_DrawElements *)c; glDrawElements(s->a0,s->a1,s->a2,s->a3); return 0; }
        case 10: { auto *s = (const struct gl_Enable *)c; glEnable(s->a0); return 0; }
        case 11: { auto *s = (const struct gl_EnableClientState *)c; glEnableClientState(s->a0); return 0; }
        case 12: { glEnd(); return 0; }
        case 13: { glLoadIdentity(); return 0; }
        case 14: { auto *s = (const struct gl_MatrixMode *)c; glMatrixMode(s->a0); return 0; }
        case 15: { auto *s = (const struct gl_MultMatrixd *)c; glMultMatrixd((const GLdouble *)s->a0); return 0; }
        case 16: { glPopMatrix(); return 0; }
        case 17: { glPushMatrix(); return 0; }
        case 18: { auto *s = (const struct gl_Scalef *)c; glScalef(s->a0,s->a1,s->a2); return 0; }
        case 19: { auto *s = (const struct gl_Translatef *)c; glTranslatef(s->a0,s->a1,s->a2); return 0; }
        case 20: { auto *s = (const struct gl_Vertex2f *)c; glVertex2f(s->a0,s->a1); return 0; }
        case 21: { auto *s = (const struct gl_Vertex3f *)c; glVertex3f(s->a0,s->a1,s->a2); return 0; }
        case 22: { auto *s = (const struct gl_VertexPointer *)c; glVertexPointer(s->a0,s->a1,s->a2,s->a3); return 0; }
        case 23: { auto *s = (const struct gl_Viewport *)c; glViewport(s->a0,s->a1,s->a2,s->a3); return 0; }
        case 24: { auto *s = (const double *)c; gluPerspective(s[0],s[1],s[2],s[3]); return 0; }
        }
        return 0;
    }
    return 0;
}
