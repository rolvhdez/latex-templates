# LaTeX Makefile
# Usage: make, make clean, make view

MAIN = main
PDFVIEWER ?= zathura
BIBER = biber
OUTDIR = build
FLAVOUR = latexmk

.PHONY: all clean view

# Default target
all: $(OUTDIR)/$(MAIN).pdf

# Create output directory
$(OUTDIR):
	mkdir -p $(OUTDIR)

# Build the PDF with the bibliography
$(OUTDIR)/$(MAIN).pdf: $(MAIN).tex bibliography.bib | $(OUTDIR)
	$(FLAVOUR) -pdf -output-directory=$(OUTDIR) $(MAIN).tex
	$(BIBER) --output-directory=$(OUTDIR) $(MAIN)
	$(FLAVOUR) -pdf -output-directory=$(OUTDIR) $(MAIN).tex
	$(FLAVOUR) -pdf -output-directory=$(OUTDIR) $(MAIN).tex

# View the PDF
view: $(OUTDIR)/$(MAIN).pdf
	$(PDFVIEWER) $(OUTDIR)/$(MAIN).pdf &

# Clean auxiliary files (keep PDF)
clean:
	rm -f $(OUTDIR)/*.aux $(OUTDIR)/*.bbl $(OUTDIR)/*.bcf $(OUTDIR)/*.blg \
	$(OUTDIR)/*.fdb_latexmk $(OUTDIR)/*.fls $(OUTDIR)/*.log \
	$(OUTDIR)/*.nav $(OUTDIR)/*.out $(OUTDIR)/*.run.xml \
	$(OUTDIR)/*.snm $(OUTDIR)/*.synctex.gz $(OUTDIR)/*.toc $(OUTDIR)/*.vrb

# Clean everything including PDF
distclean:
	rm -rf $(OUTDIR)

# Watch for changes and rebuild (requires inotify-tools)
watch:
	@echo "Watching for changes..."
	@while inotifywait -e close_write $(MAIN).tex sections/*.tex beamerthemeccgunam.sty mycodestyle.sty 2>/dev/null; do \
	make; \
	done
