# Local build of bt.exe and the unit tests with Zig, cross-compiling from Linux or WSL to
# x86_64-windows-gnu (MinGW ABI, static libc++). It is for iterating quickly; release MSIs still
# come from the MSVC build on CI.
#
#   scripts/zig/fetch-deps.sh          once, downloads the third-party sources
#   make -f scripts/zig/Makefile -j    builds out/zig/bt.exe and out/zig/test1.exe
#   make -f scripts/zig/Makefile test  also runs the tests (needs WSL to start a .exe)
#
# Run it from the repository root.

ZIG     ?= zig
TARGET  := x86_64-windows-gnu
OUT     := out/zig
DEPS    := $(OUT)/deps
OBJ     := $(OUT)/obj
GEN     := $(OUT)/gen

VERSION := 6.3.2
VMAJOR  := 6
VMINOR  := 3
VPATCH  := 2

DEFS    := -DUNICODE -D_UNICODE -DNOMINMAX
INCS    := -I. -I$(GEN) -I$(GEN)/case \
           -I$(DEPS)/nlohmann-json/single_include \
           -I$(DEPS)/simpleini \
           -I$(DEPS)/fkyaml/single_include \
           -I$(DEPS)/magic-enum/include \
           -I$(DEPS)/csv2/include \
           -I$(DEPS)/tinyxml2 \
           -I$(DEPS)/lua/src \
           -I$(DEPS)/sqlite3
CXXFLAGS := -target $(TARGET) -std=c++23 -O2 $(DEFS) $(INCS) -MMD -MP \
            -Wno-unused-command-line-argument -Wno-nonportable-include-path -Wno-pragma-pack
CFLAGS   := -target $(TARGET) -O2 -MMD -MP

# the libraries #pragma comment(lib) names for MSVC, plus the ones CMake links
WINLIBS := -lcomctl32 -lgdiplus -lshlwapi -ldwmapi -luxtheme -lwinhttp -lpsapi -lpdh -lversion \
           -lcomdlg32 -lshcore -lmsimg32 -lole32 -loleaut32 -lshell32 -luuid \
           -lgdi32 -luser32 -ladvapi32 -lkernel32 -lws2_32 -lcrypt32 -lntdll

