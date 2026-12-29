# Wii Party Foundation - devkitPPC/libogc/GRRLIB build

.SUFFIXES:

ifeq ($(strip $(DEVKITPPC)),)
$(error DEVKITPPC is not set. Run: source scripts/devkit-env.sh)
endif

TOPDIR      := $(abspath $(dir $(word 1,$(MAKEFILE_LIST))))

include $(DEVKITPPC)/wii_rules

TARGET      := wii-party-foundation
BUILD       := build
SOURCES     := $(TOPDIR)/source
DATA        := $(TOPDIR)/data
TEXTURES    := $(TOPDIR)/textures
INCLUDES    :=

CFLAGS      := -g -O2 -Wall $(MACHDEP) $(INCLUDE)
CXXFLAGS    := $(CFLAGS)
LDFLAGS     := -g $(MACHDEP) -Wl,-Map,$(notdir $@).map

# Keep the GRRLIB library order from the official GRRLIB documentation.
LIBS       := -lgrrlib -lpngu `$(PREFIX)pkg-config freetype2 libpng libjpeg --libs` -lfat
LIBS       += -lwiiuse -lbte -logc -lm
LIBDIRS    := $(PORTLIBS)

ifneq ($(BUILD),$(notdir $(CURDIR)))

export OUTPUT       := $(TOPDIR)/$(TARGET)
export VPATH        := $(SOURCES) $(DATA) $(TEXTURES)
export DEPSDIR      := $(CURDIR)/$(BUILD)

CFILES      := $(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.c)))
CPPFILES    := $(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.cpp)))
sFILES      := $(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.s)))
SFILES      := $(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.S)))
BINFILES    := $(foreach dir,$(DATA),$(notdir $(wildcard $(dir)/*.*)))
SCFFILES    := $(foreach dir,$(TEXTURES),$(notdir $(wildcard $(dir)/*.scf)))
TPLFILES    := $(SCFFILES:.scf=.tpl)

ifeq ($(strip $(CPPFILES)),)
export LD := $(CC)
else
export LD := $(CXX)
endif

export OFILES_BIN      := $(addsuffix .o,$(BINFILES)) $(addsuffix .o,$(TPLFILES))
export OFILES_SOURCES  := $(CPPFILES:.cpp=.o) $(CFILES:.c=.o) $(sFILES:.s=.o) $(SFILES:.S=.o)
export OFILES          := $(OFILES_BIN) $(OFILES_SOURCES)
export HFILES          := $(addsuffix .h,$(subst .,_,$(BINFILES))) $(addsuffix .h,$(subst .,_,$(TPLFILES)))
export INCLUDE         := $(foreach dir,$(INCLUDES),-iquote $(CURDIR)/$(dir)) \
                          $(foreach dir,$(LIBDIRS),-I$(dir)/include) \
                          -I$(CURDIR)/$(BUILD) \
                          -I$(LIBOGC_INC)
export LIBPATHS        := -L$(LIBOGC_LIB) $(foreach dir,$(LIBDIRS),-L$(dir)/lib)

.PHONY: all clean run

all: $(BUILD)

$(BUILD):
	@[ -d $@ ] || mkdir -p $@
	@$(MAKE) --no-print-directory -C $(BUILD) -f $(TOPDIR)/Makefile

clean:
	@echo clean ...
	@rm -fr $(BUILD) $(OUTPUT).elf $(OUTPUT).dol $(OUTPUT).elf.map

run: $(OUTPUT).dol
	wiiload $(OUTPUT).dol

else

DEPENDS := $(OFILES:.o=.d)

$(OUTPUT).dol: $(OUTPUT).elf
$(OUTPUT).elf: $(OFILES)
$(OFILES_SOURCES): $(HFILES)

%.jpg.o: %.jpg
	@echo $(notdir $<)
	$(bin2o)

%.png.o: %.png
	@echo $(notdir $<)
	$(bin2o)

%.tpl.o %_tpl.h: %.tpl
	@echo $(notdir $<)
	@$(bin2o)

-include $(DEPENDS)

endif
