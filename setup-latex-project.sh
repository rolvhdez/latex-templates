#!/bin/bash

# Script to create a minimal LaTeX project structure
# Usage: ./setup-latex-project.sh [project-name]

set -e

PROJECT_NAME="${1:-my-latex-project}"

echo "Creating LaTeX project: $PROJECT_NAME"

# Create project directory
mkdir -p "$PROJECT_NAME/img"
cd "$PROJECT_NAME"

# Create main.tex
cat > main.tex << 'EOF'
\documentclass[10pt, letterpaper]{article}

% Packages
\usepackage[utf8]{inputenc}
\usepackage{graphicx}
\usepackage{xcolor}
\usepackage{hyperref}
\usepackage{amsmath}
\usepackage[margin=1in]{geometry}
\usepackage[backend=biber,style=apa]{biblatex}

% Extra config
\addbibresource{bibliography.bib}
\hypersetup{
  colorlinks=true,   % false: boxed links; true: colored text
  linkcolor=blue,    % color of internal links (sections, pages, etc.)
  citecolor=blue,   % color of citation links
  urlcolor=blue,  % color of URL links
  filecolor=blue,    % color of file links
  pdfborder={0 0 0}, % remove border around links (if colorlinks=false)
}

% Title information
\title{My Document}
\author{Author Name}
\date{\today}

\begin{document}

\maketitle

\begin{abstract}
This is a minimal abstract.
\end{abstract}

\section{Introduction}
This is the introduction section \parencite{knuth1984}.

\section{Methods}
Describe your methods here.

\begin{figure}[htpb]
    \centering
    \includegraphics[width=0.6\textwidth]{example-image-a}
    \caption{Example figure caption}
    \label{fig:example}
\end{figure}

\section{Results}
Present your results here.

\printbibliography

\end{document}
EOF

# Create bibliography.bib
cat > bibliography.bib << 'EOF'
@book{knuth1984,
  title={The TeXbook},
  author={Knuth, Donald E.},
  year={1984},
  publisher={Addison-Wesley}
}

@article{lamport1994,
  title={LaTeX: A Document Preparation System},
  author={Lamport, Leslie},
  year={1994},
  publisher={Addison-Wesley}
}
EOF

# Create Makefile
cat > Makefile << 'EOF'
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
EOF

echo ""
echo "LaTeX project created successfully!"
echo "Project structure:"
echo "  $PROJECT_NAME/"
echo "  ├── main.tex"
echo "  ├── bibliography.bib"
echo "  ├── Makefile"
echo "  └── figures/"
echo ""
echo "To build: cd $PROJECT_NAME && make"
