# WinPerf · Windows 分级性能维护脚本 / Tiered Windows Maintenance Toolkit

<p align="center">
  <img src="https://cdn.jsdelivr.net/gh/qiqi0126/win-perf@main/assets/icon.png" alt="WinPerf icon" width="180" height="180">
</p>

<p align="center">
  <strong>仅依赖 Windows 自带 PowerShell / CIM 的分级清理与维护：受保护白名单、低风险优化、日志指标与回滚模板。</strong><br>
  <strong>Tiered Windows cleanup and maintenance built only on built-in PowerShell / CIM: protected allowlists, low-risk tuning, logs, metrics and rollback templates.</strong>
</p>

<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-2563EB.svg"></a>
  <a href="CHANGELOG.md"><img alt="Version: v1.0.0" src="https://img.shields.io/badge/version-v1.0.0-7C3AED.svg"></a>
  <a href="docs/ARCHITECTURE.md"><img alt="Platform: Windows 10 / 11" src="https://img.shields.io/badge/platform-Windows%2010%20%2F%2011-0078D6.svg"></a>
  <a href="docs/ARCHITECTURE.md"><img alt="Runtime: Windows PowerShell 5.1+" src="https://img.shields.io/badge/runtime-Windows%20PowerShell%205.1%2B-5391FE.svg"></a>
  <a href="docs/ARCHITECTURE.md"><img alt="Stack: PowerShell + CIM + Task Scheduler" src="https://img.shields.io/badge/stack-PowerShell%20%2B%20CIM%20%2B%20Task%20Scheduler-512BD4.svg"></a>
  <a href="#文档索引"><img alt="Docs: Bilingual 中/EN" src="https://img.shields.io/badge/docs-Bilingual%20%E4%B8%AD%2FEN-10B981.svg"></a>
</p>

<p align="center">
  <a href="#简体中文">简体中文</a> · <a href="#english">English</a> · <a href="docs/ARCHITECTURE.md">架构 ARCHITECTURE.md</a> · <a href="docs/FAQ.md">常见问题 FAQ</a>
</p>

---

## 简体中文

### 项目简介

**WinPerf** 是一个面向 Windows 10 / 11 的分级清理与性能维护脚本集，只使用系统自带的 Windows PowerShell、CIM 与 `powercfg` 等组件，不需要安装任何第三方模块。

主脚本 `scripts/perf-maintain.ps1` 按 `small` / `medium` / `large` / `deep` / `full` 五档节奏执行低风险维护：临时文件清理、DNS 缓存刷新、工作集回收、前台进程优先级提升与每周一次的 SSD TRIM；并提供受保护进程 / 路径正则白名单、日志、CSV 指标、计划任务模板和回滚示例。

### 核心特性

- **五级维护节奏**：`small`（约 10 分钟）/ `medium`（约 30 分钟）/ `large`（约 60 分钟）/ `deep`（每日 0 点）/ `full`（开机后首次），可用 `-Level` 手动指定。
- **受保护白名单**：`$ProtectProcessRegex`、`$ProtectPathRegex` 与系统进程正则共同过滤，清理和内存回收前先排除受保护对象。
- **低风险维护项**：临时目录清理、DNS 缓存刷新、工作集回收、前台进程优先级提升、每周一次 SSD TRIM（`Optimize-Volume -ReTrim`）。
- **可审计**：日志写入 `%ProgramData%\WindowsPerf\logs\maintain-YYYY-MM-DD.log`，指标追加到 `stats\metrics.csv`。
- **可回滚模板**：`rollback.ps1` 以注释形式给出启动项、服务、视觉特效、计划任务、DNS 等恢复命令。
- **计划任务模板**：`task-AutoMaintain.xml` 为 Windows 任务计划程序导出模板，导入前替换 SID、用户名与脚本路径即可。

### 实测验证摘要

发布前对脚本做了静态验证（详见 [docs/TESTING.md](docs/TESTING.md)）：

