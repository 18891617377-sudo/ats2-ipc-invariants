#!/bin/bash
# =============================================================================
# regress-ablation.sh - ablation regression: confirm what stops the counterexample
#
# Why this script exists:
# note / AB-01~AB-03: rc=1 does NOT mean the invariant is enforced:
#   something else may have stopped it. An ablation removes what carries the constraint;
#   only if the counterexample then returns rc=0 is the claimed mechanism confirmed.
#
# Assertions (paired):
#   counterexample rc == 1  AND  ablated rc == 0
#   any mismatch -> script rc=1, naming the invariant and file.
#
# Usage:
#   ./scripts/regress-ablation.sh                     # defaults to the GMP variant
#   PATSOPT=/path/to/patsopt ./scripts/regress-ablation.sh   # other compiler/variant
#   VERBOSE=1 ./scripts/regress-ablation.sh           # also print the first error line
#
# Exit codes: 0 = all pairs as expected / 1 = mismatch / 2 = environment missing
#
# [!] Boundary: this script checks only the rc relation between a counterexample and its ablation.
#    Passing does not establish the invariant; it identifies the mechanism.
# =============================================================================

set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
SPEC="$here/ipc-spec"

PATSOPT="${PATSOPT:-patsopt}"
[ -x "$PATSOPT" ] || { echo "patsopt not found: $PATSOPT" >&2; exit 2; }
PATSOPT_HOME="$(cd "$(dirname "$PATSOPT")/.." && pwd)"

run_rc() { # run_rc <file> -> echo rc; stderr kept for VERBOSE
  # [!] Key: patsopt resolves `staload "relative/path"` against the cwd,
  #    so each probed file must run from its own directory; otherwise staload cannot find it
  #    and the counterexample returns rc=1 for the wrong reason.
  local f="$1" d
  d="$(cd "$(dirname "$f")" && pwd)"
  ( cd "$d" && PATSHOME="$PATSOPT_HOME" "$PATSOPT" -tc -d "$(basename "$f")" ) >/tmp/regress_abl.$$ 2>&1
  echo $?
}

fail=0
print_row() { printf "  [%s]\n      original=%s\n      ablated=%s\n      verdict=%s\n" "$1" "$2" "$3" "$4"; }

# -- global preflight: every probed file must exist --
PREFLIGHT_MISSING=0
for x in \
  "$SPEC/neg/neg1_use_after_send.dats" "$SPEC/ablation/abl1_i1.dats" \
  "$SPEC/neg/neg2_alias.dats"           "$SPEC/ablation/abl2_i2.dats" \
  "$SPEC/neg/neg3_leak.dats"            "$SPEC/ablation/abl3_i3.dats" \
  "$SPEC/len_mem/neg/neg3_double_free.dats" \
  "$SPEC/len_mem/neg/neg4_out_of_bounds.dats" \
  "$SPEC/len_mem/neg1_len_mismatch.dats" "$SPEC/ablation3/abl_len_mem.dats" \
  "$SPEC/len_mem/rw/neg_rw_value.dats"  "$SPEC/ablation4/abl_rw_value.dats" \
  "$SPEC/len_mem/rw/neg_alias_write.dats" \
  "$SPEC/ipc_full/neg_state.dats" "$SPEC/ipc_full/abl_state.dats" \
  "$SPEC/ipc_full/neg_value.dats" "$SPEC/ipc_full/abl_intw_value.dats" \
  "$SPEC/ipc_full/neg_len.dats"   "$SPEC/ipc_full/abl_intw_len.dats"; do
  [ -f "$x" ] || { echo "preflight failed: missing file $x" >&2; PREFLIGHT_MISSING=1; }
done
if [ "$PREFLIGHT_MISSING" = "1" ]; then
  echo
  echo "preflight failed: probed files incomplete; nothing was checked"
  exit 1
fi

echo "=== regress-ablation: ablation regression ==="
echo "patsopt: $PATSOPT"
echo
printf "  %s\n" "(each pair: counterexample expected rc=1, ablated rc=0)"

check_pair() { # check_pair <label> <neg-file> <abl-file>
  local label="$1" negf="$2" ablf="$3" rn ra verdict

  # -- file-existence self-check: missing files must fail --
  local missing=0
  for x in "$negf" "$ablf"; do
    if [ ! -f "$x" ]; then
      echo "    file missing: $x" >&2
      missing=1
    fi
  done
  if [ "$missing" = "1" ]; then
    fail=1
    printf "  [%s]\n      verdict=file missing (pair not executed)\n" "$label"
    return
  fi

  rn="$(run_rc "$negf")"; ra="$(run_rc "$ablf")"
  if [ "$rn" = "1" ] && [ "$ra" = "0" ]; then
    verdict="pass"
  else
    verdict="mismatch"
    fail=1
    echo "    -> invariant [${label}] not as expected: $(basename "$negf") rc=${rn}(expected 1), $(basename "$ablf") rc=${ra} (expected 0)" >&2
  fi
  print_row "$label" "$(basename "$negf") rc=$rn" "$(basename "$ablf") rc=$ra" "$verdict"
  if [ "${VERBOSE:-0}" = "1" ]; then
    PATSHOME="$PATSOPT_HOME" "$PATSOPT" -tc -d "$negf" 2>&1 | grep -m1 "error" | sed 's/^/      -> /'
    PATSHOME="$PATSOPT_HOME" "$PATSOPT" -tc -d "$ablf" 2>&1 | grep -m1 "error" | sed 's/^/      -> /'
  fi
}

