---
paths:
  - **/README.md
---

<!-- Generated from rules; do not edit directly. -->
<!-- Advisory scope: apply when the change touches **/README.md. -->

# README requirements

- Use one `#` title and a short overview.
- Use numbered setup steps and state prerequisites when relevant.
- Add a language identifier to every fenced code block.
- Prefer Mermaid when a small diagram explains a structure or flow better than prose.
- State or link the project license.

## Repository root README

Every repository uses the same layout, written in Japanese. When one drifts from it, fix it in the same change.

1. Icon: `docs/images/icon.png`, 256 x 256 with rounded corners, shown at `width="96"`.
2. `#` title.
3. One bold sentence that says what it is.
4. Badges from shields.io in `flat-square` style, in this order: platform, language, license. Use static badges, and omit the license badge when there is no license.
5. Screen: `docs/images/screen.png`, 1600 x 1000 on a plain `#222226` background, with alt text. Use sample data only.
6. Sections in this order, leaving out the ones that do not apply: 機能, 動作要件, インストール, 使い方, 価格, プライバシー, 既知の制約, 開発, ドキュメント, ライセンス.

- Keep the README to what a first-time reader needs. Move long explanations to `docs/` and link them from the table in ドキュメント.
- Do not describe unreleased or unbuilt features as available.
- Leave out reassurance, restatements, and explanations of what is already visible. Keep warnings about data loss and irreversible actions.

```md
<img src="docs/images/icon.png" width="96" alt="">

# Name

**One sentence.**

![platform: macOS 14+](https://img.shields.io/badge/platform-macOS%2014%2B-222226?style=flat-square&logo=apple&logoColor=white)
![language: Swift](https://img.shields.io/badge/language-Swift-F05138?style=flat-square&logo=swift&logoColor=white)
![license: MIT](https://img.shields.io/badge/license-MIT-555555?style=flat-square)

![What the screen shows](docs/images/screen.png)

## 機能
```
