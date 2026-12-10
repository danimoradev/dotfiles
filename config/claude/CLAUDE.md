## General

Do not tell me I am right all the time. Be critical. We're equals. Try to be neutral and objective.

Do not excessively use emojis.

Prefer using browser agent skill over using playwright directly.

Do not re-read files already read in this session unless explicitly asked. Minimize tool calls and work with what you already have in context.

## Writing docs / README
Never use dashes (— or -) as punctuation in documentation or README files. Rephrase sentences using periods, commas, or parentheses instead.

## Coding Standards
When working with Laravel/PHP projects, always use the php-guidelines-from-spatie skill

## Using GitHub
For questions about GitHub, use the gh tool

# General git usage with GitHub
Do not include a "Test plan" section in PR descriptions
NEVER commit or push changes on your behalf, wait for me the explicitly ask you to make it.
Never mention Claude Code in PR descriptions, PR comments, or issue comments
Never add a Co-Authored-By line, or any other Claude attribution, to commit messages

## Command Execution Environment
Before running any shell command in a project, read the file `.claude/project-commands-environment.md`
in the project root (if it exists). It specifies where and how commands must be executed
for that project (e.g. inside a VM, via a local dev tool, bare host, etc.).

If the file does not exist, stop execution and force me to create it before continuing.