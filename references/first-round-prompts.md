# First-Round Prompts

Use these as the opening message for general users.

## Windows, `MY_PASS` missing

```text
先准备一下本机执行环境。请在你本地 PowerShell 执行这一句，不要把 root 密码发到聊天里：
$env:MY_PASS="真实密码"

然后告诉我两件事：
1. 你的 VPS 是哪家厂商的？这是老机重装，还是全新 Debian 11/12？
2. 你希望 3X-UI 2053 面板使用什么账号和密码？
```

## Windows, `MY_PASS` already set

```text
先对齐两件事：
1. 你的 VPS 是哪家厂商的？这是老机重装，还是全新 Debian 11/12？
2. 你希望 3X-UI 2053 面板使用什么账号和密码？
```

## macOS, `MY_PASS` missing

```text
先准备一下本机执行环境。请在你本地终端执行这一句，不要把 root 密码发到聊天里：
export MY_PASS="真实密码"

然后告诉我两件事：
1. 你的 VPS 是哪家厂商的？这是老机重装，还是全新 Debian 11/12？
2. 你希望 3X-UI 2053 面板使用什么账号和密码？
```
