# M575 Toggle 发布指南

本项目通过 ZIP 分发 macOS 通用应用，支持 Apple 芯片和 Intel。源码托管、Developer ID 签名、Apple 公证和 GitHub Release 是独立步骤。脚本不会操作 Git 远程仓库，也不会创建或发布 GitHub Release。Apple 公证通过仅表示自动检查通过，不能替代实机测试。[Apple 公证要求](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution)

## 本地检查与持续集成

请在项目根目录运行。第一条命令只检查工具和版本，不读取凭据，也不构建或提交。

```sh
./scripts/release.sh
./test.sh
ARCHS='arm64 x86_64' OUTPUT_DIR="$PWD/build" ./build.sh
app='build/M575 Toggle.app'
lipo -archs "$app/Contents/MacOS/M575Toggle" | grep -Eq '^(arm64 x86_64|x86_64 arm64)$'
codesign --verify --all-architectures --deep --strict "$app"
```

本地构建使用临时签名，便于自测。GitHub Actions 在推送、拉取请求和手动触发时使用 [macOS 托管环境](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) 编译和验证两个架构，运行无需实物鼠标的测试。工作流只申请仓库读取权限，[固定 checkout 的提交版本](https://docs.github.com/en/actions/reference/security/secure-use)，不留存 Git 凭据，不配置签名材料，不上传构建产物。

公开源码前检查待提交文件、提交历史、作者身份和图片授权，确认许可条款。不要上传证书私钥、签名配置、用户日志、罗技数据库、含个人目录的截图或原厂素材。`.gitignore` 无法移除已经跟踪或提交的文件。公开应用包也会公开签名证书中的开发者姓名或组织名称和团队标识。

## 生成签名候选

1. 在可信的 Mac 上选择可用的开发工具，确认 `./scripts/release.sh` 通过。检查 `Info.plist` 里的产品标识、版本和构建号。复核待签名源码及脚本，使用与计划发布版本一致的源文件。
2. 使用 Apple Developer Program 团队的 **Developer ID Application** 证书及匹配私钥。可在“钥匙串访问”中查看证书。将完整证书名称或 40 位 SHA-1 指纹填入当前终端会话的环境变量 `DEVELOPER_ID_APPLICATION`。指纹只用于选择本机身份，ZIP 的完整性校验采用 SHA-256。[Apple 分发签名](https://developer.apple.com/documentation/xcode/creating-distribution-signed-code-for-the-mac) · [证书类型和签名要求](https://developer.apple.com/documentation/technotes/tn3127-inside-code-signing-requirements/)
3. 需要正式签名时，手动运行以下命令。这一步会调用本机私钥并向 Apple 请求安全时间戳。脚本会先测试和重新构建，再启用 Hardened Runtime、检查签名身份、时间戳、调试权限和两个架构。一旦失败，先检查输出，已有同版本候选目录时脚本会拒绝覆盖。

```sh
./scripts/release.sh --sign
```

3.2.1 版候选为 `build/DeveloperID-3.2.1/M575 Toggle.app`。它尚未公证。不要将此目录下的文件作为下载包。版本号来自 `Info.plist`，下文使用 3.2.1 举例。

## 手动向 Apple 提交

为 `NOTARY_PROFILE` 选择本机钥匙串里已配置的 `notarytool` 凭据名称。若尚未配置，先设置该变量，再单独运行 `xcrun notarytool store-credentials "$NOTARY_PROFILE"`，按工具提示交互输入。此操作会向 Apple 验证凭据并保存到本机钥匙串。请勿在仓库、参数或 CI 日志里写入密码和 API 私钥。

在保留 `DEVELOPER_ID_APPLICATION` 和 `NOTARY_PROFILE` 的同一终端会话中，只有明确决定向 Apple 发送候选应用时才执行下面这条命令。

```sh
./scripts/release.sh --notarize
```

脚本通过 `notarytool` 发送应用 ZIP 并等待结果。Apple 返回 `Accepted` 后，脚本下载公证日志，将票据附加到应用副本，重新压成 ZIP，再解压验证。ZIP 本身不能附加票据。即使公证通过，也要查看 `build/DeveloperID-3.2.1/notary-log-*.json` 中的警告。[Apple 命令行公证与票据流程](https://developer.apple.com/documentation/security/customizing-the-notarization-workflow) · [常见错误](https://developer.apple.com/documentation/security/resolving-common-notarization-issues)

若请求超时或网络中断，请先查看候选目录内的 `notary-submission.json`。如未记录提交编号，可手动查询 `xcrun notarytool history --keychain-profile "$NOTARY_PROFILE"`。核对提交时间和编号，将本次提交的 UUID 存入 `SUBMISSION_ID`。以下命令会查询 Apple 的现有提交，不会再次上传应用。被拒绝时请检查日志，修复后重新构建并签名。

```sh
xcrun notarytool log "$SUBMISSION_ID" --keychain-profile "$NOTARY_PROFILE"
./scripts/release.sh --finish "$SUBMISSION_ID"
```

## 交付前验证

脚本在重新解压的应用上检查签名及 `stapler validate`，并用 `syspolicy_check distribution` 评估分发条件，旧系统通过 `spctl` 验证。所有检查通过后，`dist/` 中才会生成下列两个文件。

- `M575-Toggle-3.2.1-macOS-universal.zip`
- `M575-Toggle-3.2.1-macOS-universal.zip.sha256`

```sh
(cd dist && shasum -a 256 -c M575-Toggle-3.2.1-macOS-universal.zip.sha256)
```

在一台干净的 Mac 上按真实下载与安装流程验证 Gatekeeper、首次授权、前键、后键及滚轮中键分配、两档保存和重启后的切换，尽可能分别覆盖两种架构。不要移除隔离属性或关闭 Gatekeeper。请使用最终的 ZIP 做测试。[Apple 分发打包与测试](https://developer.apple.com/documentation/xcode/packaging-mac-software-for-distribution) · [Developer ID 分发验证](https://developer.apple.com/documentation/technotes/tn3161-inside-code-signing-certificates)

确认实测结果后，参照[更新说明](CHANGELOG.md)，手动为对应源码提交创建 GitHub Release 草稿，核对版本标签、支持机型、连接方式、权限说明、安装步骤和已知限制。只附上通过验证的 ZIP 和 SHA-256 文件。发布前再次核对仓库可见性和下载内容。[GitHub Release 操作指南](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository)

## 第一次把源码放到 GitHub

在 GitHub 创建空仓库时先选择可见性。公开前先决定使用哪种[源码许可](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository)，并确认 Git 提交使用的显示名称和邮箱。项目不包含默认许可证。若需要隐藏个人邮箱，可以使用 [GitHub 提供的 noreply 地址](https://docs.github.com/en/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address)。

本地目录已按单独仓库整理。第一次提交前，在项目根目录查看下列检查结果，特别留意文件名和可能包含的个人信息。

```sh
git status --short
git diff --cached --stat
git diff --cached --check
git remote -v
```

确认文件范围、许可、作者和目标仓库后，再提交并推送到自己的仓库。首次推送会触发自动测试，工作流不会把应用提交给 Apple。无需把分发证书或公证凭据交给 GitHub。
