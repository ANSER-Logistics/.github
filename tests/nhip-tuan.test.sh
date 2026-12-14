#!/usr/bin/env bash
# Test cho scripts/nhip-tuan.sh: chay script that voi `gh` gia (tests/gh-gia/gh) tra du lieu mau,
# roi kiem tung muc cua bang. Can bash, jq va GNU date (co san tren runner ubuntu).
#
# Chay: bash tests/nhip-tuan.test.sh
set -euo pipefail

GOC=$(cd "$(dirname "$0")/.." && pwd)
SCRIPT="$GOC/scripts/nhip-tuan.sh"
export PATH="$GOC/tests/gh-gia:$PATH"
TAM=$(mktemp -d)
trap 'rm -rf "$TAM"' EXIT

LOI=0
SO_KIEM=0

# Moc thoi gian tuong doi voi luc chay test; tru them 1 gio de khong roi dung bien `floor`.
truoc() { date -u -d "-$1 days -1 hour" +%Y-%m-%dT%H:%M:%SZ; }

# In cac dong cua mot muc, tu dong tieu de toi dong trong dau tien. $1 = "[3]", "[3b]"...
muc() { awk -v h="$1 " 'index($0, h) == 1 { f = 1; next } f && /^$/ { exit } f' "$TAM/ra.txt"; }

dung() { # dung <ten> <lenh...> : lenh thanh cong thi phep kiem dung (dung `if` de `set -e` khong thoat giua chung)
  SO_KIEM=$((SO_KIEM + 1))
  if "${@:2}"; then echo "  ok   $1"; else echo "  SAI  $1"; LOI=$((LOI + 1)); fi
}
# Doc muc vao bien truoc khi grep: `muc | grep -q` voi pipefail co the bao sai khi grep thoat som.
co_dong() { grep -qF -- "$2" <<< "$(muc "$1")"; }
khong_dong() { ! co_dong "$@"; }
co() { dung "$1 co '$2'" co_dong "$1" "$2"; }               # muc phai co dong chua chuoi (nguyen van)
khong_co() { dung "$1 khong co '$2'" khong_dong "$1" "$2"; }
chay() { # chay <thu muc du lieu> [repo...]
  FIXTURE="$1" bash "$SCRIPT" "${@:2}" > "$TAM/ra.txt"
}

