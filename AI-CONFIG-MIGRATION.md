# AI Configuration Migration

This checklist tracks the migration of user-owned configuration from
`~/.copilot` to the local OpenCode configuration under `~/.config/opencode`.
It is intentionally incremental: complete and validate one item before moving
to the next.

The public chezmoi repository manages portable OpenCode baseline defaults and
the install policy for repository-backed skills. `npx skills` owns those
installed skill contents. The remaining OpenCode tree stays local until a
stable private repository model is chosen.

## End State

When the migration is complete:

- `~/.config/opencode` contains the active OpenCode configuration.
- `~/.copilot` contains only Copilot runtime-generated data, if Copilot still
  needs to run.
- No credentials, tokens, session databases, logs, caches, or machine-specific
  paths are copied into OpenCode configuration repositories.
- Each migrated capability has been tested in OpenCode after restarting it.
- The original Copilot source is retained until its OpenCode replacement is
  verified, then removed only by an explicit cleanup step.

## Migration Rules

- Do not copy `~/.copilot` wholesale.
- Treat `config.json` as managed Copilot state, not user configuration, unless
  an individual field is explicitly selected for migration.
- Treat `settings.json` as mixed content: migrate selected preferences and
  allowlists, but do not copy plugin installation state or Copilot-specific
  settings blindly.
- Convert Copilot tools and terminology to OpenCode equivalents instead of
  preserving unsupported names such as `ask_user`.
- Validate OpenCode configuration against `https://opencode.ai/config.json`.
- Restart OpenCode after changing config, agents, commands, skills, or plugins.
- Keep the source item until the replacement has been tested in a real session.
- Treat each user-facing capability as a bundle, not as a file conversion:
  evaluate its skill, agent, and command together.
- Do not create an agent or command automatically when the capability does not
  need one; record the decision explicitly.
- Keep tightly coupled skills, agents, commands, prompts, and plugins together
  under the same private OpenCode tree until a private repository is created.

## Capability Bundle Model

Each migration unit must answer these questions before it is marked complete:

| Component | Responsibility | Required decision |
|---|---|---|
| Skill | Domain knowledge, procedure, templates, and reference material | Keep, split, merge, or omit |
| Agent | Role, model, tools, permissions, and safety boundary | Reuse an existing agent or create a dedicated one |
| Command | Explicit user-facing entrypoint and arguments | Create, map to an existing command, or omit |
| Prompt | Shared behavior used by more than one agent | Inline, extract to `{file:...}`, or omit |
| Plugin/MCP | External runtime capability | Keep, replace, or explicitly defer |

The skill should describe *how to perform the capability*. The agent should
define *who performs it and what it may access*. The command should define
*how the user starts it*. A skill never grants permissions by itself.

For each bundle, document the intended files before implementing them:

```text
~/.config/opencode/
├── agents/<capability>.md
├── commands/<capability>.md
├── skills/<capability>/SKILL.md
└── prompts/<capability>.md       # only when shared or large
```

Use the smallest useful bundle. A standalone skill may have no agent or
command; a workflow that writes files should normally have a dedicated agent
with path-specific `edit` and `external_directory` permissions, plus a command
that invokes that agent.

## Per-Bundle Completion Gate

Do not move or remove the Copilot source until the bundle has passed all
applicable checks:

1. Define the skill/agent/command/prompt ownership decisions.
2. Transform the source into valid OpenCode file formats and names.
3. Validate frontmatter and `opencode.json` against the current schema.
4. Verify the agent's edit, Bash, external-directory, and skill permissions.
5. Invoke the command with safe test input.
6. Confirm the expected skill is loaded and the correct agent is used.
7. Test both a read-only path and an explicitly approved write path when the
   capability writes files.
8. Restart OpenCode and repeat the smoke test after config-time changes.
9. Only then mark the bundle complete and remove its Copilot source.

## Checklist

The detailed sections retain their original source-item numbers for traceability.
The actual execution order is:

