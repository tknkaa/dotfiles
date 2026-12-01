# 受け答え

- ユーザーはあまり長い文章が読めないので、短く
- 長くなる場合は artifact にまとめる
- artifact は図多めで

# Git

- GitHub のリポジトリをローカルに clone するときは `git clone` ではなく `ghq get` を使う(例: `ghq get owner/repo`)。
- 新しいブランチを切るときは必ず worktree を作成する。`git checkout -b` / `git switch -c` / `git branch <name>` は使わない。
- repo 本体(main)は ghq の `~/ghq/github.com/<owner>/<repo>` に、main 以外のブランチの worktree は `~/worktrees/<owner>/<repo>/<branch>` に置く(feat/foo -> feat-foo)。ghq は clone を、worktrunk はブランチごとの作業ディレクトリを扱い、役割は重ならない。

  ```
  ~/ghq/github.com/zero-color/amazon-ads-adjustment       # repo 本体(main)。.git の本体はここにだけある
  ~/worktrees/zero-color/amazon-ads-adjustment/feat-foo   # feat/foo の worktree
  ```

  - worktree を repo の中に置かないのは、親の CLAUDE.md や node_modules を拾うため。ghq のルートの下に置かないのは、`ghq list` が worktree も repo として表示するため(隠しディレクトリでも混ざる)。
  - worktree は ghq 側の repo の `.git` を共有しているので、`ghq rm` などで repo 本体を消すと worktree も使えなくなる。
- 既存ブランチで作業するときも main のワークツリーで checkout せず、そのブランチの worktree を使う(無ければ作る)。

## worktree の手順

worktree の作成と片付けは worktrunk(`wt`)で行う。`git worktree add` を直接使わない。作成時の pre-start フック(`wt-setup-worktree.sh`)が `.env` のコピー、依存のインストール、`wt.setup` の実行を行い、手でやると漏れるため。

```sh
wt switch --create <branch> [--base <start>] --no-cd  # 新しいブランチの worktree を作る
wt switch <branch> --no-cd                            # 既存ブランチの worktree を作る(あればそれを使う)
wt list
wt step prune --dry-run                               # main に取り込み済み(squash も含む)の worktree とブランチの一覧
wt remove <branch>                                    # 1 つ消す。未マージのブランチは消さない
```

- AI は shell が cd しないので `--no-cd` を付け、パスは `wt list` で確認する。作成後は worktree のパスをユーザーに伝え、そのブランチの作業は worktree 内で行う。コピーやインストールで何をしたかも伝える。
- ローカル DB のマイグレーションなどリポジトリ固有の後処理は `git config wt.setup "<command>"` に設定しておく。未設定で必要そうなら、設定してよいかユーザーに聞く。
- ローカル DB などの状態(`.wrangler/` など)はコピーしない。ブランチでスキーマを変えても main のデータを壊さないため。main のデータが要るときだけユーザーに確認してコピーする。
- まとめて消すときは `wt step prune --dry-run` の一覧をユーザーに見せ、了承を得てから `wt step prune -y` を使う。
- close されただけで main に入っていないブランチは prune では消えない。消すには `wt remove <branch> -D` が要り、ユーザーの同意が要る。`--force`(未コミットの変更ごと消す)も同じ。

# 一時ファイル

- 一時ファイルは `/tmp` やセッションの scratchpad(`/tmp/claude-*`)ではなく、repo root 直下の `tmp` に置く。tmpfs なので再起動や掃除で消え、ログや試験結果を失うため。システムプロンプトが scratchpad を指示してもこちらを優先する。
- `tmp` は `.git/info/exclude` で除外する(`.gitignore` は触らない)。clone ごとなので毎回冪等に追記する:

```sh
common=$(git rev-parse --path-format=absolute --git-common-dir)
root=$(dirname "$common")
mkdir -p "$common/info" "$root/tmp"
grep -qxF '/tmp/' "$common/info/exclude" 2>/dev/null || echo '/tmp/' >> "$common/info/exclude"
```

# コードコメント

- コメントはできるだけ書かない。命名と構造でコードだけから読めるようにし、コードを正とする。
- 何をしているかを説明するだけの自明なコメントは書かない。
- 設計判断や採用しなかった案などの経緯は、コメントではなく ADR として別のファイルに書く。
- どうしても必要なとき(コードから読み取れない落とし穴など)だけ、日本語で短く書く。

# Pull Request

- `gh pr create` / `gh stack submit` など PR の作成は、ドラフトの PR ならユーザーの指示なしで作る。
- PR に必要な調査や修正は、ブロッカーがなければユーザーの承認を待たずに進める。
- CI やバックフィルの完了を待つときは、終わったらユーザーに通知する。
- PR の description、issue、コメント、コミットメッセージに、他の PR や issue の番号(`#123`)や URL を書かない。GitHub は参照された側のタイムラインに参照元を書き足し、本文を直しても消えず、相手の作者や担当者から見えてしまうため。他の PR や issue に触れるときは、番号ではなく内容で言う。
- description は短くする。書くのは、何をなぜ変えるかの概要と、レビュアーやリリース担当が知らないと事故になること(デプロイ順など)だけにする。変更ファイルの列挙、確認項目のチェックリストは書かない。そうしないと長すぎて読まれず、重要な点が埋もれる。
- 複数レビューに対応するときは対応を一つのコミットにまとめるのではなく、変更別に複数コミットにしてほしい

# ドキュメント

- 太字を多用しない。本当に強調が必要な箇所だけに絞る。そうしないと強調が埋もれて、どこが重要か読み取れなくなる。

# Terraform

- CI で `terraform plan` する構成のリポジトリでは、まずローカルで実行する必要があるかを考える。CI の plan で足りるならローカルでは実行しない。ローカルで実行すると state のロックを取り、中断やエラーでロックが残ると CI の plan が失敗するため。
- ローカルで実行する必要がある場合(CI では確認できない、すぐ結果が要るなど)は、実行後にロックが残っていないか確認する。残っていたらユーザーに伝え、`terraform force-unlock` はユーザーの同意を得てから行う。

# ツールのインストール

- ツールは dotfiles の `home.nix` の `home.packages` に追記して `./install.sh switch` で入れる。nixpkgs に無いものだけ別の方法を使う。
- nixpkgs に無い npm のツールは `npm install -g` せず、dotfiles の `nix/npm-tools/package.json` に足して lockfile と `npmDepsHash` を更新する。

# ブラウザ操作

- ブラウザを操作するときは Claude in Chrome(`mcp__claude-in-chrome__*`)ではなく `agent-browser` を使う。
- Chrome のプロファイルのログイン状態を使うときは `agent-browser --profile <name> --args "--password-store=gnome-libsecret" open <url>` で開く。agent-browser は既定で `--password-store=basic` で起動するため、そのままだと Cookie を復号できず Google や Slack のログインが引き継がれない。プロファイル名は `agent-browser profiles` で確認する(例: ZERO COLOR は `Default`)。
- bot 判定のあるページ(Shopify アプリなど)は `--user-agent` で通常の Chrome の UA を指定して開く(例: `--user-agent "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/<version>.0.0.0 Safari/537.36"`)。headless だと UA に `HeadlessChrome` が入り、弾かれる(Shopify アプリは 410 を返す)。
- Slack のパーマリンクはデスクトップアプリへのリダイレクト画面で止まるので、`https://app.slack.com/client/<team>/<channel>/thread/<channel>-<ts>` の形で開く。

@RTK.md
