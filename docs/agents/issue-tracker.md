# Issue tracker: GitHub

Issues and specs for this repo live as GitHub issues. Use the `gh` CLI for all operations.

## Conventions

- **Create an issue**: `gh issue create --title "..." --body "..."`. Use a heredoc for multi-line bodies.
- **Read an issue**: `gh issue view <number> --json number,title,body,labels,comments`.
- **List issues**: `gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'` with appropriate `--label` and `--state` filters.
- **Make an issue a sub-issue of a parent**: `gh issue create --parent <parent> ...`, or `gh issue edit <parent> --add-sub-issue <child>` afterwards (`gh` 2.94+). Older `gh`: `gh api --method POST repos/<owner>/<repo>/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>` (database id, as in **Blocking** below). Without sub-issues, put `Part of #<parent>` at the top of the child body.
- **Comment on an issue**: `gh issue comment <number> --body "..."`
- **Apply / remove labels**: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`
- **Close**: `gh issue close <number> --comment "..."`

Infer the repo from `git remote -v`; `gh` does this automatically when run inside a clone.

## Pull requests as a triage surface

**PRs as a request surface: no.** _(Set to `yes` if this repo treats external PRs as feature requests; `/triage` reads this flag.)_

When set to `yes`, PRs run through the same labels and states as issues, using the `gh pr` equivalents:

- **Read a PR**: `gh pr view <number> --comments` and `gh pr diff <number>` for the diff.
- **List external PRs for triage**: `gh api --paginate 'repos/{owner}/{repo}/pulls?state=open' --jq '.[] | select(.author_association | IN("OWNER","MEMBER","COLLABORATOR") | not) | {number, title, author: .user.login, author_association, labels: [.labels[].name]}'`.
- **Comment / label / close**: `gh pr comment`, `gh pr edit --add-label`/`--remove-label`, `gh pr close`.

GitHub shares one number space across issues and PRs, so a bare `#42` may be either: resolve with `gh pr view 42` and fall back to `gh issue view 42`.

## When a skill says "publish to the issue tracker"

Create a GitHub issue.

## When a skill says "fetch the relevant ticket"

Read it as in **Read an issue** above.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with **child** issues as tickets.

- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body. `gh issue create --label wayfinder:map`.
- **Child ticket**: an issue linked to the map as a GitHub sub-issue (see **Make an issue a sub-issue of a parent**). Where sub-issues aren't enabled, add the child to a task list in the map body and put `Part of #<map>` at the top of the child body. Labels: `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: GitHub's **native issue dependencies**, the canonical, UI-visible representation. Add an edge with `gh api --method POST repos/<owner>/<repo>/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`, where `<blocker-db-id>` is the blocker's numeric **database id** (`gh api repos/<owner>/<repo>/issues/<n> --jq .id`, _not_ the `#number` or `node_id`). GitHub reports `issue_dependencies_summary.blocked_by` (open blockers only, the live gate). Where dependencies aren't available, fall back to a `Blocked by: #<n>, #<n>` line at the top of the child body. A ticket is unblocked when every blocker is closed.
- **Frontier query**: list the map's open children (`gh issue list --state open`, scoped to the map's sub-issues / task list), drop any with an open blocker (`issue_dependencies_summary.blocked_by > 0`, or an open issue in the `Blocked by` line) or an assignee; first in map order wins.
- **Claim**: `gh issue edit <n> --add-assignee @me`, the session's first write.
- **Resolve**: `gh issue comment <n> --body "<answer>"`, then `gh issue close <n>`, then append a context pointer (gist + link) to the map's Decisions-so-far.

## Epics and sub-issues

The MVP is planned as five **epics**, one per milestone (mốc), in this order:

1. Lõi cảm giác trên Android
2. Chế độ và màn hình
3. Kiếm tiền
4. Phát hành Android
5. iOS

- An epic is one issue labelled `epic`. Its tickets are GitHub **sub-issues** of it (see **Make an issue a sub-issue of a parent** above).
- Each epic ends with one `ready-for-human` sub-issue named "Ký duyệt mốc N". The first sub-issues of the next epic are blocked by it, using native issue dependencies (see **Blocking** above).
- Tasks only a person can do (trademark search, store accounts, privacy policy page, picking sounds) are `ready-for-human` sub-issues of the epic they belong to. They carry no blocker unless they truly depend on code.
- Sub-issues refer to physics and layout values by parameter name, never by a hard-coded number, so they survive a retune.

## Issue template

Write every issue in Vietnamese, using the vocabulary of `GLOSSARY.md`. A sub-issue has exactly these sections, in this order:

```md
## Vấn đề

Điều gì đang thiếu hoặc sai, nhìn từ phía người chơi hoặc người phát triển.

## Hướng giải quyết

Cách làm đã chọn. Không ghi đường dẫn file hay đoạn code dễ lỗi thời.

## Tiêu chí hoàn thành

- [ ] Một tiêu chí kiểm được.
- [ ] (kiểm trên máy thật) Một tiêu chí chỉ kiểm được trên điện thoại.

## Gợi ý model và effort

Model: Sonnet 5.5 · Effort: Medium. Một dòng lý do.

## Bị chặn bởi

#12, #15 — hoặc "Không".
```

An epic uses the same template without "Gợi ý model và effort", and adds a "Sub-issue" section that lists its children by name.

An issue is closed when every box under "Tiêu chí hoàn thành" is ticked. Criteria marked "(kiểm trên máy thật)" are ticked by the person who ran the build on a real phone.

## Suggesting a model and an effort

Every sub-issue an agent can do names one model and one effort. It is a suggestion; whoever runs the ticket may change it.

| Kind of work | Model | Effort |
| --- | --- | --- |
| Mechanical: config, `.gitignore`, strings, `.arb` files | Haiku 5.5 | Low |
| Well-specified feature: a pure function with its tests, a screen, storage | Sonnet 5.5 | Medium |
| Feature that joins several parts and can fail at the joins: in-app purchase, ads and consent, app lifecycle | Opus 5.5 | High |
| Physics and feel, or an API not yet checked against its docs: the two-rim ring body, the pulse, the tuning panel | Fable 5.2 | High or Extra |
| `ready-for-human` | none | none |

Efforts, lowest to highest: Low, Medium, High, Extra (`xhigh` in Claude Code), Max. Do not suggest Max by default.
