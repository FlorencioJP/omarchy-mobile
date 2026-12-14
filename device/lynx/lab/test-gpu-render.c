// SPDX-License-Identifier: MIT
// Off-screen GPU submission/readback, independent of the live desktop.
#include <assert.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <gbm.h>
#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GLES2/gl2.h>

int main(void)
{
	int fd = open("/dev/dri/renderD128", O_RDWR | O_CLOEXEC);
	assert(fd >= 0);
	struct gbm_device *gbm = gbm_create_device(fd);
	assert(gbm);
	EGLDisplay display = eglGetPlatformDisplay(EGL_PLATFORM_GBM_KHR, gbm, NULL);
	assert(display != EGL_NO_DISPLAY && eglInitialize(display, NULL, NULL));
	assert(eglBindAPI(EGL_OPENGL_ES_API));
	EGLint attrs[] = {EGL_RENDERABLE_TYPE, EGL_OPENGL_ES2_BIT, EGL_SURFACE_TYPE, 0, EGL_NONE};
	EGLConfig config;
	EGLint count;
	assert(eglChooseConfig(display, attrs, &config, 1, &count) && count == 1);
	EGLint context_attrs[] = {EGL_CONTEXT_CLIENT_VERSION, 2, EGL_NONE};
	EGLContext context = eglCreateContext(display, config, EGL_NO_CONTEXT, context_attrs);
	assert(context != EGL_NO_CONTEXT);
	assert(eglMakeCurrent(display, EGL_NO_SURFACE, EGL_NO_SURFACE, context));
	const char *renderer = (const char *)glGetString(GL_RENDERER);
	assert(renderer && strstr(renderer, "Mali"));
	GLuint texture, framebuffer;
	glGenTextures(1, &texture);
	glBindTexture(GL_TEXTURE_2D, texture);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, 4, 4, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);
	glGenFramebuffers(1, &framebuffer);
	glBindFramebuffer(GL_FRAMEBUFFER, framebuffer);
	glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, texture, 0);
	assert(glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE);
	glClearColor(1, 0, 0, 1);
	glClear(GL_COLOR_BUFFER_BIT);
	glFinish();
	unsigned char pixel[4] = {0};
	glReadPixels(0, 0, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, pixel);
	assert(glGetError() == GL_NO_ERROR && pixel[0] == 255 && pixel[1] == 0 && pixel[2] == 0);
	printf("GPU_RENDER_READBACK_OK renderer=%s\n", renderer);
	glDeleteFramebuffers(1, &framebuffer);
	glDeleteTextures(1, &texture);
	eglMakeCurrent(display, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
	eglDestroyContext(display, context);
	eglTerminate(display);
	gbm_device_destroy(gbm);
	close(fd);
}