# ---------------------------------------------------------------------------------------------
echo "== Du lieu day du: moi muc co ca dung va ca bien"
D="$TAM/day-du"
mkdir -p "$D"
XANH='[{"conclusion": "SUCCESS"}, {"state": "SUCCESS"}, {"conclusion": "SKIPPED"}]'
TEN_DAI="feat: mot tieu de rat dai de kiem viec cat bot o bay muoi ky tu dau tien cua dong nay nhe"
cat > "$D/prs.json" <<JSON
[
  {"number": 1, "title": "$TEN_DAI", "author": {"login": "an"}, "createdAt": "$(truoc 1)", "isDraft": false,
   "reviewDecision": "APPROVED", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH, "latestReviews": [{"state": "APPROVED", "submittedAt": "$(truoc 0)"}]},
  {"number": 2, "title": "xung dot", "author": {"login": "an"}, "createdAt": "$(truoc 1)", "isDraft": false,
   "reviewDecision": "APPROVED", "mergeable": "CONFLICTING", "statusCheckRollup": $XANH, "latestReviews": [{"state": "APPROVED", "submittedAt": "$(truoc 0)"}]},
  {"number": 3, "title": "check do", "author": {"login": "binh"}, "createdAt": "$(truoc 1)", "isDraft": false,
   "reviewDecision": "APPROVED", "mergeable": "MERGEABLE", "statusCheckRollup": [{"conclusion": "SUCCESS"}, {"conclusion": "FAILURE"}], "latestReviews": [{"state": "APPROVED", "submittedAt": "$(truoc 0)"}]},
  {"number": 4, "title": "check dang chay", "author": {"login": "binh"}, "createdAt": "$(truoc 1)", "isDraft": false,
   "reviewDecision": "APPROVED", "mergeable": "MERGEABLE", "statusCheckRollup": [{"conclusion": null, "status": "IN_PROGRESS"}], "latestReviews": [{"state": "APPROVED", "submittedAt": "$(truoc 0)"}]},
  {"number": 5, "title": "khong co check", "author": {"login": "an"}, "createdAt": "$(truoc 1)", "isDraft": false,
   "reviewDecision": "APPROVED", "mergeable": "MERGEABLE", "statusCheckRollup": [], "latestReviews": [{"state": "APPROVED", "submittedAt": "$(truoc 0)"}]},
  {"number": 6, "title": "nhap da duyet", "author": {"login": "an"}, "createdAt": "$(truoc 10)", "isDraft": true,
   "reviewDecision": "APPROVED", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH, "latestReviews": [{"state": "APPROVED", "submittedAt": "$(truoc 0)"}]},
  {"number": 7, "title": "chua sua", "author": {"login": "chi"}, "createdAt": "$(truoc 9)", "isDraft": false,
   "reviewDecision": "CHANGES_REQUESTED", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH, "latestReviews": [{"author": {"login": "lan"}, "state": "CHANGES_REQUESTED", "submittedAt": "$(truoc 5)"}]},
  {"number": 8, "title": "da sua", "author": {"login": "chi"}, "createdAt": "$(truoc 9)", "isDraft": false,
   "reviewDecision": "CHANGES_REQUESTED", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH, "latestReviews": [{"author": {"login": "lan"}, "state": "CHANGES_REQUESTED", "submittedAt": "$(truoc 5)"}]},
  {"number": 9, "title": "moi bi yeu cau sua", "author": {"login": "chi"}, "createdAt": "$(truoc 9)", "isDraft": false,
   "reviewDecision": "CHANGES_REQUESTED", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH, "latestReviews": [{"author": {"login": "lan"}, "state": "CHANGES_REQUESTED", "submittedAt": "$(truoc 1)"}]},
  {"number": 10, "title": "hai nguoi yeu cau sua", "author": {"login": "chi"}, "createdAt": "$(truoc 12)", "isDraft": false,
   "reviewDecision": "CHANGES_REQUESTED", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH,
   "latestReviews": [{"author": {"login": "lan"}, "state": "CHANGES_REQUESTED", "submittedAt": "$(truoc 9)"}, {"author": {"login": "lan"}, "state": "CHANGES_REQUESTED", "submittedAt": "$(truoc 3)"}]},
  {"number": 12, "title": "chua ai duyet", "author": {"login": "dung"}, "createdAt": "$(truoc 3)", "isDraft": false,
   "reviewDecision": null, "mergeable": "MERGEABLE", "statusCheckRollup": $XANH, "latestReviews": []},
  {"number": 13, "title": "vua mo hom nay", "author": {"login": "dung"}, "createdAt": "$(truoc 0)", "isDraft": false,
   "reviewDecision": null, "mergeable": "MERGEABLE", "statusCheckRollup": $XANH, "latestReviews": []},
  {"number": 14, "title": "nhap moi", "author": {"login": "dung"}, "createdAt": "$(truoc 3)", "isDraft": true,
   "reviewDecision": null, "mergeable": "MERGEABLE", "statusCheckRollup": [], "latestReviews": []},
  {"number": 16, "title": "da giao nguoi duyet", "author": {"login": "dung"}, "createdAt": "$(truoc 2)", "isDraft": false,
   "reviewDecision": "REVIEW_REQUIRED", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH, "latestReviews": [],
   "reviewRequests": [{"__typename": "User", "login": "lan"}, {"__typename": "Team", "name": "body"}]},
  {"number": 17, "title": "\"ngoac kep\" \\\\ \$(echo pwned) Tiếng Việt 🚀", "author": {"login": "dung"}, "createdAt": "$(truoc 3)", "isDraft": false,
   "reviewDecision": "REVIEW_REQUIRED", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH,
   "latestReviews": [{"author": {"login": "lan"}, "state": "COMMENTED", "submittedAt": "$(truoc 1)"}]},
  {"number": 15, "title": "khong lay duoc commit", "author": {"login": "chi"}, "createdAt": "$(truoc 9)", "isDraft": false,
   "reviewDecision": "CHANGES_REQUESTED", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH, "latestReviews": [{"author": {"login": "lan"}, "state": "CHANGES_REQUESTED", "submittedAt": "$(truoc 5)"}]}
]
JSON
echo "{\"commits\": [{\"committedDate\": \"$(truoc 8)\"}, {\"committedDate\": \"$(truoc 6)\"}]}" > "$D/pr-7.json"
echo "{\"commits\": [{\"committedDate\": \"$(truoc 6)\"}, {\"committedDate\": \"$(truoc 1)\"}]}" > "$D/pr-8.json"
echo "{\"commits\": [{\"committedDate\": \"$(truoc 2)\"}]}" > "$D/pr-9.json"
echo "{\"commits\": [{\"committedDate\": \"$(truoc 4)\"}]}" > "$D/pr-10.json"
echo '{"commits": []}' > "$D/pr-15.json"
cat > "$D/issues.json" <<'JSON'
[
  {"number": 100, "assignees": [{"login": "an"}], "labels": [{"name": "bug"}]},
  {"number": 101, "assignees": [], "labels": []},
  {"number": 102, "assignees": [{"login": "an"}, {"login": "chi"}], "labels": []}
]
JSON
chay "$D" org/repo