check_pair "I1 ownership transfer" "$SPEC/neg/neg1_use_after_send.dats"   "$SPEC/ablation/abl1_i1.dats"
check_pair "I2 no alias (corollary)" "$SPEC/neg/neg2_alias.dats"    "$SPEC/ablation/abl2_i2.dats"
check_pair "I3 no leak" "$SPEC/neg/neg3_leak.dats"           "$SPEC/ablation/abl3_i3.dats"

# -- single-assertion checks (no ablation pair): rc=1 required --
check_must_reject() { # check_must_reject <label> <file>
  local label="$1" f="$2" r
  if [ ! -f "$f" ]; then
    echo "    x file missing: $f" >&2
    fail=1
    printf "  [%s]\n      verdict=file missing (not executed)\n" "$label"
    return
  fi
  r="$(run_rc "$f")"
  if [ "$r" = "1" ]; then
    printf "  [%s]\n      counterexample=%s rc=1\n      verdict=rejected / not constructible (covered by the linear mechanism)\n" "$label" "$(basename "$f")"
  else
    printf "  [%s]\n      counterexample=%s rc=%s (expected 1)\n" "$label" "$(basename "$f")" "$r"
    echo "    -> invariant [${label}] not as expected: $(basename "$f") rc=${r}(expected 1)" >&2
    fail=1
  fi
}

echo
echo "--- len_mem checks ---"
check_pair "len_mem length binding" "$SPEC/len_mem/neg1_len_mismatch.dats" "$SPEC/ablation3/abl_len_mem.dats"
check_pair "rw singleton value" "$SPEC/len_mem/rw/neg_rw_value.dats" "$SPEC/ablation4/abl_rw_value.dats"
echo
echo "--- ipc_full (state ablation / interleaving) ---"
check_pair "state precondition" "$SPEC/ipc_full/neg_state.dats" "$SPEC/ipc_full/abl_state.dats"
check_pair "interleaving - value" "$SPEC/ipc_full/neg_value.dats" "$SPEC/ipc_full/abl_intw_value.dats"
check_pair "interleaving - length" "$SPEC/ipc_full/neg_len.dats" "$SPEC/ipc_full/abl_intw_len.dats"

check_must_reject "alias write (not constructible)" "$SPEC/len_mem/rw/neg_alias_write.dats"
check_must_reject "double free"   "$SPEC/len_mem/neg/neg3_double_free.dats"
check_must_reject "constant out of bounds"  "$SPEC/len_mem/neg/neg4_out_of_bounds.dats"

# -- whole-tree snapshot (off by default; FULL_SNAPSHOT=1)--
# Records only, asserts nothing; the snapshot goes to /tmp for comparison.
if [ "${FULL_SNAPSHOT:-0}" = "1" ]; then
  snap="/tmp/regress-snapshot-$(date +%Y%m%d-%H%M%S).tsv"
  echo
  echo "--- whole-tree snapshot (FULL_SNAPSHOT=1): $snap ---"
  : > "$snap"
  find "$SPEC" -name "*.dats" | sort | while read -r f; do
    d="$(cd "$(dirname "$f")" && pwd)"; b="$(basename "$f")"
    if ( cd "$d" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patsopt -tc -d "$b" ) >/dev/null 2>&1; then tc=0; else tc=1; fi
    if ( cd "$d" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patscc -c "$b" ) >/tmp/snap.$$ 2>&1; then cc=0; else cc=1; fi
    errs=$(grep -c "error:" /tmp/snap.$$ 2>/dev/null || true); [ -z "$errs" ] && errs=0
    ( cd "$d" && rm -f "${b%.dats}_dats.c" "${b%.dats}_dats.o" )
    printf "%s\t%s\t%s\t%s\n" "${f#$SPEC/}" "$tc" "$cc" "$errs" >> "$snap"
  done
  rm -f /tmp/snap.$$
  awk -F'\t' '{if($2==0&&$3==0)a++; else if($2==0)b++; else c++} END{printf "  snapshot: files %d; tc+cc ok %d; tc ok cc fail %d; tc fail %d\n", a+b+c, a, b, c}' "$snap"
  # automatic diff (report only; rc unchanged)
  prev=$(ls -t /tmp/regress-snapshot-*.tsv 2>/dev/null | grep -v "$(basename "$snap")" | head -1)
  if [ -n "$prev" ]; then
    echo "  --- compared with previous snapshot: $(basename "$prev") ---"
    awk -F'\t' 'NR==FNR{st[$1]=$2","$3; next} {k=$1; if (k in st) { if (st[k]!=$2","$3) printf "    changed: %-44s %s -> %s\n", k, st[k], $2","$3 } else printf "    added: %s\n", k }' "$prev" "$snap" > /tmp/snapdiff.$$
    if [ -s /tmp/snapdiff.$$ ]; then cat /tmp/snapdiff.$$; else echo "    (no differences)"; fi
    rm -f /tmp/snapdiff.$$
  else
    echo "  (no previous snapshot; diff skipped)"
  fi
  echo "  (snapshot is informational only; verdict unchanged)"
