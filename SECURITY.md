# Security Policy · 安全策略

## 支持范围 / Supported versions

| 版本 / Version | 支持 / Supported |
| --- | --- |
| 1.0.0（最新 / latest） | ✅ |
| 更早版本 / Older versions | ❌ |

## 安全模型 / Security model

WinPerf 只使用系统自带 PowerShell / CIM 组件，不联网、不下载额外二进制、不采集或上传机器信息；运行数据仅写入 `%ProgramData%\WindowsPerf\`。清理与内存回收前会先经过可编辑的保护进程 / 路径正则白名单过滤。发布前只执行 AST / XML / 隐私静态检查，未在真机自动运行，使用者应先核对脚本与保护清单。

WinPerf uses only built-in PowerShell / CIM components, makes no network requests, downloads no extra binaries, and neither collects nor uploads machine data; runtime files stay under `%ProgramData%\WindowsPerf\`. Editable protected-process/path regex allowlists filter targets before cleanup or trimming. Pre-release checks were AST / XML / privacy static checks only; scripts were not auto-run on a host, and users should review them and the protection list first.

## 报告漏洞 / Reporting a vulnerability

请使用 GitHub 的私密漏洞报告渠道（Security → Report a vulnerability），不要为安全问题开公开 Issue，也不要在 Issue 中粘贴真实凭据、主机地址、个人路径或私有数据。

Please use GitHub private vulnerability reporting (Security → Report a vulnerability). Do not open a public issue for security problems and never paste real credentials, host addresses, personal paths or private data into an issue.

请尽量包含：受影响版本、复现步骤、影响范围、最小化脱敏后的证据，以及你希望的修复方向。

Include the affected version, reproduction steps, impact, minimized redacted evidence and any suggested fix.

## 不在范围内的内容 / Out of scope

- 需要已失陷的本机、管理员权限或恶意第三方组件才能触发的场景 / Scenarios that require an already-compromised machine, admin access or malicious third-party components
- 社会工程、物理访问或第三方软件自身漏洞 / Social engineering, physical access or vulnerabilities in third-party software
- 未按 README 提示配置或未备份导致的误操作 / Misuse caused by ignoring README guidance or skipping backups