# [0] viec cua tung nguoi: gom dung tu cac muc ben duoi, moi nguoi mot dong
co "[0]" "an: go xung dot #2; dong hoac mo lai nhap #6 (10 ngay)"
co "[0]" "binh: sua check #3; sua check #4"
co "[0]" "chi: sua theo review #7 (5 ngay); sua theo review #15 (5 ngay); sua theo review #10 (3 ngay)"
co "[0]" "lan: duyet lai #8 (1 ngay); duyet #16 (2 ngay)"   # nguoi yeu cau sua duyet lai; nguoi duoc giao duyet
co "[0]" "body: duyet #16 (2 ngay)"                          # giao cho team
co "[0]" "(chua giao nguoi duyet): duyet #12 (3 ngay)"
co "[0]" "(nguoi gop): gop #1; gop #5"
khong_co "[0]" "#9"                                          # duoi nguong thi khong thanh viec
khong_co "[0]" "#13"
khong_co "[0]" "#14"
khong_co "[0]" "dung:"                                       # #12, #16 cho nguoi duyet, khong phai tac gia
DAU=$(muc "[0]" | awk 'NR == 1 {print $1}')
dung "[0] nguoi that len dau, xep theo ten" [ "$DAU" = "an:" ]
CUOI=$(muc "[0]" | tail -2 | cut -c3 | tr -d '\n')
dung "[0] nhom chua ro nguoi nam cuoi" [ "$CUOI" = "((" ]

# [1] san sang gop: chi PR khong nhap, da duyet, khong xung dot, moi check xanh/bo qua.
co "[1]" "#1  an  ${TEN_DAI:0:70}"
khong_co "[1]" "${TEN_DAI:0:71}"            # tieu de cat o 70 ky tu
co "[1]" "#5  an  khong co check"            # khong co check nao van tinh la xanh
khong_co "[1]" "#2 "
khong_co "[1]" "#3 "
khong_co "[1]" "#4 "
khong_co "[1]" "#6 "                          # nhap thi khong bao gio san sang gop

# [2] da duyet nhung khong gop duoc
co "[2]" "#2  an  mergeable=CONFLICTING  xung dot"
co "[2]" "#3  binh  mergeable=MERGEABLE  check do"
co "[2]" "#4  binh  mergeable=MERGEABLE  check dang chay"   # check chua xong chua phai xanh
khong_co "[2]" "#1 "
khong_co "[2]" "#6 "