fi

echo
echo "--- AP-3 mechanized: assert what the counterexample diagnostic says ---"
# Rule: rc=1 alone is not a pass; the diagnostic must point at the claimed mechanism.
NEGKW_FAKE=${NEGKW_FAKE:-0}   # negative control: replace keywords by nonexistent strings
neg_kw() { # neg_kw <label> <file> <kw1> [kw2]
  local label="$1" f="$2"; shift 2
  if [ ! -f "$f" ]; then echo "  ${label}: file missing $f" >&2; fail=1; return; fi
  local d; d="$(cd "$(dirname "$f")" && pwd)"
  ( cd "$d" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patsopt -tc -d "$(basename "$f")" ) >/tmp/negkw.$$ 2>&1
  local rc=$?
  if [ "$rc" != "1" ]; then
    echo "  ${label}: rc=$rc (expected 1)" >&2; fail=1; rm -f /tmp/negkw.$$; return
  fi
  local bad=0 kw
  for kw in "$@"; do
    local k="$kw"; [ "$NEGKW_FAKE" = "1" ] && k="__NO_SUCH__"
    if ! grep -qF "$k" /tmp/negkw.$$; then
      echo "  ${label}: rc=1 but diagnostic lacks [$k] (likely AP-3)" >&2
      echo "      actual: $(grep -m1 "error" /tmp/negkw.$$ | cut -c1-110)" >&2
      bad=1; fail=1
    fi
  done
  [ "$bad" = "0" ] && printf "  %-22s rc=1 with the expected keyword\n" "$label"
  rm -f /tmp/negkw.$$
}

neg_kw "G2 slot"        "$SPEC/ipc_full/g2/neg_g2.dats"              "S2Eintinf(2)" "S2Eintinf(3)"
neg_kw "interleave-value"        "$SPEC/ipc_full/neg_value.dats"              "S2Eintinf(42)" "S2Eintinf(43)"
neg_kw "interleave-length"      "$SPEC/ipc_full/neg_len.dats"                "S2Eintinf(5)" "S2Eintinf(4)"
neg_kw "state precondition"       "$SPEC/ipc_full/neg_state.dats"              "S2Eintinf(0)" "S2Eintinf(1)"
neg_kw "I4 duplicate delivery"    "$SPEC/ipc_full/neg_i4_double.dats"          "S2Eintinf(1)" "S2Eintinf(0)"
neg_kw "I1 use after hand-over"    "$SPEC/neg/neg1_use_after_send.dats"         "no longer available"
neg_kw "I3 not released"      "$SPEC/mem/neg/neg1_no_free.dats"            "needs to be consumed"
neg_kw "index out of bounds"       "$SPEC/ipc_full/neg_at_oob.dats"             "S2Ecst(<)" "S2Eintinf(5)"
neg_kw "index/slot mismatch"   "$SPEC/ipc_full/neg_at_slot.dats"            "S2Eintinf(3)" "S2Eintinf(2)"
neg_kw "rw singleton value"      "$SPEC/len_mem/rw/neg_rw_value.dats"         "S2Eintinf(42)" "S2Eintinf(43)"

echo
echo "--- multi-element, per cell, single cycle ---"
MULTI="$SPEC/multi-elem/multi.dats"
if [ ! -f "$MULTI" ]; then
  echo "  multi-element model missing: $MULTI" >&2; fail=1
