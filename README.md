# Orbit Probe · iPhone 13 原生侧载实验

独立 Godot 4.7.2 标准版 GDScript 样例。用 Godot 打开 game/project.godot。横屏点卡切换颜色和 A/B 面，轨道动画为 24 张 PNG、每秒 12 帧。数字是约 0.4 秒内的平均 FPS 和帧间隔，不是 GPU 耗时。frames.gd 用于重生成素材。完成导入后可用 Godot 可执行文件加 --headless --path game --script ../test.gd --quit-after 150 运行回环测试，以 PASS 和无错误为准。

## 云端

在 [Actions](https://github.com/xdd44894-hub/GodotIOSProbe/actions/workflows/ios.yml) 手动 Run workflow，选择 main。只在公开库运行，使用标准 macos-15，不使用大型 runner 或缓存，产物保留一天，到期可重新构建。不要转为私有库后移除条件。参考 [GitHub 计费](https://docs.github.com/en/billing/concepts/product-billing/github-actions)。

build.sh 校验官方包摘要，安装 ios.zip，导出 Xcode 工程。XXXXXXXXXX 只是导出器的非空 Team ID 占位符。Xcode 关闭签名，针对 iphoneos 构建 Release。工作流在解压后的 IPA 检查 Mach-O 架构、平台和执行权限，并用 verify.py 查 plist、PCK 和签名残留。只在检查通过后提供 Orbit-unsigned。失败时查 build-log 和 Actions 步骤。参见 [Godot iOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html)。

## Windows → iPhone 13

1. 下载 Orbit-unsigned，解开外层 ZIP，保留 Orbit.ipa。用 Get-FileHash .\Orbit.ipa -Algorithm SHA256 与日志末尾对照。
2. Windows 10/11 x64 安装 Apple Devices 或 iTunes 和 [iPASide](https://ipaside.com/)。用数据线连接，解锁手机，信任本机，先确认 Apple 软件能识别设备。记录 iOS、iPASide 版本，确认系统不低于构建日志 MinimumOSVersion。
3. iPASide 是第三方工具。自行确认信任后仅在本机完成免费 Apple 账号登录和双重认证。不要将密码、验证码、配对记录、证书或描述文件传给他人、仓库或 CI。选择 iPhone 13，拖入 IPA，直接点 Sideload，记录 Prepare、Sign、Install 各步结果。不要使用容器或越狱选项。
4. 按系统提示在设置 → 通用 → VPN 与设备管理中信任对应开发者。如要求开发者模式，在设置 → 隐私与安全 → 开发者模式开启并按提示重启确认。仅信任自己的签名。免费个人团队描述文件有效期有限，按 7 天安排重新签名安装，参考 [Apple](https://developer.apple.com/support/compare-memberships/)。
5. 从主屏冷启动，拔线再启动。左右横屏分别确认刘海和底部指示条没有挡住按钮，连点十次核对计数和动画，记录 FPS、ms。安装完成但闪退仍算失败。
6. 在可信局域网内，电脑用 ipconfig 找 Wi-Fi IPv4，将下面的地址改为该地址，在 PowerShell 启动一次性监听。仅在可信专用网络允许对应入站访问，不做公网端口映射。手机连同一网络，在界面输入电脑 IPv4，点 CONNECT 并允许本地网络权限，首次弹窗超时可重试。手机显示 TCP connected 且电脑打印对端才算通过。仅验证握手，不传业务数据。

~~~powershell
$ip = [Net.IPAddress]::Parse('192.168.1.20')
$listener = [Net.Sockets.TcpListener]::new($ip,8765)
try {
    $listener.Start()
    $pending = $listener.AcceptTcpClientAsync()
    if ($pending.Wait(60000)) {
        $client = $pending.Result
        $client.Client.RemoteEndPoint
        $client.Dispose()
    } else { 'Timed out' }
} finally { $listener.Stop() }
~~~

如果 Prepare 拒绝未签名包，保留脱敏错误。Sign 失败检查账号、设备资格和免费限额。Install 失败检查最低系统、描述文件和已有同标识应用。启动失败记录崩溃日志。局域网失败检查本地网络授权、防火墙和 AP 隔离。结构通过不能证明工具能重签，也不能证明真机能运行。

记录构建编号、SHA256、系统和工具版本、签名结果、安装结果、冷启动、旋转、触控、动画、帧率和 TCP 结果。仅实际安装并运行才可判定链路打通。