# [3] / [3b] tach theo lan day commit cuoi so voi lan yeu cau sua
co "[3]" "#7  chi  5 ngay  chua sua"         # commit cuoi truoc lan yeu cau sua
co "[3]" "#10  chi  3 ngay  hai nguoi yeu cau sua"   # lay lan yeu cau sua MOI NHAT
co "[3]" "#15  chi  5 ngay  khong lay duoc commit"   # khong co commit: khong coi la da sua
khong_co "[3]" "#8 "
khong_co "[3]" "#9 "                          # moi 1 ngay, duoi nguong 2 ngay
co "[3b]" "#8  chi  1 ngay  da sua"           # so ngay tinh tu lan day
khong_co "[3b]" "#7 "
khong_co "[3b]" "#9 "
khong_co "[3b]" "#15 "
# Thu tu: cho lau nhat len dau.
DAU=$(muc "[3]" | awk 'NR == 1 {print $1}')
dung "[3] sap xep cho lau nhat len dau" [ "$DAU" = "#7" ]

# [4] chua ai duyet qua 1 ngay, khong tinh nhap
co "[4]" "#12  dung  3 ngay  chua ai duyet"
co "[4]" "#16  dung  2 ngay  da giao nguoi duyet"
# Chi co binh luan van la chua duyet; tieu de la du lieu la: in nguyen van, khong chay $(...).
# shellcheck disable=SC2016 # co y de nguyen \$(...) de kiem no khong bi chay
co "[4]" '#17  dung  3 ngay  "ngoac kep" \ $(echo pwned) Tiếng Việt 🚀'
co "[0]" "(chua giao nguoi duyet): duyet #12 (3 ngay); duyet #17 (3 ngay)"
khong_co "[0]" "lan: duyet #17"                 # nguoi chi binh luan khong tu thanh nguoi duyet
khong_co "[4]" "#13 "
khong_co "[4]" "#14 "

# [5] nhap qua 7 ngay
co "[5]" "#6  an  10 ngay  nhap da duyet"
khong_co "[5]" "#14 "

# [6] tai theo nguoi
co "[6]" "an  issue=2  pr=4"
co "[6]" "chi  issue=1  pr=5"
co "[6]" "binh  issue=0  pr=2"
co "[6]" "chua co nguoi nhan: 1 issue"
co "[6]" "chua co nhan:       2 issue"

# ---------------------------------------------------------------------------------------------
echo "== Repo trong: khong PR, khong issue"
D="$TAM/trong"
mkdir -p "$D"
echo '[]' > "$D/prs.json"
echo '[]' > "$D/issues.json"
chay "$D" org/trong
for m in "[0]" "[1]" "[2]" "[3]" "[3b]" "[4]" "[5]"; do co "$m" "(khong co)"; done
co "[6]" "chua co nguoi nhan: 0 issue"

