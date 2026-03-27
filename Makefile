OPENSCAD := /Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD
SCAD      := enclosure.scad

preview:
	$(OPENSCAD) \
	  --colorscheme="Nature" \
	  --imgsize=3200,1800 \
	  --camera=0,0,0,50,0,30,360 \
	  -o /tmp/enclosure_raw.png $(SCAD)
	magick /tmp/enclosure_raw.png \
	  -fuzz 3% -fill none \
	  -draw "color 0,0 floodfill" \
	  -draw "color 1660,800 floodfill" \
	  -resize 1600x900 \
	  preview.png

front:
	$(OPENSCAD) --render -D 'RENDER="front"' -D 'PRINT_MODE=true' \
	  -o enclosure-front.stl $(SCAD)

back:
	$(OPENSCAD) --render -D 'RENDER="back"' -D 'PRINT_MODE=true' \
	  -o enclosure-back.stl $(SCAD)

stl: front back

.PHONY: preview front back stl
