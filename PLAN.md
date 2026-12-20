# PLAN.md — 多智能体试点：cad_script.lsp 改进

## 目标
把写死的建筑轮廓脚本（20x10x5m）改成可输入尺寸的实用工具，并补齐文档。
试点目的：验证 Codex 规划/终审 + WorkBuddy/DSH 执行 + Muse 监工巡检的分工流程。

## 角色分工
- Codex（强模型，省额度）：只做规划确认与最终审查，不写执行代码。
- WorkBuddy / DSH（便宜模型）：在 Orca 里各领一个子任务，在各自 worktree/分支上干活，成果开 PR。
- Muse（监工）：每 10 分钟巡检本仓库 PR 与提交，对照本 PLAN 做第一轮审查；不合格在 PR 留言打回，合格汇总通知阿chui，再请 Codex 终审。
- 阿chui：下指令、验收、决定是否合并。

## 子任务（可并行）
### T1 参数化尺寸（执行：WorkBuddy，分支 ai-team/t1-params）
- BUILDING-OUTLINE 运行时提示输入长、宽、高（默认值 20/10/5，回车用默认）。
- 输入校验：非正数时提示并退出，不画错图。
- 标注与文字随输入尺寸变化。
验收：AutoCAD 中运行，输入 30/15/6 画出对应轮廓与标注；直接回车画 20x10x5。

### T2 健壮性（执行：DSH，分支 ai-team/t2-robust）
- 保存并恢复被改动的系统变量（CLAYER、DIMTXT、DIMASZ、DIMEXO、DIMEXE），含出错/取消时恢复（*error* 处理）。
- 命令结束关闭 command echo 噪音（CMDECHO），结束后恢复。
验收：运行前后系统变量一致；中途按 Esc 不留残留设置。

### T3 文档（执行：WorkBuddy 或 DSH，分支 ai-team/t3-docs）
- README.md 写清：用途、加载方法、命令、参数说明、示例。
验收：新人照 README 能独立加载运行。

## 流程规则
1. 每个子任务一个分支一个 PR，PR 标题注明任务号，如 [T1] 参数化尺寸。
2. PR 描述写清改了什么、如何自测。
3. Muse 第一轮审查通过后，阿chui 让 Codex 做终审；终审通过由阿chui 决定合并。
4. 不直接改 main；不改与任务无关的文件。
