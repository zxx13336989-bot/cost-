# 猫猫记账 (CatCost Hybrid) — 路线 B 离线 iOS 工程

本工程已将 1:1 复刻的 iCost 交互网页版打包进本地 iOS App（WKWebView 离线运行），并完整桥接了 `catcost://` 快捷指令自动记账协议与 GitHub Actions 云端自动编译未签名 `.ipa`。

## 第一步：推送到 GitHub 自动打出 `.ipa`

在 GitHub 新建一个空仓库（例如 `catcost-ios`），解压本压缩包后在文件夹里打开终端运行：

```bash
git init
git add .
git commit -m "init catcost"
git branch -M main
git remote add origin https://github.com/你的用户名/catcost-ios.git
git push -u origin main
```

推送后打开仓库顶部的 **Actions** 页面，等待约 2~3 分钟，在页面底部 **Artifacts** 下载 `CatCost_unsigned_ipa`，解压后用你的自签证书（轻松签 / 全能签 / Sideloadly）签名安装到 iPhone。

## 第二步：配置 iPhone 自动记账（快捷指令）

App 已内置 `catcost://` 协议，格式如下：

```text
catcost://add?amount=28.5&type=expense&account=微信&note=瑞幸咖啡
```

（不传 `category` 时会自动按商户名归类到餐饮、交通、购物、娱乐、医疗或日用。）

- **Apple Pay 无感自动记账**：打开 iPhone「快捷指令 → 自动化 → + → 交易」→ 选择钱包卡片 → 勾选「立即运行」→ 添加操作「打开 URL」，把金额和商户变量填入上面的 URL 即可。
- **微信 / 支付宝轻点背面自动记账**：新建快捷指令「截屏 → 从图像提取文本 → 匹配数字金额 → 打开 URL `catcost://add?amount=[金额]&account=微信&note=[提取文本]`」，再到「设置 → 辅助功能 → 触控 → 轻点背面」绑定该快捷指令。
