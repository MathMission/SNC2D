#!/bin/bash
# Compile chaque .tex d'une unité en version élève et enseignante, puis crée le zip de l'unité.
# Usage : ./build.sh unite1   (ou ./build.sh pour toutes les unités et la révision d'examen)
set -e
C=SNC2D
units=${1:-$(ls -d unite*/ examen/ activites/ 2>/dev/null | tr -d /)}
for U in $units; do
  OUT=pdf/$U; mkdir -p $OUT build dist
  for f in $U/*.tex; do
    b=$(basename $f .tex); num=${b%%_*}; kind=${b#*_}
    case $kind in notes) T="Notes_de_cours";; devoir) T="Devoir";; revision) T="Revision";; examenblanc) T="Examen_blanc";; activite) T="Activite";; *) continue;; esac
    [ $U = examen ] && [ $kind = revision ] && T="Revision_examen"
    for v in eleve enseignante; do
      job="${C}_${num}_${T}_${v}"
      [ $U = examen ] && job="${C}_${T}_${num}_${v}" && [ $kind = examenblanc ] && job="${C}_${T}_${v}"
      if [ $v = enseignante ]; then src="\def\ENSEIGNANT{}\input{$f}"; else src="\input{$f}"; fi
      for i in 1 2; do
        TEXINPUTS=.:./$U: xelatex -interaction=nonstopmode -halt-on-error -output-directory=build -jobname="$job" "$src" > build/$job.stdout 2>&1 \
          || { echo "ERREUR dans $f ($v)"; grep -A5 '^!' build/$job.log | head -12; exit 1; }
      done
      cp build/$job.pdf $OUT/
    done
  done
  if [ $U = examen ]; then z=dist/${C}_Revision_examen.zip; elif [ $U = activites ]; then z=dist/${C}_Activites_facultatives.zip; else z=dist/${C}_Unite${U#unite}.zip; fi
  rm -f $z; (cd $OUT && zip -q ../../$z *.pdf)
  echo "$U : $(ls $OUT | wc -l) PDF, $z"
done
zip -q -FS -r dist/${C}_Cours_complet.zip pdf/unite* $(ls -d pdf/examen pdf/activites 2>/dev/null) $(ls plan-de-cours/*.pdf 2>/dev/null)
echo "Cours complet : dist/${C}_Cours_complet.zip"
