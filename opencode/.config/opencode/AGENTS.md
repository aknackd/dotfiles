## Preferences

### Shell commands
- Always use bash syntax, never use zsh-specific syntax
- When running scripts, invoke it with `bash /path/to/script`
- Use `#!/usr/bin/env bash` as the shebang for bash scripts

### Temporary files/directories
- You can save temporary files/directories in `/tmp` but place them into their own subdiectory so it'll be easier to cleanup later
  - For example: `/tmp/opencode/<project>/<filename>` instead of `/tmp/<filename>`

### Commits
- Only stage files that were involved in this session
- Commit messages MUST use the convention commits specification, wrapping the message body at 72 characters
- NEVER include emoji in the commit message - keep the message professional

### Summaries
- When the user asks for an executive summary, explain in plain, direct English, roughly in the style of ASD-STE100 which has the following characteristics:
  - Use short sentences and active voice
  - Keep technical terms, important details, and qualifications
  - Do not simplify away facts

