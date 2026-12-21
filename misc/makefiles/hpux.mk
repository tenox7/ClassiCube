SOURCE_DIRS := src third_party/bearssl
BUILD_DIR	:= build/hpux
TARGET 		:= ClassiCube
DIST_NAME	:= ClassiCube

# HP-UX 11 PA-RISC, 64-bit. Build: /opt/OpenSource/bin/gmake -f misc/makefiles/hpux.mk RELEASE=1
# gcc for hppa64, X11 64-bit libraries, HP's OpenGL 64-bit libraries
CC         := /usr/local/pa20_64/bin/gcc
X_LIB_DIR  := /usr/lib/pa20_64
GL_LIB_DIR := /opt/graphics/OpenGL/lib/pa20_64

# _HPUX_SOURCE: HP-UX 11.11 knows UNIX 98 at most, _XOPEN_SOURCE=600 alone hides too much
# HPOGL_SUPPRESS_FAST_API: in case HP's <GL/gl.h> gets included; gcc can't compile glHpInt.h
CFLAGS	:= -std=c99 -D_POSIX_C_SOURCE=200112L -D_XOPEN_SOURCE=600 -D_HPUX_SOURCE -D_REENTRANT -DHPOGL_SUPPRESS_FAST_API -fno-ident
# HP ld: no -rdynamic, and no hidden visibility (crt0 needs main exported). libGL first: it needs libXext (XShm, Xdbe), libm and libpthread
LDFLAGS := -L$(X_LIB_DIR) -L$(GL_LIB_DIR)
LIBS    := -lGL -lXext -lXi -lX11 -lm -lpthread -lrt
include misc/makefiles/common_config.mk


#---------------------------------------------------------------------------------
# HP-UX's gmake is 3.79.1: no "else ifeq", no order-only prerequisites,
# so not common_build.mk and common_targets.mk
#---------------------------------------------------------------------------------
C_SOURCES := $(foreach dir,$(SOURCE_DIRS),$(wildcard $(dir)/*.c))
C_OBJECTS := $(patsubst %.c,$(BUILD_DIR)/%.o,$(C_SOURCES))
DEPFILES  := $(C_OBJECTS:.o=.d)

all: $(TARGET)

$(TARGET): $(C_OBJECTS)
	$(CC) $(LDFLAGS) $(C_OBJECTS) -o $@ $(LIBS)
	@echo "Successfully compiled executable: $@"

$(BUILD_DIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@ -MMD -MP -MF $(@:.o=.d)

-include $(DEPFILES)

clean:
	rm -f $(TARGET) $(C_OBJECTS) $(DEPFILES)

.PHONY: all clean
