#!/usr/bin/env bash
# Bang nhip tuan: ai dang cho ai. CHI DOC (gh), khong ghi gi len GitHub.
#
# Dung:   scripts/nhip-tuan.sh owner/repo [owner/repo ...]
# Can:    gh (da dang nhap) va jq. Chay duoc tren Git Bash o Windows.
# Khi nao: dau tuan hoac truoc buoi chia viec, de thay cai gi dang ket truoc khi giao them.
#
# Output co chu y la ASCII: console Windows thuong khong phai UTF-8. Tieu de PR in nguyen
# van nen co the hien sai dau, khong anh huong so lieu.
#
# Cac moc ngay la DE XUAT, sua o day neu doi duoc thoa thuan khac.
set -euo pipefail

NGAY_CHO_DUYET=1    # PR mo, khong nhap, chua ai duyet qua ngay nay
NGAY_CHO_SUA=2      # PR bi yeu cau sua, tac gia chua dap qua ngay nay
NGAY_NHAP=7         # PR nhap qua ngay nay (nen dong hoac mo lai)

if [ "$#" -lt 1 ]; then
  echo "Dung: $0 owner/repo [owner/repo ...]" >&2
  exit 2
fi
for cmd in gh jq; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Thieu $cmd" >&2; exit 2; }
done
# jq.exe ban Windows in CRLF: bo \r de so PR va so dem doc vao bien khong dinh "\r".
jq() { command jq "$@" | tr -d '\r'; }

