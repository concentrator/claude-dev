# R088-T007 report

## Answers
- Item 1: by name, no: `dev-probe`, saved to `~/.claude/workflows/` mid-session, was not found (the registry listed only `deep-research`); a session started after the file exists is untested.
- Item 1: `args`, yes: run by its script path, the script received `{"probe": "x"}` verbatim.
- Item 1: `agentType`, yes: a `dev-docs-verifier` seat ran with its definition's tools (Read, Bash, plus StructuredOutput) and model (opus), and an added `model: 'sonnet'` ran it on Sonnet with the same tools.
- Item 1: continuing, no: after the run returned, ListAgents listed neither seat, SendMessage to its label found no agent, and SendMessage to its raw agent id found no transcript to resume; the branch halts here.
