#!/bin/bash
# Verify every manifest-referenced path exists & is non-empty; count deployment vs reference claims.
cd "$(dirname "$0")"
fail=0
paths=$(python3 -c "import json;d=json.load(open('manifest.json'));[print(p) for c in d['claims'].values() for p in c['evidence']]")
echo "== path existence check =="
while read p; do
  [ -z "$p" ] && continue
  if [ -e "$p" ] && [ -s "$p" ] 2>/dev/null; then :;
  elif [ -d "$p" ] && [ -n "$(ls -A "$p" 2>/dev/null)" ]; then :;
  else echo "MISSING/EMPTY: $p"; fail=1; fi
done <<< "$paths"
[ "$fail" = 0 ] && echo "ALL referenced evidence paths exist & non-empty"
echo "== deployment-behaviour claims resting on reference-only =="
n=$(python3 -c "import json;d=json.load(open('manifest.json'));print(sum(1 for c in d['claims'].values() if c.get('tag')=='reference' and 'not Kizzy' not in c['claim'] and 'belongs to' not in c['claim']))")
echo "deployment-behaviour claims backed only by 'reference': $n (must be 0 for load-bearing verdict claims)"
echo "== src file counts =="
echo "vault src files: $(ls src/vault 2>/dev/null | wc -l); distributor src files: $(ls src/distributor 2>/dev/null | wc -l)"