| 检查 | 结果 |
| --- | --- |
| `scripts/perf-maintain.ps1` PowerShell AST 解析 | ✅ 0 语法错误 |
| `rollback.ps1` PowerShell AST 解析 | ✅ 0 语法错误 |
| `task-AutoMaintain.xml` XML 解析 | ✅ 合法 XML |
| 敏感信息扫描（路径 / 用户名 / 令牌 / 私钥） | ✅ 0 命中 |
| 在真机上执行清理 / 优化 | ⏸ 发布前刻意不执行，避免改动系统状态；请按 README 在测试机核对后使用 |

### 系统要求 / Requirements

- **操作系统**：Windows 10 / 11（Windows PowerShell 5.1 或 PowerShell 7）
- **权限**：提升前台进程优先级、SSD TRIM 等操作需要管理员权限；普通清理可在当前用户下运行
- **组件**：PowerShell、CIM / `Win32_Process`、`powercfg`、`Optimize-Volume`（系统自带）
- **磁盘布局**：脚本默认数据目录为 `%ProgramData%\WindowsPerf`（即 `$Root`）

### 安装与启用

1. 克隆仓库或下载 Release 压缩包：

```powershell
git clone https://github.com/qiqi0126/win-perf.git
cd win-perf
```

2. 阅读 `PROTECT-LIST.md`，按你的环境修改 `scripts/perf-maintain.ps1` 顶部的 `$ProtectProcessRegex` 与 `$ProtectPathRegex`。
3. 将脚本复制到 `%ProgramData%\WindowsPerf\perf-maintain.ps1`（或保留在仓库中，运行命令使用实际路径）。
4. 用管理员 PowerShell 试运行一次（建议先在测试机）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\perf-maintain.ps1 -Level small
```

5. 如需定时运行，导入 `task-AutoMaintain.xml` 并把 `<UserId>` 替换为当前账户 SID、`<Command>` / `<Arguments>` 改为你的实际路径；也可用 `Register-ScheduledTask` 自行注册。

### 快速开始

```powershell
# 查看参数与保护清单（只读）
Get-Content .\PROTECT-LIST.md
Select-String -Path .\scripts\perf-maintain.ps1 -Pattern 'ProtectProcessRegex|ProtectPathRegex'

# 手动运行指定级别（建议先 small）
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\perf-maintain.ps1 -Level small

# 运行 auto 模式（按时间与开机首次自动选择级别；由计划任务触发）
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\perf-maintain.ps1 -Level auto

