#!/bin/bash
# RIORDINA: sposta i file seguendo il piano preparato da Claude (piano.txt).
# NON cancella e NON sovrascrive mai niente.
#   bash riordina.sh           -> PROVA: mostra cosa farebbe, senza toccare niente
#   bash riordina.sh esegui    -> sposta davvero
#   bash riordina.sh annulla   -> rimette tutto com'era
# Il piano ha una riga per spostamento:   origine => destinazione
MODO="${1:-prova}"
PIANO="${2:-$HOME/Downloads/piano.txt}"
REG="$HOME/Documents/registro_riordino.txt"
T="$(printf '\t')"
N=0; SALTATI=0

completo() { case "$1" in "~/"*) printf '%s' "$HOME/${1#\~/}";; *) printf '%s' "$1";; esac; }
permesso() { # solo dentro la cartella utente o su dischi esterni, mai file di sistema o nascosti
  case "$1" in *"/../"*|*"/.."|*"/./"*|*"/."*|*"$T"*) return 1;; esac
  case "$1" in "$HOME/Library"|"$HOME/Library/"*) return 1;; "$HOME/"?*|/Volumes/*/?*) return 0;; esac
  return 1
}
salta() { echo "  SALTATO ($1): $2"; SALTATI=$((SALTATI+1)); }

case "$MODO" in
prova|esegui)
  [ -f "$PIANO" ] || { echo "Non trovo il piano: $PIANO"; exit 1; }
  if [ "$MODO" = esegui ]; then mkdir -p "$HOME/Documents" && touch "$REG" || { echo "Non riesco a scrivere il registro: mi fermo."; exit 1; }; fi
  while IFS= read -r riga || [ -n "$riga" ]; do
    riga="${riga%$'\r'}"
    case "$riga" in ""|"#"*) continue;; *" => "*) ;; *) salta "riga non valida" "$riga"; continue;; esac
    a="$(completo "${riga%% => *}")"; b="$(completo "${riga#* => }")"
    a="${a%/}"; b="${b%/}"
    permesso "$a" && permesso "$b" || { salta "posizione non permessa" "$riga"; continue; }
    case "$a" in "$HOME/Desktop"|"$HOME/Documents"|"$HOME/Downloads"|"$HOME/Movies"|"$HOME/Music"|"$HOME/Pictures") salta "cartella principale del Mac" "$a"; continue;; esac
    [ -e "$a" ] || { salta "non trovato" "$a"; continue; }
    [ -e "$b" ] && { salta "esiste gia" "$b"; continue; }
    case "$b/" in "$a/"*) salta "dentro se stesso" "$a"; continue;; esac
    if [ "$MODO" = prova ]; then echo "  $a"; echo "     -> $b"; N=$((N+1)); continue; fi
    # segna nel registro le cartelle nuove, cosi "annulla" puo toglierle se restano vuote
    d="$(dirname "$b")"; nuove=""
    while [ ! -d "$d" ] && [ "$d" != / ]; do nuove="D$T$d
$nuove"; d="$(dirname "$d")"; done
    mkdir -p "$(dirname "$b")" || { salta "cartella non creata" "$b"; continue; }
    printf '%s' "$nuove" >> "$REG"
    if mv -n "$a" "$b" && [ -e "$b" ] && [ ! -e "$a" ]; then printf 'M\t%s\t%s\n' "$a" "$b" >> "$REG"; N=$((N+1))
    else salta "errore nello spostamento" "$a"; fi
  done < "$PIANO"
  echo
  if [ "$MODO" = prova ]; then echo "PROVA: farei $N spostamenti, $SALTATI saltati. Non ho toccato niente."
  else echo "FATTO: $N spostamenti, $SALTATI saltati. Per tornare indietro: bash riordina.sh annulla"; fi;;
annulla)
  [ -s "$REG" ] || { echo "Nessun registro: niente da annullare."; exit 1; }
  RESTO="$REG.resto"; : > "$RESTO"
  while IFS="$T" read -r tipo a b; do
    if [ "$tipo" = M ]; then
      if [ -e "$b" ] && [ ! -e "$a" ] && mkdir -p "$(dirname "$a")" && mv -n "$b" "$a" && [ ! -e "$b" ]; then N=$((N+1))
      else salta "non rimesso a posto" "$b"; printf 'M\t%s\t%s\n' "$a" "$b" >> "$RESTO"; fi
    elif [ "$tipo" = D ]; then
      [ "$(ls -A "$a" 2>/dev/null)" = ".DS_Store" ] && rm -f "$a/.DS_Store"
      rmdir "$a" 2>/dev/null
    fi
  done < <(awk '{r[NR]=$0} END{for(i=NR;i>0;i--) print r[i]}' "$REG")
  mv "$REG" "$REG.annullato_$(date +%Y%m%d_%H%M%S)"
  [ -s "$RESTO" ] && awk '{r[NR]=$0} END{for(i=NR;i>0;i--) print r[i]}' "$RESTO" > "$REG"
  rm -f "$RESTO"
  echo; echo "ANNULLATO: $N spostamenti riportati indietro, $SALTATI problemi.";;
*) echo "Uso: bash riordina.sh [prova|esegui|annulla] [piano.txt]"; exit 1;;
esac
