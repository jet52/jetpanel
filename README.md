# jetpanel v1.1.0

Multi-perspective legal analysis panel for close questions of statutory or constitutional interpretation. A [Claude Code](https://docs.anthropic.com/en/docs/claude-code) skill.

## Not an Official Court Product

jetpanel is an independent, open-source project published by an individual in a
personal capacity as legal-educational software, consistent with Rule 3.1 of the
North Dakota Code of Judicial Conduct. It is not authorized, endorsed, or
maintained by the North Dakota Supreme Court or the state court system, and is
being developed without court staff, equipment, or resources. Its output is
machine-generated analysis illustrating how different interpretive methodologies
reason about a question; the panelists are AI approximations of named approaches,
not the actual views of the scholars or judges referenced, of the Court, or of any
justice. It is neither a prediction of how any case will be decided nor legal advice.

**About the panelist names.** Each panelist is labeled with the scholars or
judges most identified with the interpretive approach it models. The label names
a school of thought, not a person. No panelist reproduces, approximates, or
predicts the views of the individual named; none of those individuals is
affiliated with this project, has been consulted about it, or endorses it. The
characterizations in the roster describe tendencies of each *methodology*, not
traits of anyone named.

**What this is not.** It is a research tool that reasons from methodologies, in
the way a treatise or a set of competing briefs does. It is not consultation
with an expert, and using it is not obtaining anyone's advice.

## What It Does

Deploys a panel of five (optionally six) subagents, each representing a distinct jurisprudential methodology, to analyze the same interpretive question in parallel. The current roster reflects one set of interpretive approaches -- feel free to add panelists representing other interpretive approaches you want in the mix.

| Panelist | Methodology | Model |
|----------|-------------|-------|
| MANNING | Statutory Formalist / Textualist | John F. Manning |
| BARNETT-SOLUM-THOMAS | Originalist | Barnett + Solum + Thomas (blended) |
| VERMEULE | Common Good Constitutionalist / Natural Law | Adrian Vermeule |
| STRAUSS | Common Law Constitutionalist | David Strauss |
| POSNER-BREYER | Pragmatist / Purposivist | Posner + Breyer (blended) |
| PAULSEN | Constitutional Supremacist / Formalist | Michael Stokes Paulsen (bullpen -- constitutional cases only) |

Subagents do not see each other's analyses. Disagreement is the point. The orchestrator synthesizes convergence and divergence across methodologies.

## Installation

```bash
python3 install.py
```

This copies the skill to `~/.claude/skills/jetpanel/`.

## Usage

### Standalone -- Direct Question

Provide a specific legal question plus relevant authority:

> `/jetpanel` -- Is N.D.C.C. section 14-09-06.2(1)(j) a "best interests" factor or an independent ground for modification? The parties dispute whether the statute's plain text limits judicial discretion. Here are the competing readings and the key cases...

### Standalone -- Bench Memo Input

Point the panel at an existing bench memo:

> `/jetpanel` -- Analyze the close interpretive questions in 20990001_memo.md

The panel reads the memo, identifies close interpretive questions from the issue sections, and runs panel analysis on each.

### Integrated with jetmemo

When both jetpanel and [jetmemo](https://github.com/jet52/jetmemo-skill) are installed, jetmemo can optionally invoke the panel during bench memo generation. This happens automatically when:

1. `recommend_mode` is enabled (user says "with recommendation")
2. The legal framing identifies a close interpretive question

The panel produces a condensed analysis section that is inserted into the bench memo after the relevant issue's analysis.

## Output

### Standalone

Full panel analysis document (`{question}_panel.md`) with:
- Each panelist's complete analysis labeled by methodology
- Key authorities cited by each panelist, tagged by source (provided, or external with the source or URL)
- Synthesis mapping convergence, divergence, domain weighting, and backward-reasoning flags

### Integration (bench memo)

Condensed section inserted into the memo showing the panel split, each school's position in 1-3 sentences, and the strongest arguments each way.

## Sources of Authority

The skill keeps no local reference data and writes no cache. It reads authority online:

| Authority | Source |
|-----------|--------|
| North Dakota opinions, N.D.C.C., N.D.A.C., court rules, N.D. Constitution | [ndlaw MCP server](https://ndlaw.org) (public endpoint `https://ndlaw.org/mcp`, no credentials) |
| Federal and out-of-state cases | CourtListener MCP when connected; otherwise the opinion's URL |
| Everything else | Web lookups |

Without the ndlaw MCP server, the skill falls back to web lookups for North Dakota authority.

## Token Budget

~85-170K tokens per panel run, depending on the complexity of the question and amount of authority. Runs in subagent contexts, so standalone usage does not compete with other skills for the main context window.

## Requirements

- Claude Code
- ndlaw MCP server (recommended, for North Dakota authority)
- CourtListener MCP (optional, for federal and out-of-state cases)

## License

MIT

## Contributing

On a fresh clone, activate the local pre-push sensitive-content check:

```bash
git config --local core.hooksPath .githooks
```

It scans commits being pushed for likely ND court dockets, confidential-case
captions, and committed binaries. Bypass once with `git push --no-verify`.
