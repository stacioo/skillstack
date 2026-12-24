# skillstack

My personal Claude Code skills: opinionated workflows for how I work.
Skills that prove useful for the team get promoted to the shared team repo.

## Layout

```
skills/
  _template/SKILL.md     # copy this to start a new skill (not installed)
  <skill-name>/
    SKILL.md             # required: frontmatter name + description
    references/          # optional: docs loaded on demand
    scripts/             # optional: helper scripts
scripts/install.sh       # symlink skills into ~/.claude/skills
```

## Install

```bash
scripts/install.sh            # link every skill into ~/.claude/skills
scripts/install.sh --uninstall
```

Links are live, so edits in this repo apply immediately. The script never
overwrites an existing skill of the same name; it prints `SKIP` instead.

## New skill

```bash
cp -r skills/_template skills/<skill-name>
# edit name/description in SKILL.md, then:
scripts/install.sh
```