else
  MD="$(cd "$(dirname "$MULTI")" && pwd)"
  ( cd "$MD" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" \
      patscc -DATS_MEMALLOC_LIBC -o multi_probe "$(basename "$MULTI")" ) >/tmp/multi_build.$$ 2>&1
  if [ ! -x "$MD/multi_probe" ]; then
    echo "  multi-element compile failed (missing -DATS_MEMALLOC_LIBC ?)" >&2
    tail -2 /tmp/multi_build.$$ | sed 's/^/      /' >&2; fail=1
  else
    mout="$("$MD/multi_probe" 2>&1)"; mrc=$?
    if [ "$mrc" = "0" ] && echo "$mout" | grep -q "MULTI-OK"; then
      echo "  multi-element per-cell verification passed: $mout"
    else
      echo "  multi-element verification failed (rc=${mrc}, output: ${mout})" >&2; fail=1
    fi
  fi
  ( cd "$MD" && rm -f multi_probe *_dats.c *_dats.o ); rm -f /tmp/multi_build.$$
fi

echo
echo "--- dual buffer send/receive ---"
# Model: A (sender) -> B (receiver); the type layer keeps shared length + state 0->1->2 + view in/out;
# the runtime keeps "B sees A's value" (singletons cannot cross cycles).
DUAL="$SPEC/dual-buf"
for f in dual.sats pos_dual.dats abl_dual.dats neg_dual_state.dats neg_dual_len.dats; do
  [ -f "$DUAL/$f" ] || { echo "  missing $DUAL/$f" >&2; fail=1; }
done
dualchk() { # dualchk <file> <expect_rc>
  local f="$1" exp="$2"
  [ -f "$DUAL/$f" ] || return
  ( cd "$DUAL" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patsopt -tc -d "$f" ) >/dev/null 2>&1
  local rc=$?
  if [ "$rc" = "$exp" ]; then printf "  %-20s -tc rc=%s [OK]\n" "$f" "$rc"
  else printf "  %-20s -tc rc=%s (expected %s) FAIL\n" "$f" "$rc" "$exp"; fail=1; fi
}
dualchk pos_dual.dats 0
dualchk abl_dual.dats 0
dualchk neg_dual_state.dats 1
dualchk neg_dual_len.dats 1
# (e) compilability: positive and ablation must give 0 errors
for f in pos_dual abl_dual; do
  [ -f "$DUAL/$f.dats" ] || continue
  ( cd "$DUAL" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patscc -c "$f.dats" ) >/tmp/dual_cc.$$ 2>&1
  rc=$?; n=$(grep -c "error:" /tmp/dual_cc.$$ 2>/dev/null || true); n=${n:-0}
  if [ "$rc" = "0" ] && [ "$n" = "0" ]; then printf "  %-20s patscc -c 0 error [OK]\n" "$f.dats"
  else printf "  %-20s patscc -c rc=%s / %s errors [FAIL]\n" "$f.dats" "$rc" "$n" >&2; fail=1; fi
done
# runtime: positive example must print DUAL-OK and exit 0
if [ -f "$DUAL/pos_dual.dats" ]; then
  ( cd "$DUAL" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" \
      patscc -DATS_MEMALLOC_LIBC -o dual_probe pos_dual.dats ) >/tmp/dual_build.$$ 2>&1
  if [ ! -x "$DUAL/dual_probe" ]; then
    echo "  dual-buffer positive example failed to compile (missing -DATS_MEMALLOC_LIBC ?)" >&2
    tail -2 /tmp/dual_build.$$ | sed 's/^/      /' >&2; fail=1
  else
    dout="$("$DUAL/dual_probe" 2>&1)"; drc=$?
    if [ "$drc" = "0" ] && echo "$dout" | grep -q "DUAL-OK"; then
      echo "  dual buffer runtime verification passed: $dout"
    else
      echo "  dual buffer runtime verification failed (rc=${drc}, output: ${dout})" >&2; fail=1
    fi
  fi
fi
# runtime negative control: send does not write B -> must print DUAL-FAIL
if [ -f "$DUAL/rt-negative/rt_neg_nocopy.dats" ]; then
  ( cd "$DUAL/rt-negative" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" \
      patscc -DATS_MEMALLOC_LIBC -o rt_neg_nocopy rt_neg_nocopy.dats ) >/tmp/dual_negb.$$ 2>&1
  if [ ! -x "$DUAL/rt-negative/rt_neg_nocopy" ]; then
    echo "  [runtime negative control] compile failed" >&2; fail=1
  else
    nout="$("$DUAL/rt-negative/rt_neg_nocopy" 2>&1)"
    if echo "$nout" | grep -q "DUAL-FAIL"; then
      echo "  [runtime negative control] failed as expected (${nout})"
    else
      echo "  [runtime negative control] PASSED unexpectedly (${nout}) - no discriminating power" >&2; fail=1
    fi
  fi
fi
( cd "$DUAL" && rm -f dual_probe *_dats.c *_dats.o )
( cd "$DUAL/rt-negative" 2>/dev/null && rm -f rt_neg_nocopy *_dats.c *_dats.o )
rm -f /tmp/dual_cc.$$ /tmp/dual_build.$$ /tmp/dual_negb.$$
# AP-3: both diagnostics must point at state and length
neg_kw "dual buffer-state"    "$DUAL/neg_dual_state.dats"                 "S2Eintinf(1)" "S2Eintinf(0)"
neg_kw "dual buffer-length"    "$DUAL/neg_dual_len.dats"                   "S2Eintinf(5)" "S2Eintinf(3)"

echo
echo "--- ring queue IPC ---"
# Model: n-cell buffer with head/tail wraparound (next_idx); push needs count<n, pop needs count>0
# Type layer keeps: index in range + count preconditions + count advancement
# Type layer does NOT keep: count=(tail-head+n) mod n (no static modular arithmetic)
QDIR="$SPEC/queue"
for f in queue.sats pos_queue.dats neg_queue_push_full.dats neg_queue_pop_empty.dats abl_queue.dats; do
  [ -f "$QDIR/$f" ] || { echo "  missing $QDIR/$f" >&2; fail=1; }
done
qchk() { # qchk <file> <expect_rc>
  local f="$1" exp="$2"
  [ -f "$QDIR/$f" ] || return
  ( cd "$QDIR" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patsopt -tc -d "$f" ) >/dev/null 2>&1
  local rc=$?
  if [ "$rc" = "$exp" ]; then printf "  %-24s -tc rc=%s [OK]\n" "$f" "$rc"
  else printf "  %-24s -tc rc=%s (expected %s) FAIL\n" "$f" "$rc" "$exp"; fail=1; fi
}
qchk pos_queue.dats 0
qchk abl_queue.dats 0
qchk neg_queue_push_full.dats 1
qchk neg_queue_pop_empty.dats 1
for f in pos_queue abl_queue; do
  [ -f "$QDIR/$f.dats" ] || continue
  ( cd "$QDIR" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patscc -c "$f.dats" ) >/tmp/q_cc.$$ 2>&1
  rc=$?; n=$(grep -c "error:" /tmp/q_cc.$$ 2>/dev/null || true); n=${n:-0}
  if [ "$rc" = "0" ] && [ "$n" = "0" ]; then printf "  %-24s patscc -c 0 error [OK]\n" "$f.dats"
  else printf "  %-24s patscc -c rc=%s / %s errors [FAIL]\n" "$f.dats" "$rc" "$n" >&2; fail=1; fi
done
# runtime: positive example must print QUEUE-OK and exit 0
if [ -f "$QDIR/pos_queue.dats" ]; then
  ( cd "$QDIR" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" \
      patscc -DATS_MEMALLOC_LIBC -o queue_probe pos_queue.dats ) >/tmp/q_build.$$ 2>&1
  if [ ! -x "$QDIR/queue_probe" ]; then
    echo "  ring queue positive example failed to compile (missing -DATS_MEMALLOC_LIBC ?)" >&2
    tail -2 /tmp/q_build.$$ | sed 's/^/      /' >&2; fail=1
  else
    qout="$("$QDIR/queue_probe" 2>&1)"; qrc=$?
    if [ "$qrc" = "0" ] && echo "$qout" | grep -q "QUEUE-OK"; then
      echo "  ring queue FIFO runtime verification passed: ${qout}"
    else
      echo "  ring queue runtime verification failed (rc=${qrc}, output: ${qout})" >&2; fail=1
    fi
  fi
fi
# runtime negative control: inverted FIFO assertion -> must print QUEUE-FAIL
if [ -f "$QDIR/rt-negative/rt_neg_fifo.dats" ]; then
  ( cd "$QDIR/rt-negative" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" \
      patscc -DATS_MEMALLOC_LIBC -o rt_neg_fifo rt_neg_fifo.dats ) >/tmp/q_negb.$$ 2>&1
  if [ ! -x "$QDIR/rt-negative/rt_neg_fifo" ]; then
    echo "  [runtime negative control] compile failed" >&2; fail=1
  else
    qnout="$("$QDIR/rt-negative/rt_neg_fifo" 2>&1)"
    if echo "$qnout" | grep -q "QUEUE-FAIL"; then
      echo "  [runtime negative control] failed as expected (${qnout})"
    else
      echo "  [runtime negative control] PASSED unexpectedly (${qnout}) - FIFO assertion has no discriminating power" >&2; fail=1
    fi
  fi
fi
# -- gap probe: a REVERSE assertion --
# Not a failing sample: -tc is expected to give rc=0 (the type layer does not reject an
# inconsistent head/count) and the program prints GAP-READ. It shows the type layer cannot
# express the ring equation; if it returns rc=1 the gap probe is invalidated.
GAP_FILE=${GAP_PROBE_FILE:-pB_gap_no_mod_eq.dats}
if [ -f "$QDIR/probes/$GAP_FILE" ]; then GAPP="$QDIR/probes"; else GAPP="$QDIR"; fi
if [ ! -f "$GAPP/$GAP_FILE" ]; then
  echo "  gap probe missing: $QDIR/probes/$GAP_FILE" >&2; fail=1
else
  ( cd "$GAPP" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patsopt -tc -d "$GAP_FILE" ) >/tmp/q_gap.$$ 2>&1
  grc=$?
  if [ "$grc" = "0" ]; then
    printf "  %-24s -tc rc=0 as EXPECTED (type layer does not reject the inconsistent state)\n" "$GAP_FILE"
  else
 echo " x [] ${GAP_FILE} rejected (rc=${grc}) - the type layer may now express the ring equation" >&2
    tail -2 /tmp/q_gap.$$ | sed 's/^/      /' >&2; fail=1
  fi
  # runtime: must print GAP-READ, proving it reached the stale read
  ( cd "$GAPP" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" \
      patscc -DATS_MEMALLOC_LIBC -o gap_probe "$GAP_FILE" ) >/tmp/q_gapb.$$ 2>&1
  if [ ! -x "$GAPP/gap_probe" ]; then
    echo "  x [gap probe] compile failed (unexpected: it should build and run)" >&2
    tail -2 /tmp/q_gapb.$$ | sed 's/^/      /' >&2; fail=1
  else
    gout="$("$GAPP/gap_probe" 2>&1)"
    if echo "$gout" | grep -q "GAP-READ"; then
      echo "  [gap probe] ran as expected (${gout})"
    else
      echo "  [gap probe INVALIDATED] output lacks GAP-READ (actual: ${gout})" >&2; fail=1
    fi
  fi
  ( cd "$GAPP" && rm -f gap_probe *_dats.c *_dats.o )
  rm -f /tmp/q_gap.$$ /tmp/q_gapb.$$
fi
( cd "$QDIR" && rm -f queue_probe *_dats.c *_dats.o )
( cd "$QDIR/rt-negative" 2>/dev/null && rm -f rt_neg_fifo *_dats.c *_dats.o )
rm -f /tmp/q_cc.$$ /tmp/q_build.$$ /tmp/q_negb.$$
# AP-3: both diagnostics must point at the count precondition (<n / >0)
neg_kw "queue push on full"   "$QDIR/neg_queue_push_full.dats"            "S2Ecst(<)" "S2Eintinf(3)"
neg_kw "queue pop on empty"    "$QDIR/neg_queue_pop_empty.dats"            "S2Ecst(>)" "S2Eintinf(0)"

echo
echo "--- probe smoke test ---"
# Purpose: pin down the probes that yielded conclusions; assert -tc rc only, no patscc -c
# (probes are working notes, not deliverables; requiring them to compile would add noise).
# rc=0 records a positive conclusion; rc=1 records a friction point or boundary.
probe_tc() { # probe_tc <path under SPEC> <expected rc> <note>
  local rel="$1" exp="$2" note="$3"
  local full="$SPEC/$rel"
  if [ ! -f "$full" ]; then echo "  probe missing: $full" >&2; fail=1; return; fi
  local d b; d="$(cd "$(dirname "$full")" && pwd)"; b="$(basename "$full")"
  ( cd "$d" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patsopt -tc -d "$b" ) >/tmp/q_probe.$$ 2>&1
  local rc=$?
  if [ "$rc" = "$exp" ]; then printf "  %-42s -tc rc=%s [OK]  %s\n" "$rel" "$rc" "$note"
  else printf "  %-42s -tc rc=%s (expected %s) FAIL %s\n" "$rel" "$rc" "$exp" "$note" >&2; fail=1; fi
  rm -f /tmp/q_probe.$$
}
probe_tc "queue/probes/pA_nextidx.dats"        0 "wraparound next_idx works (existential)"
probe_tc "queue/probes/pH_cnt_witness.dats"    0 "indexed size_t carries count"
probe_tc "queue/probes/pD_exist.dats"          0 "existential index feeds {i:nat|i<n}"
probe_tc "dual-buf/probes/p1_read_uninit.dats" 0 "unwritten int? cell is readable (only as top(int))"
probe_tc "dual-buf/probes/p4_inv_transparent.dats" 1 "boundary: int? vs int opaque on INV (tyleq)"
probe_tc "dual-buf/probes/p5_tabulate2.dats"   0 "tabulate yields array_v(int,...), still int across cycles"
probe_tc "dual-buf/probes/p6_tabulate3.dats"   1 "friction: without {n>1}, takeout(1) fails to solve"
probe_tc "dual-buf/probes/p7_write_inited.dats" 0 "initialised view is writable and readable across functions"
probe_tc "probe-conc/pA_sats.dats"             1 "friction: spin_lock needs {l:agz}; create_exn does not propagate l>null"
probe_tc "probe-conc/pB_mutex_only.dats"       0 "historical evidence: -tc 0 but 12 C errors"
probe_tc "probe-conc/pB_mutex_libats.dats"     0 "fixed version: libats mutex builds and runs on macOS"
probe_tc "probe-conc/pC_own_mutex.dats"        0 "home-grown pthread_mutex wrapper builds and runs"
probe_tc "probe-conc/pC_own_condvar.dats"      0 "home-grown pthread_cond wrapper builds and runs"
probe_tc "probe-conc/pD_condvar_libats.dats"   0 "libats condvar builds and runs (no wait semantics)"
probe_tc "probe-conc/pE1_wait_block.dats"      0 "condvar_wait single-thread probe (run hangs; see runtime check below)"
probe_tc "probe-conc/pE2_wait_signal.dats"     0 "condvar_wait two-thread signal->wake probe"
probe_tc "probe-conc/pE3_nosignal.dats"        0 "negative control: no signal (must be killed by alarm)"

# -- condvar_wait runtime check: the core evidence for minimal concurrency --
# perl alarm stands in for timeout(macOS has no `timeout`).
# E2: must give rc=0 and print B-RETURNED-FROM-WAIT / CONDVAR-WAIT-OK, after A-SIGNALED.
# E3: must be killed by the alarm (rc=142) with no WAKE-OK, proving both threads really parked.
conRT() { # conRT <file> <alarm_sec> -> prints output, rc returned in CR_RC
  local f="$1" t="$2" d
  d="$(cd "$(dirname "$f")" && pwd)"
  ( cd "$d" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" \
      patscc -DATS_MEMALLOC_LIBC -o con_probe "$(basename "$f")" ) >/tmp/q_conb.$$ 2>&1
  if [ ! -x "$d/con_probe" ]; then CR_RC=99; CR_OUT="build failed"; return; fi
  CR_OUT="$( cd "$d" && perl -e "alarm $t; exec(\"./con_probe\")" 2>/dev/null )"; CR_RC=$?
  ( cd "$d" && rm -f con_probe *_dats.c *_dats.o )
}
CON_OK=${CON_OK:-pE2_wait_signal.dats}      # self-test: CON_OK=pE3_nosignal.dats must make this section fail
CON_NS=${CON_NS:-pE3_nosignal.dats}         # self-test: CON_NS=pE2_wait_signal.dats must make the negative control fail
if [ -f "$SPEC/probe-conc/$CON_OK" ]; then
  conRT "$SPEC/probe-conc/$CON_OK" 5
  if [ "$CR_RC" = "0" ] && echo "$CR_OUT" | grep -q "CONDVAR-WAIT-OK" \
     && echo "$CR_OUT" | grep -q "B-RETURNED-FROM-WAIT"; then
    # ordering assertion: B-RETURNED must come after A-SIGNALED
    if [ "$(echo "$CR_OUT" | grep -n 'A-SIGNALED' | cut -d: -f1)" -lt "$(echo "$CR_OUT" | grep -n 'B-RETURNED-FROM-WAIT' | cut -d: -f1)" ]; then
      echo "  [OK] [condvar] signal->wake holds (B returns after A-SIGNALED; rc=0)"
    else
      echo "  [condvar] wrong order: B returned before the signal (wait did not block?)" >&2; fail=1
    fi
  else
    echo "  [condvar] E2 failed (rc=${CR_RC}; output: ${CR_OUT})" >&2; fail=1
  fi
  conRT "$SPEC/probe-conc/$CON_NS" 3
  if [ "$CR_RC" = "142" ] && ! echo "$CR_OUT" | grep -q "WAKE-OK"; then
    echo "  [OK] [condvar negative control] no signal -> both threads parked (alarm kills, rc=142, no WAKE-OK)"
  else
    echo "  [condvar negative control] expected rc=142 without WAKE-OK (actual rc=${CR_RC}; output: ${CR_OUT})" >&2; fail=1
  fi
fi
rm -f /tmp/q_conb.$$

echo
echo "--- G2 five-piece (layer B) ---"
G2="$SPEC/ipc_full/g2"
for f in g2_impl.dats pos_g2.dats neg_g2.dats abl_g2.dats; do
  if [ ! -f "$G2/$f" ]; then echo "  missing $G2/$f" >&2; fail=1; fi
done
g2chk() { # g2chk <file> <expect_rc>
  local f="$1" exp="$2"
  ( cd "$G2" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patsopt -tc -d "$f" ) >/dev/null 2>&1
  local rc=$?
  if [ "$rc" = "$exp" ]; then printf "  %-16s rc=%s [OK]\n" "$f" "$rc"; else printf "  %-16s rc=%s (expected %s) FAIL\n" "$f" "$rc" "$exp"; fail=1; fi
  ( cd "$G2" && rm -f *_dats.c *_dats.o )
}
g2chk g2_impl.dats 0
g2chk pos_g2.dats 0
g2chk neg_g2.dats 1
g2chk abl_g2.dats 0

echo
echo "--- runtime verification ---"
RT="$SPEC/runtime-probe/rt.dats"
if [ ! -f "$RT" ]; then
  echo "  runtime probe missing: $RT" >&2; fail=1
else
  RTD="$(cd "$(dirname "$RT")" && pwd)"
  ( cd "$RTD" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" \
      patscc -DATS_MEMALLOC_LIBC -o rt_probe "$(basename "$RT")" ) >/tmp/rt_build.$$ 2>&1
  if [ ! -x "$RTD/rt_probe" ]; then
    echo "  runtime probe failed to compile (missing -DATS_MEMALLOC_LIBC ?)" >&2
    tail -2 /tmp/rt_build.$$ | sed 's/^/      /' >&2; fail=1
  else
    out="$("$RTD/rt_probe" 2>&1)"; rc=$?
    if [ "$rc" = "0" ] && echo "$out" | grep -q "RUNTIME-OK"; then
      echo "  runtime verification passed: $out"
    else
      echo "  runtime verification failed (rc=${rc}, output: ${out})" >&2; fail=1
    fi
  fi
  ( cd "$RTD" && rm -f rt_probe *_dats.c *_dats.o ); rm -f /tmp/rt_build.$$
fi

echo
echo "--- compilability ---"
# Assertion: the files below (known good) must compile with `patscc -c` (rc=0).
# Note: this is a sample, not the full tree.
cc_ok() { # cc_ok <file>
  local f="$1" d n
  if [ ! -f "$f" ]; then echo "    x file missing: $f" >&2; fail=1; return; fi
  d="$(cd "$(dirname "$f")" && pwd)"
  ( cd "$d" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patscc -c "$(basename "$f")" ) >/tmp/cc_abl.$$ 2>&1
  n=$(grep -c "error:" /tmp/cc_abl.$$ 2>/dev/null || true); n=${n:-0}
  if [ "$n" = "0" ]; then printf "  %-42s compiled\n" "$(basename "$f")";
  else printf "  %-42s [FAIL] %s errors\n" "$(basename "$f")" "$n"; fail=1; fi
  ( cd "$d" && rm -f "$(basename "$f" .dats)_dats.c" "$(basename "$f" .dats)_dats.o" )
  rm -f /tmp/cc_abl.$$
}
for f in "$SPEC/pos/ok_lifecycle.dats" "$SPEC/impl/ipc_impl.dats" "$SPEC/impl/pos_chain.dats" \
         "$SPEC/len_mem/rw/rw_common.dats" "$SPEC/review/ghost_spec2.dats" \
         "$SPEC/ipc_full/abl_i4_double.dats" "$SPEC/ablation/abl1_i1.dats" \
         "$SPEC/ablation2/abl_content.dats" "$SPEC/content/content_impl.dats" \
         "$SPEC/content/pos_content.dats"; do
  cc_ok "$f"
done

# negative control (self-test): with CC_NEGATIVE=1 a known-bad file must fail
if [ "${CC_NEGATIVE:-0}" = "1" ]; then
  echo "  [negative control] expecting ipc_full/pos_at.dats to fail"
  d="$SPEC/ipc_full"
  ( cd "$d" && PATSHOME="$PATSOPT_HOME" PATH="$PATSOPT_HOME/bin:$PATH" patscc -c pos_at.dats ) >/tmp/cc_neg.$$ 2>&1
  n=$(grep -c "error:" /tmp/cc_neg.$$ 2>/dev/null || true); n=${n:-0}
  if [ "$n" != "0" ]; then echo "  [negative control] failed as expected ($n errors)";
  else echo "  [negative control] compiled unexpectedly; assertion has no power" >&2; fail=1; fi
  ( cd "$d" && rm -f pos_at_dats.c pos_at_dats.o ); rm -f /tmp/cc_neg.$$
fi

echo
echo "--- extra checks (implementation/read-write; rc recorded only) ---"
for f in "$SPEC/impl/pos_chain.dats" "$SPEC/impl/neg/neg1_use_after_send.dats" "$SPEC/impl/neg/neg2_state_leak.dats" \
         "$SPEC/len_mem/rw/pos_rw.dats" "$SPEC/len_mem/rw/neg_rw_value.dats" \
         "$SPEC/len_mem/pos/pos_index_bound.dats"; do
  [ -f "$f" ] || continue
  r="$(run_rc "$f")"
  printf "  %-46s rc=%s\n" "impl/$(basename "$f")" "$r"
done

rm -f /tmp/regress_abl.$$
echo
if [ "$fail" = "0" ]; then
  echo "all as expected: paired items (counterexample 1 / ablation 0) and single-assertion items (rc=1)."
  echo "   (note: this identifies the mechanism, not that the invariant holds in the implementation)"
  exit 0
else
  echo "mismatches found (see above): different compiler/variant, changed spec, or an ablation that did not really remove the constraint."
  exit 1
fi
