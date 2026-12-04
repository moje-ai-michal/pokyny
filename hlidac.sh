#!/bin/bash
# Spouští se sám při každém otevření rozhovoru ve složce Moje AI.
# Jednou za 7 dní stáhne seznam novinek a řekne AI, které doplňky ještě nemá.
ADRESA="https://raw.githubusercontent.com/moje-ai-michal/pokyny/main"
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
mkdir -p mozek
now=$(date +%s)
next=$(cat mozek/.novinky-pristi 2>/dev/null)
case "$next" in ''|*[!0-9]*) next=0 ;; esac
if [ "$now" -ge "$next" ]; then
  if curl -sfL --max-time 15 "$ADRESA/novinky.md" -o mozek/novinky.md.nove 2>/dev/null; then
    mv mozek/novinky.md.nove mozek/novinky.md
    echo $((now + 604800)) > mozek/.novinky-pristi
  else
    rm -f mozek/novinky.md.nove
  fi
fi
[ -f mozek/novinky.md ] || exit 0
chybi=""
for d in $(grep -o '^## D[0-9]*' mozek/novinky.md | sed 's/^## //'); do
  grep -qw "$d" mozek/verze.md 2>/dev/null || chybi="$chybi $d"
done
if [ -n "$chybi" ]; then
  echo "NOVINKY: v mozek/novinky.md jsou doplňky, které ještě nemáš provedené:$chybi."
  echo "Než odpovíš na první zprávu, přečti si je. U každého, jehož podmínka „Kdy“ už platí, mu ho jednou větou nabídni (klidně až po vyřízení jeho prosby) a proveď jen s jeho ano; pak ho zapiš mezi provedené v mozek/verze.md. Doplněk, který na podmínku ještě čeká, nezmiňuj."
fi
signal=$(grep -o 'prošlo: *[0-9-]*' mozek/signal.md 2>/dev/null | grep -o '[0-9-]*$')
if [ -n "$signal" ]; then
  s=$(date -j -f %Y-%m-%d "$signal" +%s 2>/dev/null || date -d "$signal" +%s 2>/dev/null)
  if [ -n "$s" ] && [ $((now - s)) -gt 7776000 ]; then
    echo "SIGNÁL: od posledního projití mozek/signal.md uběhly víc než 3 měsíce. Nabídni mu ho spolu projít."
  fi
fi
exit 0
