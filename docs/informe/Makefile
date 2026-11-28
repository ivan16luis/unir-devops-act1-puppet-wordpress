# Build pipeline for the Activity 1 report (LuaLaTeX + TikZ)
REPO      := ../..
DIAGRAMS  := d1_arquitectura_dual d2_dag_puppet d3_red_seguridad d4_contexto_fintech \
             d5_arbol_proyecto f5_terminal_anotado f6_portal_anotado
DIAG_PDF  := $(addprefix diagramas/,$(addsuffix .pdf,$(DIAGRAMS)))
SRC       := build/src
export TEXINPUTS := $(CURDIR)/preamble//:

.PHONY: all pdf diagramas snippets check clean
all: pdf check

diagramas: $(DIAG_PDF)
diagramas/%.pdf: diagramas/%.tex preamble/tech-icons.sty
	cd diagramas && lualatex -interaction=nonstopmode -halt-on-error $*.tex > /dev/null

# Copies of the real sources with credentials masked (line numbers preserved)
snippets:
	mkdir -p $(SRC)
	sed -E -f preamble/mask-secrets.sed $(REPO)/puppet/manifests/site.pp > $(SRC)/site.pp
	cp $(REPO)/Vagrantfile $(SRC)/Vagrantfile
	sed -e 's/✅/(*@\\textcolor{okGreen}{\\faCheck}@*)/g' -e 's/❌/(*@\\textcolor{cApache}{\\faTimes}@*)/g' \
	    -e 's/⏳/(*@\\faHourglassHalf@*)/g' -e 's/🏆/(*@\\faTrophy@*)/g' -e 's/⚠️/(*@\\faExclamationTriangle@*)/g' \
	    $(REPO)/scripts/test-rubric.sh > $(SRC)/test-rubric.sh

pdf: diagramas snippets
	latexmk -lualatex -bibtex -interaction=nonstopmode -halt-on-error -outdir=build main.tex > /dev/null
	cp build/main.pdf ../informe_actividad1.pdf

check:
	@echo "Pages: $$(pdfinfo ../informe_actividad1.pdf | awk '/^Pages/{print $$2}')"
	@! grep -E "^!|Missing character" build/main.log || (echo "LaTeX errors/missing glyphs"; exit 1)
	@echo "Overfull boxes: $$(grep -c 'Overfull' build/main.log || true)"
	@pdffonts ../informe_actividad1.pdf | awk 'NR>2 && $$2=="Type" && $$3=="3"{bad=1} END{exit bad}' || (echo "Type 3 fonts found"; exit 1)
	@if pdftotext ../informe_actividad1.pdf - | grep -qE "WordpressSecurePass|FintechAdmin"; then echo "CREDENTIALS LEAKED"; exit 1; else echo "Credentials: masked OK"; fi

clean:
	rm -rf build diagramas/*.aux diagramas/*.log
