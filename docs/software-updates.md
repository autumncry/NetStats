# 发布 NetStats 应用内更新

从首个带 Sparkle 的版本起，用户可以在 **设置 → 关于 → 检查更新** 查看新版并下载。自动检查默认关闭。用户也可以开启“自动检查更新”，再选择“自动下载更新，并在退出时安装”。两个选项由 Sparkle 存入用户偏好，并跨应用重启生效。只开启自动检查时，新版本由用户确认安装。

首次升级到支持应用内更新的版本需手动下载安装。应用从 GitHub 的固定 HTTPS 地址读取签名清单。每次发布后，维护者需要在 GitHub 下载验证成功后再更新清单。

## 密钥

NetStats 的 Sparkle EdDSA 私钥保存在发布者 Mac 的钥匙串，账户名为 `NetStats`。应用的 `Resources/Info.plist` 内只嵌入公钥，要求签名清单并在解压前验证下载包。发布者应按 [Sparkle 官方密钥说明](https://sparkle-project.org/documentation/#3-generate-an-eddsa-key) 安全备份、迁移同一密钥。私钥不得放进仓库、构建日志或发行附件。其他开发者构建及验证签名不需要发布者私钥。

## 生成候选更新

1. 递增 `CFBundleVersion`，核对应用版本、`npm/package.json` 的 `version` 和 `githubReleaseTag`、以及对应的发布说明。构建号须大于上一正式更新。
2. 设置 `NETSTATS_CODESIGN_IDENTITY` 为正式 Developer ID Application 证书名称，使用 `NETSTATS_UNIVERSAL=1 NETSTATS_BUILD_DIR="$PWD/build/candidate" scripts/package_app.sh release` 构建通用版。通过 Apple 公证并装订票据。使用 Xcode 导出时，以公证通过后导出的应用为准。
3. 将 `NETSTATS_BUILD_DIR` 指向包含最终公证版 `NetStats.app` 的目录。两个脚本使用相同的环境变量。以下示例将产物写入独立目录。

   ```sh
   export NETSTATS_BUILD_DIR="$PWD/build/developer-id-v2.02/notarized"
   export NETSTATS_DIST_DIR="$PWD/dist/v2.02"
   scripts/package_zip.sh
   scripts/make_appcast.sh
   ```

   产物包括 `NetStats-<应用版本>.zip`、同名 SHA-256 文件及 `appcast.xml`。脚本解压并验证双架构、签名和公证票据，随后通过钥匙串读取 NetStats 密钥，对清单和安装包签名，再用应用内公钥校验。重新打包后请重新生成清单。
4. 发布正式 Git 标签、ZIP 和 SHA-256 附件。确认 GitHub Release 下载的 ZIP 与候选文件逐字节一致，再将 **已验证的** `$NETSTATS_DIST_DIR/appcast.xml` 原样提交至默认分支的 [updates/appcast.xml](https://raw.githubusercontent.com/autumncry/netstats/main/updates/appcast.xml)。

5. 以旧构建在“关于”页检查更新，核对版本说明、确认下载和重启后的版本。已经公开的更新附件请保留原始字节。

要独立验证已发布的清单及下载包，使用 `swift scripts/verify_appcast.swift Resources/Info.plist appcast.xml vTAG NetStats-VERSION.zip`。仅验证初始空频道时，省略最后两个参数。关于上游行为可参阅 [Sparkle 更新发布文档](https://sparkle-project.org/documentation/publishing/) 和 [自动更新配置](https://sparkle-project.org/documentation/customization/)。