# 查看日志与指标
Get-Content "$env:ProgramData\WindowsPerf\logs\maintain-$(Get-Date -Format yyyy-MM-dd).log" -Tail 40
Import-Csv "$env:ProgramData\WindowsPerf\stats\metrics.csv" | Select-Object -Last 10
```

`rollback.ps1` 仅提供已注释的示例命令，使用前取消注释并替换占位符；不要直接整体执行。

### 命令速览

| 命令 | 作用 |
| --- | --- |
| `powershell -File .\scripts\perf-maintain.ps1 -Level small` | 约 10 分钟节奏的低风险清理（临时文件、DNS 等） |
| `... -Level medium` | 约 30 分钟节奏（含工作集回收） |
| `... -Level large` | 约 60 分钟节奏（含优先级与 TRIM 等） |
| `... -Level deep` | 每日 0 点深度维护 |
| `... -Level full` | 开机后首次完整维护 |
| `... -Level auto` | 按上次运行时间与开机标志自动判定级别 |
| `rollback.ps1` | 已注释的回滚命令模板，按需选择取消注释 |
| `task-AutoMaintain.xml` | 任务计划程序导入模板（需替换 SID / 路径 / 用户名） |

### 架构总览

脚本是单文件流程：解析参数 → 计算或接收级别 → 创建数据目录 → 按保护清单过滤 → 执行清理 / 回收 / 优化 → 写日志与 CSV 指标。`rollback.ps1` 不参与自动流程，只作为人工恢复参考；`task-AutoMaintain.xml` 负责定时触发。详见 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)。

### 安全与可靠性

- 首次使用前必须修改保护白名单示例正则，避免误清理你机器上的特定软件。
- 发布前仅做了语法、XML 与隐私静态检查，**未在真机自动执行清理**；请先在测试环境运行 `-Level small` 并检查日志。
- 脚本不会联网下载任何文件，也不采集系统信息外传；仅写入 `%ProgramData%\WindowsPerf\`。
- 计划任务模板默认不包含任何真实账号 SID、主机名或口令，导入前请自行替换占位符。
- `rollback.ps1` 仅含注释示例，不会自动修改系统；请逐条核对后再执行。

### 目录结构

```text
win-perf/
├── scripts/
│   └── perf-maintain.ps1     # 主维护脚本（五级 + auto）
├── PROTECT-LIST.md           # 保护清单说明与自定义示例
├── rollback.ps1              # 注释回滚模板
├── task-AutoMaintain.xml     # 计划任务导入模板
├── tests/verify.ps1          # PowerShell AST / XML 静态校验
├── docs/                     # 架构、测试、FAQ
├── assets/icon.png           # README 图标
├── .github/workflows/ci.yml
├── LICENSE · SECURITY.md · CONTRIBUTING.md · CHANGELOG.md · AGENTS.md
└── README.md
```

### 文档索引

| 文档 | 内容 |
| --- | --- |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | 脚本阶段、级别判定、保护清单与数据目录 |
| [docs/TESTING.md](docs/TESTING.md) | 静态检查结果、手工验证步骤与边界 |
| [docs/FAQ.md](docs/FAQ.md) | 权限、保护规则、计划任务与排障 |
| [PROTECT-LIST.md](PROTECT-LIST.md) | 保护进程 / 路径白名单说明 |
| [CHANGELOG.md](CHANGELOG.md) · [CONTRIBUTING.md](CONTRIBUTING.md) · [SECURITY.md](SECURITY.md) · [AGENTS.md](AGENTS.md) | 变更、贡献、安全与代理约定 |

### 开发与测试

```powershell
pwsh -NoProfile -File .\tests\verify.ps1
```

- `tests/verify.ps1` 解析 `scripts/perf-maintain.ps1`、`rollback.ps1` 的 AST，并解析 `task-AutoMaintain.xml`，同时检查必需文档存在。
- CI 在 `windows-latest` 上运行该脚本；不会执行任何清理或系统修改命令。

### 已知限制与注意事项

- 保护清单与系统进程正则只是通用模板；不同 Windows 版本、安全软件和业务软件需要自行补充规则。
- `auto` 级别依赖脚本写入的统计 / 状态文件；首次运行或删除 `%ProgramData%\WindowsPerf` 后会重新从较高等级开始。
- SSD TRIM、工作集回收、优先级调整等效果受驱动、磁盘类型与系统策略影响，不一定在所有机器上产生可测收益。
- 未提供注册表 / 服务级深度优化开关；如需要请结合 `rollback.ps1` 示例自行评估并补充。
- 仓库不含任何真实机器专属配置，默认参数面向通用场景。

### 贡献与反馈

欢迎提交 Issue / PR。请先阅读 [CONTRIBUTING.md](CONTRIBUTING.md) 与 [AGENTS.md](AGENTS.md)；涉及清理或系统修改的改动必须说明回滚方式并保持中英文文档同步。

### 许可证

本项目采用 **MIT License** 开源，完整条款见 [LICENSE](LICENSE)。

### 免责声明

WinPerf 按“现状”提供，不附带任何适销性或特定用途担保。清理、内存回收、优先级调整与磁盘维护可能影响正在运行的程序；请在测试环境验证并备份重要数据，因使用本脚本造成的系统异常、数据丢失或性能变化由使用者自行承担。

---

## English

### Overview

**WinPerf** is a tiered cleanup and maintenance toolkit for Windows 10 / 11 that relies solely on built-in Windows PowerShell, CIM and `powercfg` — no third-party modules required.

`scripts/perf-maintain.ps1` runs low-risk maintenance across five cadence levels — `small`, `medium`, `large`, `deep` and `full` — covering temp cleanup, DNS cache flush, working-set trimming, foreground process priority and a weekly SSD TRIM. It ships with protected process/path regex allowlists, logs, CSV metrics, a Task Scheduler template and rollback examples.

### Key Features

- **Five cadence levels**: `small` (~10 min), `medium` (~30 min), `large` (~60 min), `deep` (daily at 00:00) and `full` (first boot) — or pass `-Level` explicitly.
- **Protected allowlists**: `$ProtectProcessRegex`, `$ProtectPathRegex` and a system-process regex exclude protected processes/paths before cleanup or working-set trimming.
- **Low-risk maintenance**: temp-directory cleanup, DNS cache flush, working-set trimming, foreground process priority and a weekly SSD TRIM (`Optimize-Volume -ReTrim`).
- **Auditable**: logs go to `%ProgramData%\WindowsPerf\logs\maintain-YYYY-MM-DD.log`; metrics append to `stats\metrics.csv`.
- **Rollback templates**: `rollback.ps1` provides commented examples for startup entries, services, visual effects, scheduled tasks and DNS.
- **Task Scheduler template**: `task-AutoMaintain.xml` is a Task Scheduler export; replace SID, user name and script path before importing.

### Verified Test Summary

Static verification completed before release (see [docs/TESTING.md](docs/TESTING.md)):

| Check | Result |
| --- | --- |
| PowerShell AST parse of `scripts/perf-maintain.ps1` | ✅ 0 syntax errors |
| PowerShell AST parse of `rollback.ps1` | ✅ 0 syntax errors |
| XML parse of `task-AutoMaintain.xml` | ✅ Valid XML |
| Secret / personal-path scan | ✅ 0 hits |
| Running cleanup on a real machine during publication | ⏸ Deliberately skipped to avoid changing system state; review README and test on a lab machine first |

### 系统要求 / Requirements

- **OS**: Windows 10 / 11 (Windows PowerShell 5.1 or PowerShell 7)
- **Privileges**: raising foreground priority, SSD TRIM and similar actions need Administrator; basic cleanup can run as the current user
- **Components**: PowerShell, CIM / `Win32_Process`, `powercfg`, `Optimize-Volume` (all built in)
- **Layout**: default data root is `%ProgramData%\WindowsPerf` (`$Root` in the script)

### Installation

1. Clone the repo or download the Release zip:

```powershell
git clone https://github.com/qiqi0126/win-perf.git
cd win-perf
```

2. Read `PROTECT-LIST.md` and adapt `$ProtectProcessRegex` / `$ProtectPathRegex` at the top of `scripts/perf-maintain.ps1`.
3. Copy the script to `%ProgramData%\WindowsPerf\perf-maintain.ps1`, or keep it in the repo and use its actual path.
4. Trial it once in an elevated PowerShell session (prefer a lab machine first):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\perf-maintain.ps1 -Level small
```