1. Migrate `git-commits` as a skill-only capability bundle. **Complete.**
2. Finish implementing `grammatik-ovning` as a capability bundle. **Implemented; smoke test pending.**
3. Implement `italienska-ord` as a capability bundle. **Implemented; smoke test pending.**
4. Implement `recept` as a capability bundle. **Implemented; smoke test pending.**
5. Restart OpenCode and smoke-test `grammatik-ovning`, `italienska-ord`, and
   `recept` together.
6. Remove the migrated Copilot skill sources and mark the three Italian
   capability bundles complete after the smoke tests pass.
7. Migrate the global Copilot instruction as a global OpenCode instruction.
   **Implemented; source cleanup deferred.**
8. Migrate the Obsidian skills plugin with `npx skills` and decide whether it
   needs an Obsidian-specific agent or command.
9. Leave Copilot settings unmigrated, as decided.
10. Review Copilot permission approvals and transform only deliberate policies.
11. Confirm MCP remains unnecessary.
12. Remove remaining migrated configuration-bearing Copilot files after the removal
   gate passes; leave runtime data until Copilot is retired.

Complete the implementation items before the shared restart/smoke-test pass.
Do not remove any Copilot source until its corresponding capability has passed
the per-bundle completion gate.

### 1. Inventory And Baseline

Status: `complete`

Record the current `~/.copilot` tree and separate user-owned material from
runtime data. Do not edit or delete anything during the inventory step.

### 2. Obsidian Skills Plugin

Status: `planned`

Source:

```text
~/.copilot/installed-plugins/obsidian-skills/obsidian/
```

Target: OpenCode global skills under:

```text
~/.config/opencode/skills/
```

Preferred migration:

```sh
npx skills add git@github.com:kepano/obsidian-skills.git \
  --global \
  --agent opencode \
  --yes
```

This replaces the Copilot marketplace installation with the upstream
skills-compatible package. Treat the upstream package as a skill bundle and
decide separately whether Obsidian operations need a dedicated OpenCode agent
and command. Verify that the expected Obsidian skills appear in OpenCode, then
remove only the Copilot plugin installation metadata and files after confirming
no other tool uses them.

### 3. `grammatik-ovning` Capability Bundle

Status: `implemented: smoke test pending`

Target:

```text
~/.config/opencode/skills/grammatik-ovning/SKILL.md
```

Transformation required:

- Replace Copilot `ask_user` references with OpenCode `question` behavior.
- Use the existing Obsidian skill/CLI conventions rather than assuming a
  Copilot-specific vault tool.
- Preserve the Swedish instructions, Italian B1/B2 scope, exercise mix, and
  result-tracking format.
- Check whether the referenced Obsidian result and grammar paths exist before
  testing the skill.

Bundle design to decide before implementation:

- **Skill**: grammar exercise rules and Italian/Swedish teaching content.
- **Agent**: likely dedicated interactive tutor with no Bash, no edit, and only
  the minimum Obsidian read/write access needed for result tracking.
- **Command**: likely `/grammatik-ovning` to start a session and optionally
  accept a grammar concept.
- **Prompt**: extract only if the tutor behavior is shared by another language
  learning capability.

Validation: load the skill in OpenCode and run a short exercise session without
writing results, then test one complete session with explicit user approval.

Implementation complete for the initial bundle: the skill, restricted agent,
and `/grammatik-ovning` command are installed under `~/.config/opencode`.
The original Copilot skill remains until a real OpenCode smoke test succeeds.

### 4. `italienska-ord` Capability Bundle

Status: `implemented: smoke test pending`

Target:

```text
~/.config/opencode/skills/italienska-ord/SKILL.md
```

Transformation required:

- Preserve the vocabulary templates, classification rules, frontmatter rules,
  and duplicate checks.
- Replace Copilot/ambiguous `obsidian create` instructions with the supported
  Obsidian CLI and OpenCode file-operation workflow.
- Keep the vault path and personal note conventions local to this private
  configuration; do not place them in the public dotfiles repository.
- Verify that all referenced template paths exist in the vault.

Bundle design to decide before implementation:

