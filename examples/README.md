# Examples

Everything under this directory is a removable trial or teaching fixture. Examples are
not part of the domain-agnostic harness core and must not be loaded automatically into
new work items.

Each example should document:

- what harness behavior it exercises;
- which facts came from a user versus an inference;
- synthetic versus real data;
- expected artifacts and evaluation criteria;
- known limitations.

The insurance example is a workflow trial for the skills-and-agents harness, not an
insurance product pack and not regulatory guidance. It demonstrates applying the full
flow to a real domain without contaminating the domain-agnostic core.

It includes synthetic claim fixtures for completeness findings, conflicts, unreadable
documents, next-action suggestions, and reviewer corrections. The `prototype/` directory
contains the resulting responsive visual claims-operations workspace.
