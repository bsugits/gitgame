# Git Game

Simple prototype for the version control game, the game runs a simulated Git terminal. Runs inside the game, so NPC commits and mistakes can be scripted.

## Opening it

1. Install Godot 4.7.2, the standard build (**not** the .NET/C# one). See the wiki's Developer guide.
2. Clone this repo, then in the Godot Project Manager click **Import** and pick `project.godot` in the repo root.
3. Press F5 to run.

## Git rules

- Never commit `.godot/` (already in `.gitignore`).
- Do commit `.import` and `.uid` files. Godot uses them to track resources.
- One person edits a `.tscn` scene at a time.
- Pull before you start working, and commit small.
- Start commit messages with the Azure Boards task number, e.g. `#173 add background`, so the commit links to the task.