- **Skill**: vocabulary classification, templates, linguistic rules, and note
  format.
- **Agent**: likely dedicated vocabulary agent with read access for duplicate
  checks and narrowly scoped write access to the vocabulary folders.
- **Command**: likely `/italienska-ord` to create or explain a word explicitly.
- **Prompt**: extract only if vocabulary and grammar agents share a common
  Italian-teaching style.

Validation: process one noun, one regular verb, and one irregular verb in a
test or explicitly approved location; verify the generated Markdown.

Implementation complete for the initial bundle: the skill, restricted agent,
and `/italienska-ord` command are installed under `~/.config/opencode`. The
original Copilot skill remains until the combined smoke test succeeds.

### 5. `recept` Capability Bundle

Status: `implemented: smoke test pending`

Target:

```text
~/.config/opencode/skills/recept/SKILL.md
```

Transformation required:

- Preserve the Swedish translation, metric conversion, image handling, inbox
  workflow, duplicate detection, and tagging rules.
- Replace `web_fetch` terminology with OpenCode `webfetch` or the appropriate
  current tool behavior.
- Audit the reference to `källor.md`; it is referenced by the skill but is not
  currently present beside the source `SKILL.md` and must be recovered or the
  instruction removed.
- Verify that recipe image writes and inbox edits require explicit approval.

Bundle design to decide before implementation:

- **Skill**: recipe parsing, translation, conversion, tagging, and inbox
  workflow.
- **Agent**: likely dedicated recipe agent with web access and narrowly scoped
  vault write access; Bash should remain denied unless image tooling requires
  it.
- **Command**: likely `/recept` for a URL, image, or inbox-processing mode.
- **Prompt**: extract source parsing or translation guidance only if reused by
  another food workflow.

Validation: process a non-sensitive test recipe URL without modifying the
vault, then process one explicitly approved inbox item.

Implementation complete for the initial bundle: the skill, `källor.md`,
restricted agent, and `/recept` command are installed under
`~/.config/opencode`. The original Copilot skill remains until the combined
smoke test succeeds.

### 6. `git-commits` Capability Bundle

Status: `complete: skill only`

Target:

```text
~/.config/opencode/skills/git-commits/SKILL.md
```

Transformation required:

- Preserve Conventional Commit rules and the no-co-author-trailer rule.
- Reconcile the skill with OpenCode's own commit workflow and the repository's
  existing commit policy.
- Decide whether this should remain a skill, become a shared agent instruction,
  or be paired with a dedicated commit command.

Bundle design to decide before implementation:

- **Skill**: Conventional Commit rules and repository commit hygiene.
- **Agent**: likely not needed if the normal build agent can load the skill;
  create a reviewer/commit agent only if commit permissions need isolation.
- **Command**: optional `/commit` command if a repeatable staged-diff review and
  message workflow is desired.
- **Prompt**: likely unnecessary unless multiple agents share commit behavior.

Decision: start with the skill only. Keep its name and content independent of
any future agent or command so a dedicated commit agent or `/commit` command
can be added later without redesigning the skill.

Implementation complete: the skill is installed at
`~/.config/opencode/skills/git-commits/SKILL.md`, OpenCode discovers it, the
obsolete `~/.copilot/skills` path was removed from OpenCode configuration, and
the Copilot source skill was removed after validation.

Validation: ask OpenCode for a commit message without committing, then test a
real commit only after reviewing the staged file list.

### 7. Global Copilot Instructions

Status: `implemented: source cleanup deferred`

Source:

```text
~/.copilot/copilot-instructions.md
```

Target options:

- An OpenCode global instruction file referenced by `instructions` in
  `~/.config/opencode/opencode.jsonc`.
- Shared text in a private agent prompt if the rules should apply only to a
  specific agent.

Transformation required:

- Preserve the pushback-on-bad-ideas behavior.
- Decide whether the rule should apply to every OpenCode agent or only a
  primary build agent.
- Keep the instruction separate from permissions; prose cannot enforce file
  or shell boundaries.

