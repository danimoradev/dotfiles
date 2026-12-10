# Command Execution Environment

## Project type

<!-- Pick ONE -->
- [ ] Laravel (PHP)
- [ ] WordPress
- [ ] Go
- [ ] Rust
- [ ] Other: ___________

## Versions

| Component  | Version |
|------------|---------|
| PHP        |         | <!-- remove if not PHP (Laravel, WordPress) -->
| Laravel    |         | <!-- remove if not Laravel -->
| WordPress  |         | <!-- remove if not WordPress -->
| Go         |         | <!-- remove if not Go -->
| Rust       |         | <!-- remove if not Rust -->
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

<!-- Keep the section for this project's type and delete the other -->

### PHP projects (Laravel, WordPress): Laravel Herd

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

---

### Go and Rust projects

Herd only serves PHP, so Go and Rust projects run with their own toolchain, directly on the host.

- Run everything from the project root on the host
- Go: use `go` (e.g. `go build ./...`, `go test ./...`). The version comes from the `go` line in `go.mod`
- Rust: use `cargo` (e.g. `cargo build`, `cargo test`). The version comes from `rust-toolchain.toml` if present

If the project also has a frontend, run `npm` on the host too. Run `fnm use` first (it reads `.nvmrc` or `.node-version`).
