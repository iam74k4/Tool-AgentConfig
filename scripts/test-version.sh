#!/bin/bash
# usage: test-version.sh <version.sh>   使い捨ての origin と作業コピーで version.sh を試す（本物のリポジトリには触らない）
# shellcheck disable=SC1083,SC2015
SRC=$(realpath "$1"); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export GIT_CONFIG_GLOBAL=$T/gc GIT_CONFIG_NOSYSTEM=1; unset GITHUB_ACTIONS
git config --global user.name t; git config --global user.email t@example.com; git config --global init.defaultBranch main; git config --global advice.detachedHead false
git init -q --bare $T/o.git; git init -q $T/w; cd $T/w || exit 1; git remote add origin $T/o.git
mkdir -p scripts Config; cp "$SRC" scripts/version.sh; chmod +x scripts/version.sh
conf(){ printf '%s\n' "$@" > scripts/version.conf; }
conf 'NAME=Demo' 'VERSION_FILES="Config/Base.xcconfig"' 'CHANGELOGS="CHANGELOG.md"' 'NOTE="審査に出る"'
setv(){ printf 'MARKETING_VERSION = %s // c\n' $1 > Config/Base.xcconfig; printf '# c\n\n## [未リリース]\n\n## [%s] - x\n\n- a\n\n## [0.0.1]\n' ${2:-$1} > CHANGELOG.md; git add -A; git commit -qm "v$1"; }
pass=0; bad=0
ok(){ pass=$((pass+1)); echo "ok   $1"; }; ng(){ bad=$((bad+1)); echo "NG   $1"; }
t(){ local want=$1 re=$2 name=$3; shift 3; out=$("$@" 2>&1 </dev/null); c=$?; if [ $c = $want ] && grep -qE "$re" <<<"$out"; then ok "$name"; else ng "$name (exit $c)"; echo "$out" | sed 's/^/       /'; fi; }
R=./scripts/version.sh
git commit -q --allow-empty -m init; git push -q origin main
git switch -qc develop; setv 0.1.0
t 1 'リリースの中身が無い' '初回: main が空なら止まる' $R check
t 1 'main の履歴にありません' 'develop だけのコミットは止まる' $R verify v0.1.0 HEAD
t 0 '^0\.1\.0$' 'show' $R show
t 0 'そろっています' 'files' $R files
n=$($R build-number); [ "$n" -gt 29000000 ] && [ "$n" -lt 2100000000 ] && ok "build-number は整数で Android の上限より小さい（$n）" || ng "build-number $n"
git switch -q main; git merge -q --no-ff develop -m m1; git push -q origin main; git switch -q develop
t 0 '最初のリリース' '初回: 確認が通る' $R check
t 0 '審査に出る' 'NOTE を見せる' $R check
t 1 '\-\-yes' '端末でなければ --yes が要る' $R tag
[ -z "$(git ls-remote --tags origin)" ] && ok 'ここまでタグは打たれていない' || ng tag
git switch -q --detach origin/main; t 1 'ではありません。先に' 'at-tag: タグの前は止まる' $R at-tag; git switch -q develop
t 0 'v0.1.0 を打ちました' '初回: tag' $R tag --yes
[ "$(git rev-parse v0.1.0^{commit})" = "$(git rev-parse origin/main)" ] && ok 'タグは main の先頭' || ng 'タグの場所'
[ "$(git cat-file -t v0.1.0)" = tag ] && ok '注釈付きのタグ' || ng 注釈
git switch -q --detach v0.1.0; t 0 'は v0.1.0 です' 'at-tag: タグの上なら通る' $R at-tag
echo >> CHANGELOG.md; t 1 'コミットしていない変更' 'at-tag: 変更があれば止まる' $R at-tag; git checkout -q CHANGELOG.md; git switch -q develop
t 1 'リリース済み' '同じ版は二度打てない' $R tag --yes
t 0 '最初のリリース' 'CI: push 済みの自分のタグで通る' $R verify v0.1.0 v0.1.0
rel(){ git switch -q develop; setv $1 $2; git switch -q main; git merge -q --no-ff develop -m "m$1"; git push -q origin main; git switch -q develop; }
rel 0.1.2;  t 1 '次は v0.1.1・v0.2.0・v1.0.0' '1 つ飛ばしは止まる' $R tag --yes
rel 0.3.0;  t 1 '連番になっていません' 'minor 飛ばしは止まる' $R tag --yes
rel 0.2.1;  t 1 '連番になっていません' 'minor を上げて patch が 0 でない' $R tag --yes
rel 0.2.0 0.1.9; t 1 '食い違って' 'CHANGELOG と不一致は止まる' $R tag --yes
rel 0.2;    t 1 'X.Y.Z の形' '2 桁の版は止まる' $R tag --yes
rel 0.2.0;  t 0 'v0.2.0 を打ちました' 'minor を上げて tag' $R tag --yes
rel 0.2.1;  git tag v0.2.1; t 1 '手元にだけ' '手元だけのタグがあれば止まる' $R tag --yes; git tag -d v0.2.1 >/dev/null
t 0 'v0.2.1 を打ちました' '差し戻し後の patch' $R tag --yes
t 1 '連番になっていません' '古いタグの再実行は止まる' $R verify v0.2.0 v0.2.0
for i in 2 3 4 5 6 7 8 9; do git push -q origin origin/main:refs/tags/v0.2.$i; done
rel 0.2.10; t 0 'v0.2.10 を打ちました' '9 の次は 10（数として並べる）' $R tag --yes
rel 0.2.11; t 1 'title=version::.*食い違' 'CI: 注釈の形で出る' env GITHUB_ACTIONS=true $R verify v0.2.12 origin/main
t 1 'vX.Y.Z の形' 'beta のタグは止まる' $R verify v0.2.11-beta.1 origin/main
printf '#!/bin/sh\nexit 1\n' > $T/o.git/hooks/pre-receive; chmod +x $T/o.git/hooks/pre-receive
t 1 'push できません' 'push が断られたら手元のタグも消す' $R tag --yes
git rev-parse -q --verify refs/tags/v0.2.11 >/dev/null && ng '手元に残った' || ok '手元にタグが残っていない'
rm $T/o.git/hooks/pre-receive
# 自動（auto-release.yml）
merge(){ git switch -q develop; setv $1; git push -q origin develop; }
land(){ git switch -q main; git merge -q --no-ff develop -m "m$1"; git push -q origin main; }
auto(){ : > $T/out; GITHUB_OUTPUT=$T/out $R auto; }
conf 'NAME=Demo' 'VERSION_FILES="Config/Base.xcconfig"' 'CHANGELOGS="CHANGELOG.md"' 'NOTE="審査に出る"' 'RELEASE_WORKFLOWS="a.yml b.yml"'
merge 0.2.10; t 1 'v0.2.10 はリリース済み' 'next: 版の上げ忘れは止まる' $R next
merge 0.2.13; t 1 '連番になっていません' 'next: 番号の飛びは止まる' $R next
merge 0.2.11; t 0 'main へマージすると v0.2.11 を打ちます。審査に出る' 'next: 次の番号なら通る' $R next
t 1 'main の履歴にありません' 'auto: develop では打たない' auto
[ -z "$(git ls-remote --tags origin v0.2.11)" ] && ok 'ここまで v0.2.11 は打たれていない' || ng 'auto の前のタグ'
land 0.2.11; t 0 'v0.2.11 を打ちました' 'auto: マージのあとに打つ' auto
[ "$(git ls-remote origin 'v0.2.11^{}' | cut -f1)" = "$(git rev-parse HEAD)" ] && ok 'auto: タグはマージのコミット' || ng 'auto のタグの場所'
[ "$(cat $T/out)" = "$(printf 'tag=v0.2.11\nworkflows=a.yml b.yml\ngithub_release=')" ] && ok 'auto: 公開のワークフローを渡す' || ng 'auto の出力'
t 0 '公開を始めます' 'auto: 同じコミットのやり直しは続きから' auto
grep -q '^tag=v0.2.11$' $T/out && ok 'auto: やり直しでも渡す' || ng 'やり直しの出力'
git commit -q --allow-empty -m docs; git push -q origin main
t 0 '何も出しません' 'auto: 版が上がっていなければ打たない' auto
[ ! -s $T/out ] && ok 'auto: 出さないときは何も渡さない' || ng '出さないときの出力'
git switch -q develop; git merge -q main -m back
# 初回の準備が済むまで止めておく（AUTO_RELEASE=no）
echo 'AUTO_RELEASE=no' >> scripts/version.conf; merge 0.2.12; t 0 'マージしても v0.2.12 は打ちません' 'next: 止めてあれば、そう言って通る' $R next
land 0.2.12; t 0 'v0.2.12 は打ちません' 'auto: 止めてあれば打たない' auto
[ -z "$(git ls-remote --tags origin v0.2.12)" ] && [ ! -s $T/out ] && ok 'auto: タグも出力も無い' || ng '止めてあるときのタグ'
t 0 'v0.2.12 を打ちました' '止めてあっても、手では打てる' $R tag --yes
t 0 '公開を始めます' 'auto: 手で打ったタグからは出す' auto
git switch -q develop; git merge -q main -m back
# 起点と、いろいろな版のファイル
conf 'VERSION_FILES="package.json package-lock.json app.json pyproject.toml a/__init__.py i.iss p.plist project.yml VERSION"' 'CHANGELOGS="C.md"' 'BASELINE=0.15.0' 'extra_check() { [ -f "$1/VERSION" ] && ! grep -q 9.9.9 "$1/VERSION"; }'
files(){ mkdir -p a; printf '{\n  "name": "x",\n  "version": "%s",\n  "d": {"version": "7.7.7"}\n}\n' $1 | tee package.json > app.json
 printf '{\n  "version": "%s",\n  "packages": {\n    "": {\n      "version": "%s"\n    },\n    "node_modules/z": {\n      "version": "3.2.1"\n' $1 $1 > package-lock.json
 printf '[build-system]\nversion = "5.5.5"\n[project]\nname = "x"\nversion = "%s"\n[tool.x]\nversion = "8.8.8"\n' $1 > pyproject.toml
 printf '__version__ = "%s"\n' $1 > a/__init__.py; printf '#define AppName "x"\r\n#define AppVersion "%s"\r\nAppVersion={#AppVersion}\r\n' $1 > i.iss
 printf '<key>A</key>\n<string>q</string>\n<key>CFBundleShortVersionString</key>\n\t<string>%s</string>\n<key>CFBundleVersion</key><string>1</string>\n' $1 > p.plist
 printf 'targets:\n  A:\n    MARKETING_VERSION: "%s"\n  B:\n    MARKETING_VERSION: %s\n' $1 $1 > project.yml; echo $1 > VERSION; printf '# C\n\n## %s（未公開）\n\n## 0.1.0\n' $1 > C.md; }
