# Delivery Flow

Use this handoff sequence after the remote bootstrap finishes:

1. Capture the remote stdout or log output.
2. Find a line that begins with `SUCCESS_URL=`.
3. Extract only the `vless://...` portion.
4. Print the exact `vless://` link by itself in a fenced code block so it can be imported directly into Clash Verge Rev on Windows or macOS.
5. Immediately after the link, print the full contents of `references/1024proxy-merge-template.yaml`.
6. Then print this exact reminder sentence:

`未来如需无脑接入住宅 IP，直接在软件的“扩展配置 (Merge)”中贴入此积木代码即可，无需再次动用 Token 登录服务器后台。`

Do not fabricate output. If `SUCCESS_URL=` is missing, stop and troubleshoot.
