# This is not generic Terraform

This repository has project-specific Terraform conventions. Before making changes, read [docs/terraform.md](docs/terraform.md) and use the local references under [docs/references](docs/references) when you need the source material offline.

Do not assume your default Terraform habits match this repo. In particular:
- Follow the repository structure in `docs/terraform.md`.
- Keep root modules thin and put reusable logic in capability-oriented modules.
- Prefer explicit state boundaries and environment separation over clever indirection.
- Use the naming, module, lint, and documentation rules from `docs/terraform.md`.
- Do not introduce new layout or naming conventions without first aligning them with `docs/terraform.md`.

When guidance is unclear, prefer this order:
1. `docs/terraform.md`
2. files under `docs/references/`
3. existing patterns already present in this repository

If you are about to create new Terraform structure, modules, or CI rules, stop and check whether `docs/terraform.md` already defines the expected pattern.
