# Command Execution Environment

## Project type

<!-- Pick ONE -->
- [ ] Laravel (PHP)
- [ ] WordPress
- [ ] Laravel Go
- [ ] Laravel Rust
- [ ] Other: ___________

## Versions

| Component  | Version |
|------------|---------|
| PHP        |         | <!-- remove if not PHP (Laravel, WordPress) -->
| Laravel    |         | <!-- framework version: Laravel (PHP), Laravel Go or Laravel Rust -->
| WordPress  |         | <!-- remove if not WordPress -->
| Go         |         | <!-- remove if not Laravel Go -->
| Rust       |         | <!-- remove if not Laravel Rust -->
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

Commands run directly on the host. Herd manages the language toolchains and the local server
for every project type: PHP (Laravel, WordPress), Laravel Go and Laravel Rust.

- Run everything from the project root on the host
- The site is served at its `.test` domain. Use `herd open` to launch it in the browser
- PHP: managed by Herd (check the active version with `herd php --version`)
- Laravel Go and Laravel Rust: Herd installs and updates Go and Rust, and builds and starts the app with `laravel dev`.
  Use `go` (e.g. `go test ./...`) or `cargo` (e.g. `cargo test`) for other commands. Laravel Go needs Go 1.27 or later, Laravel Rust needs Rust 1.99 or later

**npm commands** run directly on the host as well. Before any `npm` or `node` command, activate the correct Node version:

```bash
fnm use   # uses .nvmrc or .node-version if present
# or
fnm use 20.11.0   # specify version explicitly if no .nvmrc and no .node-version
```