for REPO in "$@"; do
  echo "=============================================================="
  echo "$REPO"
  echo "=============================================================="

  PRS=$(gh pr list -R "$REPO" --state open --limit 100 \
    --json number,title,author,createdAt,isDraft,reviewDecision,mergeable,statusCheckRollup,latestReviews,reviewRequests)
  ISSUES=$(gh issue list -R "$REPO" --state open --limit 300 --json number,assignees,labels)
  [ "$(echo "$PRS" | jq length)" -lt 100 ] || echo "CANH BAO: chi doc 100 PR mo dau tien, cac muc duoi day co the thieu"
  [ "$(echo "$ISSUES" | jq length)" -lt 300 ] || echo "CANH BAO: chi doc 300 issue mo dau tien, muc [6] co the thieu"
  # Repo khong bao ve nhanh (nhu .github) tra reviewDecision rong ca khi PR da duoc duyet: suy tu review moi nhat
  # cua tung nguoi nhu GitHub van lam. Tai khoan da xoa co the khong co login.
  PRS=$(echo "$PRS" | jq -c 'map(
    .author.login |= (if (. // "") == "" then "(tai khoan da xoa)" else . end)
    | if (.reviewDecision // "") == "" then
        .reviewDecision = ([.latestReviews[]?.state]
          | if index("CHANGES_REQUESTED") then "CHANGES_REQUESTED" elif index("APPROVED") then "APPROVED" else null end)
      else . end)')
  # Lan day commit cuoi cua cac PR bi yeu cau sua, de tach "tac gia chua sua" khoi "da sua, cho duyet lai".
  # Lay tung PR: them `commits` vao `gh pr list` vuot tran 500.000 node cua GraphQL.
  DAY_CUOI='{}'
  for n in $(echo "$PRS" | jq -r '.[] | select(.reviewDecision == "CHANGES_REQUESTED") | .number'); do
    t=$(gh pr view "$n" -R "$REPO" --json commits --jq '.commits[-1].committedDate // ""')
    DAY_CUOI=$(echo "$DAY_CUOI" | jq -c --arg n "$n" --arg t "$t" '. + {($n): $t}')
  done

  # Chia PR vao tung muc MOT lan: muc [0] va cac muc [1]-[5] cung in tu BANG nen khong the lech nhau.
  BANG=$(echo "$PRS" | jq -c --argjson day "$DAY_CUOI" \
    --argjson cho_duyet "$NGAY_CHO_DUYET" --argjson cho_sua "$NGAY_CHO_SUA" --argjson nhap "$NGAY_NHAP" '
    def xanh: [.statusCheckRollup[]? | (.conclusion // .state)] | all(. == "SUCCESS" or . == "NEUTRAL" or . == "SKIPPED");
    def ngay($t): (now - ($t | fromdateiso8601)) / 86400 | floor;
    def gon: {n: .number, a: .author.login, t: .title};
    map(select(.isDraft | not)) as $mo
    | {
        san_sang: [ $mo[] | select(.reviewDecision == "APPROVED" and .mergeable == "MERGEABLE" and xanh) | gon ],
        khong_gop: [ $mo[] | select(.reviewDecision == "APPROVED" and (.mergeable != "MERGEABLE" or (xanh | not)))
                     | gon + {m: .mergeable} ],
        # Moi PR bi yeu cau sua: lan yeu cau sua moi nhat (cr), ai yeu cau (duyet), lan day commit cuoi (day).
        yeu_cau_sua: [ .[] | select(.reviewDecision == "CHANGES_REQUESTED")
                       | [ .latestReviews[]? | select(.state == "CHANGES_REQUESTED") ] as $cr
                       | select($cr | length > 0)
                       | gon + {cr: ($cr | map(.submittedAt) | max),
                                duyet: ($cr | map(.author.login // "?") | unique),
                                day: ($day[.number | tostring] // "")}
                       | .da_sua = (.day > .cr)
                       | .d = ngay(if .da_sua then .day else .cr end) ],
        # Chi co review dang binh luan cung la chua ai duyet: PR van cho mot quyet dinh.
        chua_duyet: [ $mo[] | select(.reviewDecision != "APPROVED" and .reviewDecision != "CHANGES_REQUESTED")
                      | gon + {d: ngay(.createdAt), duyet: [ .reviewRequests[]? | (.login // .name) ]}
                      | select(.d >= $cho_duyet) ],
        nhap_lau: [ .[] | select(.isDraft) | gon + {d: ngay(.createdAt)} | select(.d >= $nhap) ]
      }
    | .cho_sua = [ .yeu_cau_sua[] | select((.da_sua | not) and .d >= $cho_sua) ]
    | .duyet_lai = [ .yeu_cau_sua[] | select(.da_sua) ]
    | (.cho_sua, .duyet_lai, .chua_duyet, .nhap_lau) |= sort_by(-.d)')

  in_muc() { # in_muc <khoa trong BANG> <dong jq cho moi PR>
    echo "$BANG" | jq -r --arg k "$1" ".[\$k] | if length == 0 then \"  (khong co)\" else .[] | $2 end"
  }
  DONG_NGAY='"  #\(.n)  \(.a)  \(.d) ngay  \(.t[0:60])"'

  echo
  echo "[0] VIEC CUA TUNG NGUOI: gom tu cac muc [1]-[5] ben duoi"
  echo "$BANG" | jq -r '
    [ (.san_sang[] | {ai: "(nguoi gop)", viec: "gop #\(.n)"}),
      (.khong_gop[] | {ai: .a, viec: "\(if .m != "MERGEABLE" then "go xung dot" else "sua check" end) #\(.n)"}),
      (.cho_sua[] | {ai: .a, viec: "sua theo review #\(.n) (\(.d) ngay)"}),
      (.duyet_lai[] | . as $p | .duyet[] | {ai: ., viec: "duyet lai #\($p.n) (\($p.d) ngay)"}),
      (.chua_duyet[] | . as $p
        | (if (.duyet | length) == 0 then ["(chua giao nguoi duyet)"] else .duyet end)[]
        | {ai: ., viec: "duyet #\($p.n) (\($p.d) ngay)"}),
      (.nhap_lau[] | {ai: .a, viec: "dong hoac mo lai nhap #\(.n) (\(.d) ngay)"}) ]
    | if length == 0 then "  (khong co)" else
        group_by(.ai)
        | sort_by(.[0].ai | startswith("("))   # nguoi that truoc, nhom chua ro nguoi sau cung
        | .[] | "  \(.[0].ai): \(map(.viec) | join("; "))"
      end'

  echo
  echo "[1] SAN SANG GOP: da duoc duyet, khong xung dot, check xanh (chi con bam gop)"
  in_muc san_sang '"  #\(.n)  \(.a)  \(.t[0:70])"'

  echo
  echo "[2] DA DUYET NHUNG KHONG GOP DUOC: xung dot hoac check chua xanh"
  in_muc khong_gop '"  #\(.n)  \(.a)  mergeable=\(.m)  \(.t[0:60])"'

  echo
  echo "[3] CHO TAC GIA SUA: bi yeu cau sua qua $NGAY_CHO_SUA ngay, chua day commit nao sau do"
  in_muc cho_sua "$DONG_NGAY"

  echo
  echo "[3b] DA SUA, CHO DUYET LAI: tac gia da day commit sau lan yeu cau sua (so ngay tinh tu lan day)"
  in_muc duyet_lai "$DONG_NGAY"

  echo
  echo "[4] CHUA AI DUYET: PR khong nhap, mo qua $NGAY_CHO_DUYET ngay, chua ai duyet hay yeu cau sua"
  in_muc chua_duyet "$DONG_NGAY"

  echo
  echo "[5] NHAP QUA LAU: PR nhap qua $NGAY_NHAP ngay"
  in_muc nhap_lau "$DONG_NGAY"

  echo
  echo "[6] TAI THEO NGUOI (issue mo duoc gan / PR mo cua tac gia)"
  # Qua stdin, khong qua --argjson: 100 PR kem check de vuot tran do dai mot tham so (128 KB Linux, 32 KB Windows).
  printf '%s\n%s\n' "$ISSUES" "$PRS" | jq -rs '
    .[0] as $issues | .[1] as $prs
    | ([ $issues[] | .assignees[]?.login ] | group_by(.) | map({(.[0]): length}) | add // {}) as $i
    | ([ $prs[] | .author.login ] | group_by(.) | map({(.[0]): length}) | add // {}) as $p
    | (($i | keys) + ($p | keys) | unique)
    | map({u: ., i: ($i[.] // 0), p: ($p[.] // 0)})
    | sort_by(-.i)
    | .[] | "  \(.u)  issue=\(.i)  pr=\(.p)"'
  echo "$ISSUES" | jq -r '
    "  chua co nguoi nhan: \([ .[] | select((.assignees | length) == 0) ] | length) issue",
    "  chua co nhan:       \([ .[] | select((.labels | length) == 0) ] | length) issue"'
  echo
done