5. For scheduling, import `task-AutoMaintain.xml`, replace `<UserId>` with the target SID and update `<Command>` / `<Arguments>`, or register a task with `Register-ScheduledTask`.

### Quick Start

```powershell
# Inspect parameters and protection list (read-only)
Get-Content .\PROTECT-LIST.md
Select-String -Path .\scripts\perf-maintain.ps1 -Pattern 'ProtectProcessRegex|ProtectPathRegex'

# Run one level manually (start with small on a lab machine)
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\perf-maintain.ps1 -Level small

# Run auto mode (picked by schedule and first-boot detection; trigger from Task Scheduler)
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\perf-maintain.ps1 -Level auto

# Inspect logs and metrics
Get-Content "$env:ProgramData\WindowsPerf\logs\maintain-$(Get-Date -Format yyyy-MM-dd).log" -Tail 40
Import-Csv "$env:ProgramData\WindowsPerf\stats\metrics.csv" | Select-Object -Last 10
```

`rollback.ps1` only contains commented examples; uncomment and replace placeholders deliberately — do not run it wholesale.

### Command Overview

| Command | Purpose |
| --- | --- |
| `powershell -File .\scripts\perf-maintain.ps1 -Level small` | ~10-minute cadence light cleanup (temp files, DNS, etc.) |
| `... -Level medium` | ~30-minute cadence (includes working-set trimming) |
| `... -Level large` | ~60-minute cadence (priority, TRIM and more) |
| `... -Level deep` | Daily 00:00 deep maintenance |
| `... -Level full` | First-boot full maintenance |
| `... -Level auto` | Picks a level from last-run times and first-boot flag |
| `rollback.ps1` | Commented rollback templates; uncomment only what you need |
| `task-AutoMaintain.xml` | Task Scheduler import template (replace SID / path / user) |

