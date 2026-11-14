# Renders every printable part to stl/ and the preview images to img/.
#
#   make            build all STLs
#   make png        rebuild the preview renders
#   make clean

OPENSCAD ?= $(shell command -v openscad 2>/dev/null || echo /Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD)

MAIN  := dfrobot_gas_case.scad
STORAGE_MAIN := dfrobot_gas_storage.scad
SRC   := $(MAIN) $(STORAGE_MAIN) $(wildcard src/*.scad)
PARTS := base shroud cover leg
STORAGE_PARTS := tray lid

STL := $(PARTS:%=stl/%.stl) $(STORAGE_PARTS:%=stl/%.stl)
PNG := img/assembly.png img/exploded.png img/layout.png \
       img/base.png img/shroud.png img/cover.png \
       img/storage.png img/storage_exploded.png img/storage_layout.png \
       img/tray.png img/lid.png

CAM_ISO  := 0,0,0,62,0,35,0
CAM_PART := 0,0,0,55,0,25,0

.PHONY: all png clean
all: $(STL)

define MAIN_STL_RULE
stl/$(1).stl: $$(SRC) | stl
	$$(OPENSCAD) -o $$@ -D 'part="$(1)"' $$(MAIN)
endef
$(foreach p,$(PARTS),$(eval $(call MAIN_STL_RULE,$(p))))

define STORAGE_STL_RULE
stl/$(1).stl: $$(SRC) | stl
	$$(OPENSCAD) -o $$@ -D 'part="$(1)"' $$(STORAGE_MAIN)
endef
$(foreach p,$(STORAGE_PARTS),$(eval $(call STORAGE_STL_RULE,$(p))))

png: $(PNG)

img/assembly.png: $(SRC) | img
	$(OPENSCAD) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=$(CAM_ISO) --colorscheme=Tomorrow -D 'part="assembly"' $(MAIN)

img/exploded.png: $(SRC) | img
	$(OPENSCAD) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=0,0,0,68,0,35,0 --colorscheme=Tomorrow \
		-D 'part="assembly"' -D 'explode_gap=18' $(MAIN)

img/layout.png: $(SRC) | img
	$(OPENSCAD) -o $@ --imgsize=1200,950 --projection=o --autocenter --viewall \
		--camera=0,0,0,0,0,0,0 --colorscheme=Tomorrow -D 'part="layout"' $(MAIN)

img/storage.png: $(SRC) | img
	$(OPENSCAD) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=$(CAM_ISO) --colorscheme=Tomorrow -D 'part="storage"' $(STORAGE_MAIN)

img/storage_exploded.png: $(SRC) | img
	$(OPENSCAD) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=0,0,0,68,0,35,0 --colorscheme=Tomorrow \
		-D 'part="storage"' -D 'explode_gap=18' $(STORAGE_MAIN)

img/storage_layout.png: $(SRC) | img
	$(OPENSCAD) -o $@ --imgsize=1200,950 --projection=o --autocenter --viewall \
		--camera=0,0,0,0,0,0,0 --colorscheme=Tomorrow \
		-D 'part="storage_layout"' $(STORAGE_MAIN)

img/base.png img/shroud.png img/cover.png: $(SRC) | img
	$(OPENSCAD) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=$(CAM_PART) --colorscheme=Tomorrow \
		-D 'part="$(basename $(notdir $@))"' $(MAIN)

img/tray.png img/lid.png: $(SRC) | img
	$(OPENSCAD) -o $@ --imgsize=1100,850 --autocenter --viewall \
		--camera=$(CAM_PART) --colorscheme=Tomorrow \
		-D 'part="$(basename $(notdir $@))"' $(STORAGE_MAIN)

stl img:
	mkdir -p $@

clean:
	rm -rf stl