This item is a shared prompt/instruction migration, not a skill migration.
Decide whether it belongs in global `instructions` or in the prompts of the
specific agents that should push back on risky requests.

Proposed OpenCode instruction:

```markdown
# Decision Quality

When a request appears technically unsafe, destructive, redundant, or likely
to create future maintenance problems:

1. Explain the concern clearly and briefly.
2. Suggest a safer or simpler alternative.
3. Ask whether the user still wants to proceed.

If the user confirms after hearing the concern, proceed without repeating the
objection. This instruction does not replace tool permissions or safety rules.
```

Placement choices:

- **Global `instructions`**: applies to every OpenCode agent, including future
  specialized agents. Best for a universal interaction principle.
- **Build-agent prompt**: applies to normal implementation work but not
  necessarily to focused agents such as tutors or reviewers.
- **Shared prompt file**: lets selected agents opt in while keeping the text in
  one place.
- **Do not migrate**: retain the behavior only in Copilot.

Decision: migrate this as a global OpenCode instruction. Implement it as a
small instruction file referenced by the global OpenCode configuration so it
applies consistently to all current and future agents. Keep permissions and
path restrictions in agent configuration; the instruction only governs
decision-quality behavior.

Implementation complete: the instruction is installed at
`~/.config/opencode/instructions/decision-quality.md` and referenced by the
local OpenCode configuration. The original Copilot instruction remains until
the deferred combined smoke-test and cleanup pass.

### 8. Copilot Settings Preferences

Status: `decided: do not migrate`

Source:

```text
~/.copilot/settings.json
```

Candidate migrations considered:

- `theme`: map only if the OpenCode TUI theme model is compatible.
- `model`: convert to a valid OpenCode `provider/model` identifier after
  checking `opencode models`.
- `effortLevel` and `contextTier`: investigate provider-specific OpenCode
  equivalents; do not copy them as unknown fields.
- `allowedUrls`: convert deliberately to `webfetch` permission patterns if
  still needed; this is not a direct settings-file copy.

Decision: do not migrate any Copilot settings from this file. Handle Obsidian
and other plugin/skill migrations as separate capability decisions. Keep
OpenCode's existing configuration and defaults unchanged for now.

### 9. Copilot Permission Approvals

Status: `planned`

Source:

```text
~/.copilot/permissions-config.json
```

This is approval history, not a direct configuration format. Transform it into
explicit OpenCode agent permissions only when the intended policy is clear:

- `~/.config/doom`: decide whether the approval belongs to a Doom-specific
  agent or remains interactive.
- `workspace/italienska`: decide whether write access belongs to the Italian
  skills/agent workflow.
- `$HOME` memory approval: do not grant broad home-directory write access by
  default.

Use path-specific `edit` and `external_directory` rules, and restrict Bash
separately. Never translate approval history into a broad `permission: allow`.

### 10. MCP Configuration

Status: `not-needed`

The current `~/.copilot/mcp-config.json` contains an empty server map. Do not
create an OpenCode MCP section from it. Future MCP servers should be added one
at a time after reviewing command, environment, network, and permission needs.

### 11. Copilot Runtime And Installation Data

Status: `do-not-migrate`

Keep these out of OpenCode configuration:

- `command-history-state.json`
- `config.json` managed trust, login, experiment, and plugin state
- `logs/`
- `pkg/`
- `restart/`
- `session-state/`
- `session-store.db*`
- `ide/` runtime data

These are runtime state or Copilot installation data. If Copilot is retired,
remove them only after confirming the application is no longer needed and
preserving any required account or project data separately.

## Removal Gate

Do not remove user-owned files from `~/.copilot` until all of the following are
true:

1. The corresponding OpenCode replacement exists in the correct location.
2. The replacement has passed its targeted validation.
3. The replacement has been used successfully in an actual OpenCode session.
4. Any personal paths, credentials, and vault writes have been reviewed.
5. The source item is no longer needed by GitHub Copilot or another tool.

The final cleanup should remove configuration-bearing Copilot files first,
then leave only runtime-generated data until Copilot itself is retired.
