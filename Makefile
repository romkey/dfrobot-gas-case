# Renders every printable part to stl/ and 3mf/, and the preview images to img/.
#
#   make            build everything printable: STLs, plain and retro 3MFs
#   make stl        plain STLs only
#   make 3mf        plain and retro 3MFs of the active case
#   make png        rebuild the preview renders
#   make clean      delete the STLs and 3MFs that the above generate
#
# Add -j4 to build in parallel. RETRO passes extra settings to the retro build:
#
#   make -B 3mf RETRO='-D retro_emblem=\"atom\" -D retro_fins=false'

OPENSCAD ?= $(shell command -v openscad 2>/dev/null || echo /Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD)
# The Manifold backend is far quicker, where this OpenSCAD has it.
SCADFLAGS ?= $(shell $(OPENSCAD) --help 2>&1 | grep -q -e --backend && echo --backend Manifold)
SCADFLAGS := $(SCADFLAGS)
PYTHON   ?= python3
PACK     := tools/pack3mf.py

MAIN  := dfrobot_gas_case.scad
STORAGE_MAIN := dfrobot_gas_storage.scad
SRC   := $(MAIN) $(STORAGE_MAIN) $(wildcard src/*.scad)
PARTS := base shroud cover leg
STORAGE_PARTS := tray lid

STL := $(PARTS:%=stl/%.stl) $(STORAGE_PARTS:%=stl/%.stl)

# Retro parts are exported once per colour and packed into one 3MF. Slicers
# disagree about how to store that, so there are two sets; see tools/pack3mf.py.
# The base has no trim, so the plain one serves everywhere.
RETRO        ?=
TWO_TONE     := shroud cover leg
RETRO_STL    := $(TWO_TONE:%=build/%-body.stl) $(TWO_TONE:%=build/%-accent.stl)
PLAIN_3MF    := $(PARTS:%=3mf/plain/%.3mf)
EXTRUDER_3MF := $(TWO_TONE:%=3mf/retro/extruder/%.3mf)
FILAMENT_3MF := $(TWO_TONE:%=3mf/retro/filament/%.3mf)
RETRO_BASE   := 3mf/retro/extruder/base.3mf 3mf/retro/filament/base.3mf
ALL_3MF      := $(PLAIN_3MF) $(EXTRUDER_3MF) $(FILAMENT_3MF) $(RETRO_BASE)

# One file prints the whole set of legs.
COPIES_leg := --copies 4

PNG := img/assembly.png img/exploded.png img/layout.png \
       img/base.png img/shroud.png img/cover.png \
       img/storage.png img/storage_exploded.png img/storage_layout.png \
       img/tray.png img/lid.png \
       img/retro.png img/retro_exploded.png img/retro_top.png

CAM_ISO  := 0,0,0,62,0,35,0
CAM_PART := 0,0,0,55,0,25,0

.PHONY: all stl 3mf png clean
.DELETE_ON_ERROR:
all: stl 3mf
stl: $(STL)
3mf: $(ALL_3MF)

define MAIN_STL_RULE
stl/$(1).stl: $$(SRC)
	@mkdir -p $$(@D)
	$$(OPENSCAD) $$(SCADFLAGS) -o $$@ -D 'part="$(1)"' $$(MAIN)
endef
$(foreach p,$(PARTS),$(eval $(call MAIN_STL_RULE,$(p))))

define STORAGE_STL_RULE
stl/$(1).stl: $$(SRC)
	@mkdir -p $$(@D)
	$$(OPENSCAD) $$(SCADFLAGS) -o $$@ -D 'part="$(1)"' $$(STORAGE_MAIN)
endef
$(foreach p,$(STORAGE_PARTS),$(eval $(call STORAGE_STL_RULE,$(p))))

define RETRO_STL_RULE
build/$(1)-$(2).stl: $$(SRC)
	@mkdir -p $$(@D)
	$$(OPENSCAD) $$(SCADFLAGS) -o $$@ -D retro=true $$(RETRO) -D 'part="$(1)"' \
		-D 'color_part="$(2)"' $$(MAIN)
endef
$(foreach p,$(TWO_TONE),$(foreach c,body accent,$(eval $(call RETRO_STL_RULE,$(p),$(c)))))

$(PLAIN_3MF): 3mf/plain/%.3mf: stl/%.stl $(PACK)
	@mkdir -p $(@D)
	$(PYTHON) $(PACK) -o $@ --name $* $(COPIES_$*) $<

$(EXTRUDER_3MF): 3mf/retro/extruder/%.3mf: build/%-body.stl build/%-accent.stl $(PACK)
	@mkdir -p $(@D)
	$(PYTHON) $(PACK) -o $@ --name $* --layout runs $(COPIES_$*) $(filter %.stl,$^)

$(FILAMENT_3MF): 3mf/retro/filament/%.3mf: build/%-body.stl build/%-accent.stl $(PACK)
	@mkdir -p $(@D)
	$(PYTHON) $(PACK) -o $@ --name $* --layout components $(COPIES_$*) $(filter %.stl,$^)

$(RETRO_BASE): 3mf/plain/base.3mf
	@mkdir -p $(@D)
	cp $< $@

png: $(PNG)

img/assembly.png: $(SRC) | img
	$(OPENSCAD) $(SCADFLAGS) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=$(CAM_ISO) --colorscheme=Tomorrow -D 'part="assembly"' $(MAIN)

img/exploded.png: $(SRC) | img
	$(OPENSCAD) $(SCADFLAGS) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=0,0,0,68,0,35,0 --colorscheme=Tomorrow \
		-D 'part="assembly"' -D 'explode_gap=18' $(MAIN)

img/layout.png: $(SRC) | img
	$(OPENSCAD) $(SCADFLAGS) -o $@ --imgsize=1200,950 --projection=o --autocenter --viewall \
		--camera=0,0,0,0,0,0,0 --colorscheme=Tomorrow -D 'part="layout"' $(MAIN)

img/storage.png: $(SRC) | img
	$(OPENSCAD) $(SCADFLAGS) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=$(CAM_ISO) --colorscheme=Tomorrow -D 'part="storage"' $(STORAGE_MAIN)

img/storage_exploded.png: $(SRC) | img
	$(OPENSCAD) $(SCADFLAGS) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=0,0,0,68,0,35,0 --colorscheme=Tomorrow \
		-D 'part="storage"' -D 'explode_gap=18' $(STORAGE_MAIN)

img/storage_layout.png: $(SRC) | img
	$(OPENSCAD) $(SCADFLAGS) -o $@ --imgsize=1200,950 --projection=o --autocenter --viewall \
		--camera=0,0,0,0,0,0,0 --colorscheme=Tomorrow \
		-D 'part="storage_layout"' $(STORAGE_MAIN)

img/base.png img/shroud.png img/cover.png: $(SRC) | img
	$(OPENSCAD) $(SCADFLAGS) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=$(CAM_PART) --colorscheme=Tomorrow \
		-D 'part="$(basename $(notdir $@))"' $(MAIN)

img/tray.png img/lid.png: $(SRC) | img
	$(OPENSCAD) $(SCADFLAGS) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=$(CAM_PART) --colorscheme=Tomorrow \
		-D 'part="$(basename $(notdir $@))"' $(STORAGE_MAIN)

RETRO_PNG = $(OPENSCAD) $(SCADFLAGS) -o $@ --autocenter --viewall --colorscheme=Tomorrow \
	-D retro=true $(RETRO) -D 'part="assembly"'

img/retro.png: $(SRC) | img
	$(RETRO_PNG) --imgsize=1100,850 --camera=$(CAM_ISO) $(MAIN)

img/retro_exploded.png: $(SRC) | img
	$(RETRO_PNG) --imgsize=1100,850 --camera=0,0,0,68,0,35,0 \
		-D 'explode_gap=18' $(MAIN)

img/retro_top.png: $(SRC) | img
	$(RETRO_PNG) --imgsize=1200,950 --projection=o --camera=0,0,0,0,0,0,0 $(MAIN)

img:
	mkdir -p $@

# Only what this file builds: stl/ also holds a hand made project for the lid.
clean:
	rm -f $(STL) $(ALL_3MF) $(RETRO_STL)
