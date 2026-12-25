# Changelog · 更新日志

## 1.0.0 — 2026-12-25

### 中文

- 首次公开发布 **WinPerf Windows 分级性能维护脚本（WinPerf）**。
- 提供五级维护脚本 `scripts/perf-maintain.ps1`、`PROTECT-LIST.md` 保护清单说明、注释回滚模板 `rollback.ps1`、计划任务模板 `task-AutoMaintain.xml` 与 AST / XML 校验脚本。
- 全部源码、文档、测试与脚本均已完成脱敏与隐私复查：不包含真实账号、密钥、服务器地址、个人路径或私有数据。
- 发布前验证记录见 [docs/TESTING.md](docs/TESTING.md)。

### English

- Initial public release of **WinPerf**.
- Adds the five-level maintenance script `scripts/perf-maintain.ps1`, the `PROTECT-LIST.md` allowlist guide, commented `rollback.ps1` templates, the `task-AutoMaintain.xml` template and AST / XML verification.
- All source code, documentation, tests and scripts were sanitized and privacy-reviewed: no real accounts, keys, server addresses, personal paths or private data are included.
- See [docs/TESTING.md](docs/TESTING.md) for pre-release verification records.
