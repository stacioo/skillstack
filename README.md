# skillstack

My personal Claude Code skills: opinionated workflows for how I work.
Skills that prove useful for the team get promoted to the shared team repo.

## Layout

```
skills/
  <skill-name>/
    SKILL.md             # required: frontmatter name + description
    references/          # optional: docs loaded on demand
    scripts/             # optional: helper scripts
templates/skill/SKILL.md # copy this to start a new skill (never installed)
scripts/install.sh       # dev install: symlink skills into ~/.claude/skills
```

Everything under `skills/` is published; keep drafts and templates elsewhere.

## Install with npx skills

Uses the [skills CLI](https://github.com/vercel-labs/skills). Installs what is
pushed to GitHub, not your local checkout.

```bash
npx skills add stacioo/skillstack -g -a claude-code -y                     # all skills
npx skills add stacioo/skillstack -g -a claude-code -y --skill picture-it  # one skill
npx skills add stacioo/skillstack --list                                   # preview only
npx skills check   # look for upstream changes
npx skills update  # pull them in
```

## Install for development

On the machine where you write skills, link them instead so edits apply
immediately:

```bash
scripts/install.sh            # link every skill into ~/.claude/skills
scripts/install.sh --uninstall
```

The script never overwrites an existing skill of the same name; it prints
`SKIP` instead. Use one method per machine: run `scripts/install.sh
--uninstall` before switching to `npx skills`.

## New skill

```bash
cp -r templates/skill skills/<skill-name>
# edit name/description in SKILL.md, then:
scripts/install.sh
```