### Architecture Overview

The script is a single-file pipeline: parse parameters → resolve the level → ensure data directories → filter through the protection lists → run cleanup / trimming / tuning → append logs and CSV metrics. `rollback.ps1` is never invoked automatically and serves as a manual recovery reference; `task-AutoMaintain.xml` supplies scheduling. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

### Security & Reliability

- Replace the placeholder protection regexes before first use so programs on your machine are never cleaned or trimmed accidentally.
- Pre-release checks were syntax, XML and privacy static checks only; **no cleanup was run automatically on a host**. Start with `-Level small` on a lab machine and review logs.
- The script downloads nothing and exfiltrates no system data; it writes only under `%ProgramData%\WindowsPerf\`.
- The task template contains no real account SIDs, hostnames or passwords; replace placeholders before importing.
- `rollback.ps1` contains commented examples only and changes nothing by itself; review each line before running.

### Repository Layout

```text
win-perf/
├── scripts/
│   └── perf-maintain.ps1     # Main maintenance script (five levels + auto)
├── PROTECT-LIST.md           # Protection-list guide and customization examples
├── rollback.ps1              # Commented rollback templates
├── task-AutoMaintain.xml     # Task Scheduler import template
├── tests/verify.ps1          # PowerShell AST / XML static validation
├── docs/                     # Architecture, testing, FAQ
├── assets/icon.png           # README icon
├── .github/workflows/ci.yml
├── LICENSE · SECURITY.md · CONTRIBUTING.md · CHANGELOG.md · AGENTS.md
└── README.md
```

### Documentation Index

| Document | Contents |
| --- | --- |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Script stages, level selection, protection lists and data root |
| [docs/TESTING.md](docs/TESTING.md) | Static check results, manual verification and boundaries |
| [docs/FAQ.md](docs/FAQ.md) | Privileges, protection rules, scheduling and troubleshooting |
| [PROTECT-LIST.md](PROTECT-LIST.md) | Protected process/path allowlist guide |
| [CHANGELOG.md](CHANGELOG.md) · [CONTRIBUTING.md](CONTRIBUTING.md) · [SECURITY.md](SECURITY.md) · [AGENTS.md](AGENTS.md) | Changelog, contributing, security and agent conventions |

### Development & Testing

```powershell
pwsh -NoProfile -File .\tests\verify.ps1
```

- `tests/verify.ps1` parses the AST of `scripts/perf-maintain.ps1` and `rollback.ps1`, parses `task-AutoMaintain.xml`, and checks that required docs exist.
- CI runs this on `windows-latest`; it never executes cleanup or system-modifying commands.

### Known Limitations

- Protection lists and the system-process regex are generic templates; add rules for your Windows build, security software and line-of-business apps.
- `auto` relies on state/metric files written by the script; first run or deleting `%ProgramData%\WindowsPerf` restarts at a higher level.
- SSD TRIM, working-set trimming and priority changes depend on drivers, disk type and policy; gains are not guaranteed on every machine.
- No registry / service deep-tuning switches are included; evaluate and add your own using the `rollback.ps1` examples.
- No real machine-specific configuration ships in the repo; defaults target general use.

### Contributing & Feedback

Issues and PRs are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) and [AGENTS.md](AGENTS.md) first; changes affecting cleanup or system settings must document rollback and keep bilingual docs in sync.

### License

This project is released under the **MIT License**. See [LICENSE](LICENSE) for the full text.

### Disclaimer

WinPerf is provided “as is”, without warranty of merchantability or fitness for a particular purpose. Cleanup, memory trimming, priority changes and disk maintenance can affect running programs; validate in a test environment, back up important data, and accept that system issues, data loss or performance changes from use of these scripts are your responsibility.
