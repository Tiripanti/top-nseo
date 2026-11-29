#!/bin/bash
# Rulat de cron pe serverul cPanel, după "git pull".
# Publică folderul public/ și (temporar) scrie un diagnostic.
set -u
REPO="$HOME/top-nseo"
SRC="$REPO/public"
ALT="$HOME/top.nseo.ro"
UAPI="$(command -v uapi || echo /usr/local/cpanel/bin/uapi)"

# Permisiuni corecte pentru servirea web
chmod 755 "$REPO" "$SRC" 2>/dev/null
find "$SRC" -type d -exec chmod 755 {} + 2>/dev/null
find "$SRC" -type f -exec chmod 644 {} + 2>/dev/null

# Copie și în folderul creat inițial de cPanel
mkdir -p "$ALT" && cp -a "$SRC/." "$ALT/" 2>/dev/null
chmod 755 "$ALT" 2>/dev/null

# Diagnostic temporar (se șterge singur când dispare fișierul .diag din repo)
if [ -f "$REPO/.diag" ]; then
  D="$HOME/public_html/diag-top-$(tr -cd 'a-f0-9' < "$REPO/.diag").txt"
  {
    echo "== date/id"; date; id
    echo; echo "== permisiuni"
    ls -ld "$HOME" "$REPO" "$SRC" "$ALT" "$HOME/public_html"
    ls -la "$SRC" "$ALT"
    echo; echo "== uapi single_domain_data"
    "$UAPI" --output=yaml DomainInfo single_domain_data domain=top.nseo.ro 2>&1 | head -80
    echo; echo "== uapi domains_data (sub_domains)"
    "$UAPI" --output=yaml DomainInfo domains_data 2>&1 | grep -iE "domain:|documentroot|servername|type" | head -60
    echo; echo "== curl http local"
    curl -sI -m 10 -H "Host: top.nseo.ro" http://89.42.218.31/salut.html 2>&1 | head -12
    echo; echo "== curl https local"
    curl -skI -m 10 --resolve top.nseo.ro:443:89.42.218.31 https://top.nseo.ro/salut.html 2>&1 | head -12
  } > "$D" 2>&1
  chmod 644 "$D"
else
  rm -f "$HOME"/public_html/diag-top-*.txt
fi
