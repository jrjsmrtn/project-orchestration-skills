#!/usr/bin/env bash
# usage: dco.test.sh SCRIPT
# Builds a throwaway repository, plants one fault at a time and asserts check-dco.sh reports it with the right exit
# code. Each case starts from the same base commit.
K=$1; fails=0
t(){ name=$1; want=$2; pat=$3; shift 3; out=$("$@" 2>&1); rc=$?; res=PASS; [ $rc -eq "$want" ] || res="BAD-RC($rc)"
  if [ "${pat:0:1}" = "!" ]; then echo "$out" | grep -qE "${pat:1}" && res="$res+UNEXPECTED-MATCH"; else echo "$out" | grep -qE "$pat" || res="$res+MISSING-MATCH"; fi
  echo "$res  $name"; [ "$res" = PASS ] || { fails=$((fails+1)); echo "$out" | head -6 | sed 's/^/      /'; }; }
T=$(mktemp -d) || exit 1
[ -d "$T" ] || exit 1
cd "$T" || exit 1
git init -q -b main . || exit 1
git config user.name T; git config user.email t@example.com; git config commit.gpgsign false
git config core.hooksPath /dev/null   # a global template would otherwise run its own hooks on every commit
git commit -q --allow-empty -m base; B=$(git rev-parse HEAD)
rs(){ git checkout -q -f main; git reset -q --hard "$B"; git branch -q -D side other 2>/dev/null; }
# c AUTHOR-NAME AUTHOR-EMAIL MESSAGE
c(){ git commit -q --allow-empty --author="$1 <$2>" -m "$3"; }
# so SUBJECT NAME EMAIL: a message whose last paragraph is a Signed-off-by trailer
so(){ printf '%s\n\nSigned-off-by: %s <%s>' "$1" "$2" "$3"; }
D(){ $K "$B" HEAD; }
A=alice@example.com

c Alice $A "$(so 'feat: x' Alice $A)"; t "good: one signed commit" 0 'all 1 commit\(s\) signed off' D; rs
c Alice $A "$(so 'feat: a' Alice $A)"; c Alice $A "$(so 'feat: b' Alice $A)"; c Alice $A "$(so 'feat: c' Alice $A)"; t "good: three signed commits are counted" 0 'all 3 commit\(s\)' D; rs
c Alice $A "feat: x"; t "no sign-off" 1 'FAIL .*no Signed-off-by — feat: x' D; rs
c Alice $A "$(so 'feat: x' Bob bob@example.com)"; t "signed by someone else" 1 'does not match author <alice@example.com>' D; rs
c Alice $A "$(so 'feat: x' Alice ALICE@Example.COM)"; t "good: the address match ignores case" 0 'signed off' D; rs
c Alice $A "$(so 'feat: x' 'A. Liddell' $A)"; t "good: a different name with the same address" 0 'signed off' D; rs
c Alice $A "$(so 'feat: x' Bob bob@example.com)
Signed-off-by: Alice <$A>"; t "good: two signers, one is the author" 0 'signed off' D; rs
c Alice $A "$(so 'feat: x' Alice xalice@example.com)"; t "a longer address that ends with the author's" 1 'does not match' D; rs
c Alice $A "$(so 'feat: x' Alice alice@example.com.evil.test)"; t "an address that begins with the author's" 1 'does not match' D; rs
c Alice $A "$(so 'feat: x' Alice $A | sed 's/ <\(.*\)>/ \1/')"; t "a sign-off without angle brackets" 1 'does not match' D; rs
c Alice $A "$(so 'feat: x' Alice $A)

A paragraph of body text after the trailer."; t "a sign-off that is not in the last paragraph is not a trailer" 1 'no Signed-off-by' D; rs
c Alice $A "feat: x

signed-off-by: Alice <$A>"; t "good: git reads the trailer key without regard to case" 0 'signed off' D; rs
c Alice $A "$(so 'feat: a' Alice $A)"; c Alice $A "bad one"; c Alice $A "bad two"
t "the count of failures and the total" 1 '2 of 3 commit\(s\) not signed off' D; t "each failing commit is named" 1 'no Signed-off-by — bad two' D; rs
git checkout -q -b side; c Alice $A "$(so 'feat: s' Alice $A)"; git checkout -q main; c Alice $A "$(so 'feat: m' Alice $A)"; git merge -q --no-ff side -m "Merge side" >/dev/null 2>&1
t "good: an unsigned merge commit is exempt" 0 'all 2 commit\(s\) signed off' D; rs
BOT="49699333+dependabot[bot]@users.noreply.github.com"
c dependabot "$BOT" "$(so 'chore: bump' 'dependabot[bot]' support@github.com)"; t "good: a bot author is exempt from the address match" 0 'signed off' D; rs
c dependabot "$BOT" "chore: bump"; t "a bot still needs the trailer" 1 'no Signed-off-by' D; rs
c Eve "eve+[bot]x@example.com" "$(so 'feat: x' Mallory mallory@example.com)"; t "[bot] in some other address is not a bot" 1 'does not match author' D; rs
c Eve "dependabot[bot]@example.com" "$(so 'feat: x' Mallory mallory@example.com)"; t "[bot] on another domain is not a bot" 1 'does not match author' D; rs
t "an empty range has nothing to check" 0 'nothing to check' $K "$B" "$B"
t "no arguments" 2 'usage' $K
t "an unresolvable base" 2 "cannot resolve 'nosuchref'" $K nosuchref HEAD
t "an unresolvable head" 2 "cannot resolve 'nosuchref'" $K "$B" nosuchref
git checkout -q -b other; c Alice $A "unsigned on another branch"; git checkout -q main
t "the head can be a branch other than HEAD" 1 'no Signed-off-by' $K "$B" other; rs
N=$(mktemp -d) || exit 1; [ -d "$N" ] || exit 1
t "outside a git repository" 2 'cannot resolve' sh -c "cd '$N' && $K x HEAD"
echo "failures: $fails"; exit $((fails > 0))
