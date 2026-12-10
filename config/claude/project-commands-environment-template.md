# Command Execution Environment

## Project type

<!-- Pick ONE -->
- [ ] Laravel
- [ ] WordPress
- [ ] Other: ___________

## Versions

| Component  | Version |
|------------|---------|
| PHP        |         |
| Laravel    |         | <!-- remove if not Laravel -->
| WordPress  |         | <!-- remove if not WordPress -->
| Node       |         | <!-- e.g. 20.11.0 — managed via fnm -->
| npm        |         | <!-- usually comes with Node, but specify if pinned -->

> If a `.nvmrc` or `.node-version` file is present in the project root, Node version is managed there.
> Run `fnm use` with no arguments before any `npm` or `node` command.

---

## Repository
 
**GitHub repository:** <!-- owner/repo -->
**Remote URL:**  <!-- update this -->
 
---

## How to run commands in this project

### Laravel Herd

> Laravel projects only.

Commands run directly on the host. Herd manages PHP and the local server.

- PHP binary: managed by Herd (check active version with `herd php --version`)
- Run everything from the project root on the host
- Use `herd open` to launch in browser if needed

**npm commands** run directly on the host as well. Before any `npm` or `node` command, activate the correct Node version:

```bash
fnm use   # uses .nvmrc or .node-version if present
# or
fnm use 20.11.0   # specify version explicitly if no .nvmrc and no .node-version
```