# ---------------------------------------------------------------------------------------------
echo "== Repo khong bao ve nhanh: reviewDecision rong, suy tu review; tai khoan da xoa"
D="$TAM/khong-bao-ve"
mkdir -p "$D"
cat > "$D/prs.json" <<JSON
[
  {"number": 1, "title": "da duyet", "author": {"login": "an"}, "createdAt": "$(truoc 2)", "isDraft": false,
   "reviewDecision": "", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH,
   "latestReviews": [{"author": {"login": "lan"}, "state": "APPROVED", "submittedAt": "$(truoc 1)"}]},
  {"number": 2, "title": "bi yeu cau sua", "author": {"login": "chi"}, "createdAt": "$(truoc 9)", "isDraft": false,
   "reviewDecision": "", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH,
   "latestReviews": [{"author": {"login": "lan"}, "state": "CHANGES_REQUESTED", "submittedAt": "$(truoc 5)"}]},
  {"number": 3, "title": "tac gia da xoa tai khoan", "author": null, "createdAt": "$(truoc 3)", "isDraft": false,
   "reviewDecision": "", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH, "latestReviews": []},
  {"number": 4, "title": "mot duyet mot yeu cau sua", "author": {"login": "chi"}, "createdAt": "$(truoc 9)", "isDraft": false,
   "reviewDecision": "", "mergeable": "MERGEABLE", "statusCheckRollup": $XANH,
   "latestReviews": [{"author": {"login": "an"}, "state": "APPROVED", "submittedAt": "$(truoc 4)"},
                     {"author": {"login": "lan"}, "state": "CHANGES_REQUESTED", "submittedAt": "$(truoc 4)"}]}
]
JSON
echo "{\"commits\": [{\"committedDate\": \"$(truoc 6)\"}]}" > "$D/pr-2.json"
echo "{\"commits\": [{\"committedDate\": \"$(truoc 2)\"}]}" > "$D/pr-4.json"
echo '[]' > "$D/issues.json"
chay "$D" org/khong-bao-ve
co "[1]" "#1  an  da duyet"
co "[3]" "#2  chi  5 ngay  bi yeu cau sua"
co "[3b]" "#4  chi  2 ngay  mot duyet mot yeu cau sua"   # co yeu cau sua thi chua duoc gop, du co nguoi duyet
khong_co "[1]" "#4 "
co "[4]" "#3  (tai khoan da xoa)  3 ngay"
co "[6]" "(tai khoan da xoa)  issue=0  pr=1"
co "[0]" "lan: duyet lai #4 (2 ngay)"
co "[0]" "(chua giao nguoi duyet): duyet #3 (3 ngay)"

# ---------------------------------------------------------------------------------------------
echo "== Repo lon: cham tran 100 PR / 300 issue thi bao; JSON > 128 KB khong vo tran tham so"
D="$TAM/lon"
mkdir -p "$D"
DEM=$(printf 'x%.0s' {1..1500})   # ten check dai: 100 PR ~ 160 KB, nhu repo that co nhieu check
for i in $(seq 1 100); do
  echo "{\"number\": $i, \"title\": \"pr $i\", \"author\": {\"login\": \"u$((i % 7))\"}, \"createdAt\": \"$(truoc 0)\", \"isDraft\": false,
    \"reviewDecision\": \"REVIEW_REQUIRED\", \"mergeable\": \"MERGEABLE\", \"statusCheckRollup\": [{\"conclusion\": \"SUCCESS\", \"name\": \"$DEM\"}], \"latestReviews\": []}"
done | jq -s . > "$D/prs.json"
seq 1 300 | jq -s 'map({number: ., assignees: [], labels: []})' > "$D/issues.json"
BAT_DAU=$SECONDS
chay "$D" org/lon
dung "du lieu mau that su lon hon 128 KB" [ "$(wc -c < "$D/prs.json")" -gt 131072 ]
dung "100 PR chay duoi 20 giay" [ $((SECONDS - BAT_DAU)) -lt 20 ]
dung "canh bao tran PR" grep -q "CANH BAO: chi doc 100 PR" "$TAM/ra.txt"
dung "canh bao tran issue" grep -q "CANH BAO: chi doc 300 issue" "$TAM/ra.txt"
co "[6]" "chua co nguoi nhan: 300 issue"
co "[6]" "u0  issue=0  pr=14"
# Du lieu day du o tren duoi tran: khong canh bao.
chay "$TAM/day-du" org/repo
khong_canh_bao() { ! grep -q "CANH BAO" "$TAM/ra.txt"; }
dung "duoi tran thi khong canh bao" khong_canh_bao

# ---------------------------------------------------------------------------------------------
echo "== Nhieu repo: moi repo mot khoi"
chay "$TAM/trong" org/mot org/hai
dung "in tieu de cho ca hai repo" [ "$(grep -c '^org/' "$TAM/ra.txt")" = 2 ]

# ---------------------------------------------------------------------------------------------
echo "== Thieu tham so"
bash "$SCRIPT" > /dev/null 2>&1 && ma=0 || ma=$?
dung "khong co repo nao thi thoat ma 2" [ "$ma" = 2 ]

echo
echo "$((SO_KIEM - LOI))/$SO_KIEM phep kiem dung"
[ "$LOI" = 0 ]