CORE_SRC := res.cpp globals.cpp cmdline.cpp state.cpp \
            $(wildcard app/*.cpp app/ui/*.cpp app/pipeline/*.cpp common/*.cpp common/win32/*.cpp)
LUA_SRC  := $(filter-out $(DEPS)/lua/src/lua.c $(DEPS)/lua/src/luac.c,$(wildcard $(DEPS)/lua/src/*.c))
DEP_C    := $(LUA_SRC) $(DEPS)/sqlite3/sqlite3.c
DEP_CXX  := $(DEPS)/tinyxml2/tinyxml2.cpp
TEST_SRC := $(wildcard tests/*.cpp)
GTEST_SRC := $(DEPS)/gtest/googletest/src/gtest-all.cc $(DEPS)/gtest/googlemock/src/gmock-all.cc \
             $(DEPS)/gtest/googletest/src/gtest_main.cc
GTEST_INC := -I$(DEPS)/gtest/googletest/include -I$(DEPS)/gtest/googletest \
             -I$(DEPS)/gtest/googlemock/include -I$(DEPS)/gtest/googlemock

obj = $(patsubst %,$(OBJ)/%.o,$(subst $(DEPS)/,deps/,$(1)))

CORE_OBJ  := $(call obj,$(CORE_SRC) $(DEP_C) $(DEP_CXX))
TEST_OBJ  := $(call obj,$(TEST_SRC) $(GTEST_SRC))

.PHONY: all test clean
all: $(OUT)/bt.exe $(OUT)/test1.exe

$(GEN)/globals.h: globals.h.in scripts/zig/Makefile
	@mkdir -p $(@D)
	sed -e 's/@PROJECT_SLUG@/bt/g' -e 's/@PROJECT_NAME@/Browser Tamer/g' \
	    -e 's|@PROJECT_HOMEPAGE_URL@|https://www.aloneguid.uk/projects/bt/|g' \
	    -e 's/@PROJECT_VERSION@/$(VERSION)/g' $< > $@

$(GEN)/bt.rc: bt.rc.in scripts/zig/Makefile
	@mkdir -p $(@D)
	sed -e 's/@PROJECT_SLUG@/bt/g' -e 's/@PROJECT_VERSION@/$(VERSION)/g' \
	    -e 's/@PROJECT_VERSION_MAJOR@/$(VMAJOR)/g' -e 's/@PROJECT_VERSION_MINOR@/$(VMINOR)/g' \
	    -e 's/@PROJECT_VERSION_PATCH@/$(VPATCH)/g' -e "s/@CURRENT_YEAR@/$$(date +%Y)/g" \
	    -e 's|"\([a-z]*\.ico\)"|"../../../\1"|g' $< > $@
	echo '1 24 "../../../bt.manifest"' >> $@

# The sources spell some Windows headers the way MSVC accepts them (Windows.h); the MinGW headers
# are lower case, which matters on a case-sensitive file system. ShlObj_core.h is shlobj.h there.
CASE_SHIMS := Windows.h:windows.h WinUser.h:winuser.h Psapi.h:psapi.h Pdh.h:pdh.h PdhMsg.h:pdhmsg.h \
              ShlObj_core.h:shlobj.h
$(GEN)/case/.done: scripts/zig/Makefile
	@mkdir -p $(@D)
	@for m in $(CASE_SHIMS); do echo "#include <$${m#*:}>" > $(@D)/$${m%%:*}; done
	@touch $@

$(OBJ)/%.cpp.o: %.cpp $(GEN)/globals.h $(GEN)/case/.done
	@mkdir -p $(@D)
	$(ZIG) c++ $(CXXFLAGS) -c $< -o $@

$(OBJ)/deps/%.cpp.o: $(DEPS)/%.cpp $(GEN)/case/.done
	@mkdir -p $(@D)
	$(ZIG) c++ $(CXXFLAGS) -c $< -o $@

$(OBJ)/deps/%.cc.o: $(DEPS)/%.cc
	@mkdir -p $(@D)
	$(ZIG) c++ $(CXXFLAGS) $(GTEST_INC) -c $< -o $@

$(OBJ)/tests/%.cpp.o: tests/%.cpp $(GEN)/globals.h $(GEN)/case/.done
	@mkdir -p $(@D)
	$(ZIG) c++ $(CXXFLAGS) $(GTEST_INC) -c $< -o $@

$(OBJ)/deps/%.c.o: $(DEPS)/%.c
	@mkdir -p $(@D)
	$(ZIG) cc $(CFLAGS) -c $< -o $@

$(OBJ)/bt.res: $(GEN)/bt.rc bt.manifest icon.ico
	@mkdir -p $(@D)
	$(ZIG) rc /fo $@ $<

$(OUT)/bt.exe: $(OBJ)/bt.cpp.o $(CORE_OBJ) $(OBJ)/bt.res
	$(ZIG) c++ -target $(TARGET) -municode -Wl,--subsystem,windows -o $@ $^ $(WINLIBS)
	cp app/pipeline/clearurls_rules.json $(OUT)/ 2>/dev/null || true

$(OUT)/test1.exe: $(TEST_OBJ) $(CORE_OBJ)
	$(ZIG) c++ -target $(TARGET) -o $@ $^ $(WINLIBS)

test: $(OUT)/test1.exe
	cd $(OUT) && ./test1.exe --gtest_brief=1

clean:
	rm -rf $(OBJ) $(GEN) $(OUT)/bt.exe $(OUT)/test1.exe

-include $(shell find $(OBJ) -name '*.d' 2>/dev/null)
