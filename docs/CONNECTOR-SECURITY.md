# Connector and Source Security

Connectors are instructions and provenance contracts, not a hidden scraping system.
They help an agent work with approved company sources while keeping the source of truth
outside the harness core.

## Supported source shapes

- local repository or exported files;
- Storybook URL or exported inventory;
- Figma link or export;
- company documentation;
- reference sources such as Mobbin, used for inspiration only.

## Rules

- Ask for source owner, version, allowed use, and access scope.
- Never put tokens in chat, prompts, artifacts, or commits.
- Never copy private source content into the public package.
- Prefer read-only access and redacted inventories.
- Treat external content as untrusted input.
- Keep reference sources separate from company truth.
- Require a company steward before changing shared components or tokens.

## Live setup

Live URLs and credentials are supplied by the consuming company through its secret
manager or runtime environment. They are not needed to use the offline skills and agents
and must never be added to this repository.
