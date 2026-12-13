SHELL = sh.exe

.SUFFIXES: .c .cpp .o .obj .exe .sym

CC := gcc
CXX := g++
CFLAGS :=
CXXFLAGS :=

LD := g++
LDFLAGS :=

RM := rm -f

TEST_DIRS := . c99 c11 cext cxx11
TEST_SRCS := $(foreach d,$(TEST_DIRS),$(wildcard $(d)/*.c) $(wildcard $(d)/*.cpp))
TEST_OBJS := $(foreach s,$(TEST_SRCS),$(s:$(suffix $(s))=.o))
TEST_EXES-no := ./qt6_ice%
TEST_EXES := $(filter-out $(TEST_EXES-no),$(TEST_OBJS:.o=.exe) $(TEST_OBJS:.o=_omf.exe))
TEST_ETC := ./qt6_ice.o ./qt6_ice.obj

CLEAN_ETC :=

%.o : %.c
	$(CC) $(CFLAGS) -c -o $@ $<

%.obj : %.c
	$(CC) $(CFLAGS) -Zomf -c -o $@ $<

%.o : %.cpp
	$(CXX) $(CXXFLAGS) -c -o $@ $<

%.obj : %.cpp
	$(CXX) $(CXXFLAGS) -Zomf -c -o $@ $<

%.exe : %.o
	$(LD) $(LDFLAGS) -o $@ $^
	./$@ > /dev/null

%_omf.exe : %.obj
	$(LD) $(LDFLAGS) -Zomf -o $@ $^
	./$@ > /dev/null

.PHONY: all clean

all : $(TEST_EXES) $(TEST_ETC)

c99/%.o   : CFLAGS += -std=c99
c99/%.obj : CFLAGS += -std=c99

c11/%.o   : CFLAGS += -std=c11
c11/%.obj : CFLAGS += -std=c11

cxx11/%.o   : CXXFLAGS += -std=c++11
cxx11/%.obj : CXXFLAGS += -std=c++11

callconv.o : callconv.c
	$(CC) $(CFLAGS) -c -o $@ $<
	emxexp $@ > $(@:.o=.sym)

CLEAN_ETC += callconv.sym defexename_omf.c a.exe

stack_protector_strong.o  : CFLAGS += -fstack-protector-strong
stack_protector_strong.obj: CFLAGS += -fstack-protector-strong

stack_protector_strong.exe    : LDFLAGS += -fstack-protector-strong
stack_protector_strong_omf.exe: LDFLAGS += -fstack-protector-strong

qt6_ice.o  : CXXFLAGS += -g -O2 -std=gnu++17
qt6_ice.obj: CXXFLAGS += -g -O2 -std=gnu++17

defexename.exe: defexename.c
	$(RM) $@
	$(LD) $(LDFLAGS) $<
	-test -f $@ > /dev/null

defexename_omf.exe: defexename.c
	cp -f $< $(<:.c=_omf.c)
	$(RM) $@
	$(LD) $(LDFLAGS) -Zomf $(<:.c=_omf.c)
	$(RM) $(<:.c=_omf.c)
	-test -f $@ > /dev/null

clean :
	$(RM) $(TEST_OBJS)
	$(RM) $(TEST_OBJS:.o=.obj)
	$(RM) $(TEST_EXES)
	$(RM) $(CLEAN_ETC)