files 0.15.1; t 0 '0.15.1 でそろって' '9 種類のファイルを読む' $R files
for f in package.json package-lock.json app.json pyproject.toml a/__init__.py i.iss p.plist VERSION C.md; do files 0.15.1; sed -i 's/0\.15\.1/0.15.2/' $f; t 1 '食い違|違う版が' "ずれを見つける: $f" $R files; done
files 0.15.1; sed -i '0,/0\.15\.1/s//0.15.2/' project.yml; t 1 '違う版が' '1 つのファイルの中のずれ' $R files
files 0.15.1; printf '_FALLBACK_VERSION = "0.15.0"\n' > a/__init__.py; t 1 '0.15.0' '予備の版のずれ（_FALLBACK_VERSION）' $R files
files 0.15.1; sed -i 's/0.15.1/0.15.2/' C.md; [ -z "$(GITHUB_ACTIONS=true $R show 2>/dev/null)" ] && GITHUB_ACTIONS=true $R show 2>&1 >/dev/null | grep -q '::error' && ok 'show の失敗理由は標準エラーに出る' || ng 'show の失敗理由'
files 9.9.9; t 1 'extra_check' 'extra_check で止まる' $R files
files 0.15.1; sed -i '/version/d' app.json; t 1 '版が見つかりません' '版の無いファイル' $R files
files 0.15.1; git add -A; git commit -qm k; git fetch -q; git merge -q -s ours -m mm origin/main; git push -q origin HEAD:main
t 0 '0.15.0 の次の番号' 'BASELINE から数える' $R check
t 0 'v0.15.1 を打ちました' 'BASELINE の次を打つ' $R tag --yes
files 0.16.0; git add -A; git commit -qm k2; git push -q origin HEAD:main; t 0 '0.15.1 の次の番号' 'タグが BASELINE を越えたら、タグから数える' $R check
conf 'VERSION_FILES="VERSION"' 'BRANCH=develop'; git add -A; git commit -qm k3; git push -q origin develop; t 0 '0.15.1 の次|0.16.0' 'main でないブランチ' $R check
conf 'NAME=x'; t 1 'VERSION_FILES がありません' '設定が足りない' $R files
conf 'VERSION_FILES="VERSION"'; mv $T/o.git $T/x.git
t 1 'origin の main を取って' 'origin に届かなければ止まる' $R check
t 1 'title=version::origin のタグを読め' 'CI: タグを読めない理由が見える' env GITHUB_ACTIONS=true $R verify v0.16.0 origin/main
t 2 'usage' '知らないコマンド' $R push
echo "pass=$pass ng=$bad"; [ $bad = 0 ]
