// Minimal Switch homebrew: SDL2 window + desktop GL 4.3 core (switch-mesa) drawing one triangle for 10 s.
// Purpose: check whether an emulator (Citron) can execute shaders compiled by Mesa nouveau at all.
#include <SDL.h>
#include <EGL/egl.h>
#include <stdio.h>
typedef unsigned int GLuint; typedef int GLint; typedef unsigned int GLenum; typedef char GLchar;
static GLuint (*glCreateShader_)(GLenum); static void (*glShaderSource_)(GLuint,int,const GLchar**,const GLint*);
static void (*glCompileShader_)(GLuint); static GLuint (*glCreateProgram_)(void); static void (*glAttachShader_)(GLuint,GLuint);
static void (*glLinkProgram_)(GLuint); static void (*glUseProgram_)(GLuint); static void (*glGenVertexArrays_)(int,GLuint*);
static void (*glBindVertexArray_)(GLuint); static void (*glDrawArrays_)(GLenum,GLint,int); static void (*glClearColor_)(float,float,float,float);
static void (*glClear_)(unsigned);
#define L(n) *(void**)&n##_ = SDL_GL_GetProcAddress(#n)
int main(int argc, char **argv)
{
    FILE *log = fopen("sdmc:/switch/gow/gltest.txt", "w");
    SDL_Init(SDL_INIT_VIDEO);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_CORE);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 4); SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 3);
    SDL_Window *w = SDL_CreateWindow("gltest", 0, 0, 1280, 720, SDL_WINDOW_OPENGL);
    SDL_GLContext c = SDL_GL_CreateContext(w);
    fprintf(log, "window %p context %p\n", (void*)w, c); fflush(log);
    L(glCreateShader); L(glShaderSource); L(glCompileShader); L(glCreateProgram); L(glAttachShader); L(glLinkProgram);
    L(glUseProgram); L(glGenVertexArrays); L(glBindVertexArray); L(glDrawArrays); L(glClearColor); L(glClear);
    const char *vs = "#version 430 core\nvoid main(){vec2 p[3]=vec2[](vec2(-.5,-.5),vec2(.5,-.5),vec2(0,.5));gl_Position=vec4(p[gl_VertexID],0,1);}";
    const char *fs = "#version 430 core\nout vec4 o;void main(){o=vec4(1,.5,0,1);}";
    GLuint v = glCreateShader_(0x8B31), f = glCreateShader_(0x8B30), p = glCreateProgram_(), vao = 0;
    glShaderSource_(v,1,&vs,0); glCompileShader_(v); glShaderSource_(f,1,&fs,0); glCompileShader_(f);
    glAttachShader_(p,v); glAttachShader_(p,f); glLinkProgram_(p); glGenVertexArrays_(1,&vao);
    fprintf(log, "program %u, drawing\n", p); fflush(log);
    for (int i = 0; i < 600; ++i)
    {
        glClearColor_(0,0,.3f,1); glClear_(0x4000); glUseProgram_(p); glBindVertexArray_(vao); glDrawArrays_(4,0,3);
        SDL_GL_SwapWindow(w);
        if (i == 0 || i == 599) { fprintf(log, "frame %d ok\n", i); fflush(log); }
    }
    fclose(log);
    SDL_Quit();
    return 0;
}
