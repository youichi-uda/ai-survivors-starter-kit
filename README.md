# AI Survivors Starter Kit — for Godot MCP Pro

[English](#english) | [日本語](#日本語)

![Gameplay](docs/screenshot-gameplay.png)

## English

A free, MIT-licensed survivors-like ("bullet heaven") starter for **Godot 4.6+**, made to be
grown by an AI assistant. Pure GDScript, every shape drawn in code, no image or audio files.

What makes it different from a normal template:

- **AGENTS.md / CLAUDE.md** — a project map, rules and verification steps your assistant reads
  first, so it does not have to rediscover the project every session.
- **Content is data** — weapons, enemies, waves and level-up cards are `.tres` files found by
  folder. "Add an enemy" means "add a file", not "edit five scripts".
- **Inspectable** — stable node names (`World/Player/Weapons/pop_shot`, `HUD/LevelUpPanel/...`),
  groups, and one `GameState` autoload with every run value exported, so Godot MCP Pro's
  `get_game_scene_tree`, `get_autoload` and `click_button_by_text` see everything.
- **Regression tests** — 13 headless tests (data checks and real game flow with a fixed seed)
  that run in a few seconds: `run_headless_script("res://tests/run_tests.gd")`.
- **Balance report** — `tools/balance_report.gd` plays a full 5-minute run on autopilot and
  prints level, kills and enemy count every 30 s.
- **NEXT_PROMPTS.md** — 15 ready-made requests (new enemy, boss, damage numbers, title screen,
  saves, evolutions ...) with how to check each one.

### Requirements

- Godot 4.6 or newer (standard build). Tested on 4.6.2.
- Godot MCP Pro (sold separately) for the editor tools. The game and the tests also run without it.

### Run

1. Project Manager → Import → `project.godot`. Press F5.
2. WASD / arrow keys to move. Weapons fire on their own. On level-up press 1 / 2 / 3 or click
   a card. R restarts after game over.

### Use with Godot MCP Pro

1. Copy the `addons/godot_mcp` folder from your Godot MCP Pro download into this project and
   enable the plugin (Project Settings → Plugins).
2. Open the project in Claude Code (or your MCP client) and try a prompt from NEXT_PROMPTS.md.

### Tests

```
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
```

### License

MIT (see LICENSE). Use it in free or commercial games, change it, share it.

### How AI was used

This kit was written with an AI assistant (Claude, by Anthropic) through Claude Code and
Godot MCP Pro, and reviewed and tested by the author. The code, scenes, data files and
documentation are AI-assisted; there are no AI-generated images or sounds (the game draws
simple shapes in code). Screenshots in `docs/` are real captures of the running game.

### Godot MCP Pro

The kit runs without it. Godot MCP Pro is a paid MCP server (one-time purchase) that lets
Claude Code, Cursor, Cline and other MCP clients drive the Godot editor and the running game:
https://godot-mcp.abyo.net/

## 日本語

AI に育ててもらう前提で作った、Godot 4.6 以降用のサバイバーズ系（弾幕よけ・自動攻撃）スターターキットです。無料・MIT ライセンスです。GDScript だけで書かれていて、絵はすべてコードで描いています。画像・音声ファイルはありません。

普通のテンプレートとの違い:

- **AGENTS.md / CLAUDE.md**: プロジェクトの地図・守ること・確かめ方を書いた、AI が最初に読む文書。会話のたびにプロジェクトを調べ直さずに済みます。
- **中身はデータ**: 武器・敵・出現表・レベルアップのカードは `.tres` ファイルで、フォルダに置くだけで読み込まれます。「敵を足して」は「ファイルを 1 つ足して」で終わります。
- **見て確かめやすい**: ノード名が固定（`World/Player/Weapons/pop_shot` など）で、遊びの状態はすべて `GameState` に集めてあります。Godot MCP Pro の `get_game_scene_tree`・`get_autoload`・`click_button_by_text` から全部見えます。
- **回帰テスト**: ヘッドレスのテスト 13 本（データの点検と、固定シードでの実際の流れ）が数秒で回ります。
- **バランス計測**: `tools/balance_report.gd` が 5 分間を自動で遊び、30 秒ごとにレベル・撃破数・敵の数を出します。
- **NEXT_PROMPTS.md**: 次に AI に頼むことの例 15 本（新しい敵、ボス、ダメージ表示、タイトル画面、セーブ、武器の進化など）と、それぞれの確かめ方。

必要なもの: Godot 4.6 以降（4.6.2 で確認）。エディタを AI から操作するには Godot MCP Pro（別売）。ゲームとテストは Godot MCP Pro なしでも動きます。

操作: WASD / 矢印キーで移動。武器は自動で撃ちます。レベルアップ時は 1 / 2 / 3 キーかクリックでカードを選び、ゲームオーバー後は R で再挑戦。

ライセンス: MIT（LICENSE を参照）。無料・商用のゲームに使えます。改変・再配布も自由です。

AI の使い方: このキットは、作者が AI アシスタント（Anthropic の Claude）を Claude Code と Godot MCP Pro から使って作り、作者が確認・テストしました。コード・シーン・データ・文書は AI の手を借りています。画像や音声を AI で生成したものはありません（絵はコードで描く単純な図形です）。`docs/` の画面写真は、実際に動かしたゲームの画面です。
