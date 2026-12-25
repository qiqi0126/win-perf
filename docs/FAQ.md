# 常见问题 / FAQ — WinPerf

## 简体中文

### Q：可以直接双击运行吗？

不建议。脚本没有交互确认界面，请先在管理员 PowerShell 中查看 `PROTECT-LIST.md`、修改保护正则，并在测试机用 `-Level small` 试运行。

### Q：为什么脚本没有保护我的软件？

顶部的 `$ProtectProcessRegex` 与 `$ProtectPathRegex` 是示例占位符，必须替换为你自己的进程名 / 路径规则；系统进程默认已单独排除。

### Q：`auto` 级别是怎么选的？

脚本根据上次运行时间与开机标记按 10 / 30 / 60 分钟、每日 0 点、开机首次五档节奏选择；传入 `-Level` 可强制指定。

### Q：为什么日志目录写不进去？

默认根目录是 `%ProgramData%\WindowsPerf`，提升前台优先级、TRIM 等动作需要管理员权限。可修改脚本中的 `$Root`，但请确保运行账户有写权限。

### Q：计划任务导入失败怎么办？

把 `task-AutoMaintain.xml` 里的 `<UserId>` 替换为当前账户 SID、`<Command>` / `<Arguments>` 改成实际路径，并在导入后手动运行一次确认日志输出。

### Q：如何撤销做过的事情？

脚本本身的自动动作范围有限；其他手动优化请参考 `rollback.ps1` 的注释示例，逐条替换占位符并确认后再执行。

## English

### Q: Can I double-click the script?

Not recommended. It has no interactive confirmation UI. Read `PROTECT-LIST.md`, edit the protection regexes, and trial `-Level small` on a lab machine in an elevated PowerShell first.

### Q: Why isn't my software protected?

The top `$ProtectProcessRegex` and `$ProtectPathRegex` are placeholder examples — replace them with your own process/path rules. System processes are already excluded separately.

### Q: How does `auto` choose a level?

It uses last-run times and the boot marker across the 10 / 30 / 60-minute, daily 00:00 and first-boot cadence; pass `-Level` to force a specific one.

### Q: Why can't it write logs?

The default root is `%ProgramData%\WindowsPerf`, and priority/TRIM actions need Administrator. You may change `$Root`, but ensure the account has write permission.

### Q: Task Scheduler import fails.

Replace `<UserId>` in `task-AutoMaintain.xml` with the current account SID and `<Command>` / `<Arguments>` with actual paths, then run the task manually once and check the log.

### Q: How do I undo changes?

Automated actions are limited; for other manual tuning use the commented examples in `rollback.ps1`, replace placeholders one by one and confirm before running.
