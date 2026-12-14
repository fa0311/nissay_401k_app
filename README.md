<div align="center">
  <img src="assets/branding/app_icon_foreground.png" alt="NISSAY 401k App Icon" width="120" />

# NISSAY 401k

ニッセイの企業型確定拠出年金情報を、スマートフォンから見やすく確認するためのアプリです。

[![Flutter](https://img.shields.io/badge/Flutter-App-02569B?logo=flutter&logoColor=white)](#)
[![Android](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)](#)
[![Status](https://img.shields.io/badge/Status-Active-0A7EA4)](#)

</div>

---

## ✨ Overview

**NISSAY 401k** は、企業型確定拠出年金の情報を  
**シンプルに・見やすく・すぐ確認できる** ことを目指したモバイルアプリです。

ログイン後は、資産状況の確認、内訳のチェック、推移の把握、  
さらに必要に応じて Web 画面の利用まで、ひとつのアプリ内でスムーズに行えます。

---

## 📱 Screenshots

<table>
  <tr>
    <td align="center">
      <img src="./docs/screenshots/dashboard1.png" alt="ダッシュボード" width="220" />
    </td>
    <td align="center">
      <img src="./docs/screenshots/dashboard2.png" alt="ダッシュボード" width="220" />
    </td>
  </tr>
</table>

---

## 🌟 Features

- **🔐 かんたんログイン**
- **📊 資産状況をひと目で確認**
- **🧾 保有商品の内訳をチェック**
- **📈 資産推移をふりかえる**
- **👤 アカウント情報を確認**
- **🔄 セッション更新・ログアウト**
- **🌐 Web画面もそのまま利用**
- **⚡ 前回のデータをすぐ表示** — 起動直後や通信できないときも、最後に取得した内容を表示 (端末内に暗号化して保存)
- **💬 わかりやすいエラー表示** — 通信エラー・ログイン失敗・サイトの仕様変更を区別して案内

---

## 🛠 Development

ツールのバージョンは [mise](https://mise.jdx.dev/) で管理しています。

```sh
mise install
flutter pub get
dart run build_runner build -d
(cd packages/nissay_client && dart run build_runner build -d)
flutter run --dart-define=USE_MOCK=true   # ログインせずにモックデータで起動
```

```sh
flutter analyze
flutter test
(cd packages/nissay_client && dart test)
```

---

## 🚀 Release

push するたびに GitHub Actions がテスト → 署名付き APK のビルドを行い、APK を成果物 (Artifacts) に残します。
`pubspec.yaml` の `version` を上げて `main` に push すると、その APK を GitHub Release に公開します
(同じバージョンの Release が既にあれば公開はしません)。

> [!IMPORTANT]
> 0.0.5 までは毎回違う debug 鍵で署名されていたため、0.0.6 以降へは上書き更新できません。
> 一度アンインストールしてから入れ直してください。0.0.6 以降どうしは上書き更新できます。

### 署名鍵

毎回同じ鍵で署名しないと、インストール済みのアプリへ上書き更新できません。
鍵は [sops](https://github.com/getsops/sops) で暗号化してリポジトリに入れてあります。

| ファイル | 内容 |
| --- | --- |
| `secrets.enc.yaml` | `keystore_base64` (キーストアを base64 にしたもの) / `keystore_password` / `key_alias` / `key_password` |
| `keys-ci-age.txt.gpg` | CI 用 age 秘密鍵をメンテナの PGP 鍵で暗号化したもの |
| `.sops.yaml` | 復号できる鍵: CI 用 age 鍵 + メンテナの PGP 鍵 `EAB5AF5AA7ED7A16C4027B5283A8A5E74872A8AA` |

GitHub Actions は Repository secret `SOPS_AGE_KEY` (CI 用 age 秘密鍵) で復号します。

手元でリリースビルドする場合は、鍵を取り出して `android/` に置きます (どちらも `.gitignore` 済み)。無ければ debug 鍵で署名されます。

```sh
sops decrypt --extract '["keystore_base64"]' secrets.enc.yaml | base64 --decode > android/release.jks
cat > android/key.properties <<EOF
storeFile=release.jks
storePassword=$(sops decrypt --extract '["keystore_password"]' secrets.enc.yaml)
keyAlias=$(sops decrypt --extract '["key_alias"]' secrets.enc.yaml)
keyPassword=$(sops decrypt --extract '["key_password"]' secrets.enc.yaml)
EOF
flutter build apk --release
```

CI 用の鍵を作り直すとき:

```sh
age-keygen -o ci-age.txt
sed -i "s/age1[0-9a-z]*/$(grep -o 'age1[0-9a-z]*' ci-age.txt)/" .sops.yaml
sops updatekeys secrets.enc.yaml
gpg -e -r EAB5AF5AA7ED7A16C4027B5283A8A5E74872A8AA -o keys-ci-age.txt.gpg ci-age.txt
gh secret set SOPS_AGE_KEY < ci-age.txt
```
