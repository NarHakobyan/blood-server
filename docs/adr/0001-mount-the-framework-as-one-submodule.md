# Mount the framework as one submodule

This workspace develops the `aorta` framework next to an application that uses it, with git submodules. We mount the whole framework repository as a single submodule at `aorta/` and list its packages as workspace members, so an edit in the framework reaches the app immediately, while other projects can still install the framework by Git URL.

## Considered options

We tried the obvious alternative, one repository and one submodule per package, on Blood 0.0.25. It fails either way:

- **Packages depend on each other by name:** they work in this workspace, but nobody can install one from its own repository, because the name resolves only inside a workspace.
- **Packages depend on each other by Git URL:** they install anywhere, but this workspace refuses to lock, because the submodule and the fetched copy both claim the same package name.

## Consequences

- A framework change takes two commits: one inside `aorta/`, pushed first, and one here that moves the submodule to it.
- A project that installs the framework by Git URL has to approve host access for `http` and the packages under it, which takes four `grants` lines. The framework's README lists them.
