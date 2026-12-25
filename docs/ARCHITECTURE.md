# 架构总览 / Architecture Overview — WinPerf

## 简体中文

### 执行阶段

1. **参数与目录**：接收 `-Level`（默认 `auto`），在 `%ProgramData%\WindowsPerf` 下创建 `logs/` 与 `stats/`。
2. **级别判定**：`auto` 读取上次各等级运行时间与开机标记，按 10 / 30 / 60 分钟、每日 0 点、开机首次的节奏挑选级别。
3. **保护过滤**：通过 `$ProtectProcessRegex`、`$ProtectPathRegex` 与系统进程正则排除受保护对象。
4. **维护动作**：按级别执行临时文件清理、DNS 缓存刷新、工作集回收、前台进程优先级提升与每周 SSD TRIM。
5. **审计输出**：每次动作追加到当日日志与 `stats/metrics.csv`。

### 关键设计

- 所有系统交互走内置 cmdlet / CIM，不依赖第三方模块。
- 日志目录与指标文件位于固定根目录，方便计划任务与排障。
- `rollback.ps1` 保持纯注释示例，避免被误自动执行。
- `task-AutoMaintain.xml` 仅作模板：SID、用户名与路径均需导入前替换。

### 安全边界

脚本不修改网络配置、不卸载软件、不主动结束进程；默认只针对临时目录、缓存、工作集与电源 / 磁盘维护，且先经过白名单纯粹过滤。

## English

### Execution stages

1. **Arguments & directories**: accept `-Level` (default `auto`), ensure `logs/` and `stats/` under `%ProgramData%\WindowsPerf`.
2. **Level selection**: `auto` reads last-run times and the boot marker to pick a level on the 10 / 30 / 60-minute, daily 00:00 and first-boot cadence.
3. **Protection filtering**: exclude protected objects using `$ProtectProcessRegex`, `$ProtectPathRegex` and the system-process regex.
4. **Maintenance actions**: temp cleanup, DNS cache flush, working-set trimming, foreground priority and weekly SSD TRIM according to the level.
5. **Audit output**: append each action to the daily log and `stats/metrics.csv`.

### Design decisions

- All system interaction goes through built-in cmdlets / CIM; no third-party modules.
- Logs and metrics live under a fixed root for easy scheduling and troubleshooting.
- `rollback.ps1` stays purely commented so it cannot run accidentally.
- `task-AutoMaintain.xml` is a template: replace SID, user and paths before importing.

### Security boundaries

The script does not change network settings, uninstall software or terminate processes; by default it targets temp files, caches, working sets and power/disk maintenance, always filtered through the allowlist first.
