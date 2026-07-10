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

The insurance example is a pre-v2 workflow trial, not an insurance product pack or
regulatory guidance. It does **not** demonstrate completion of the current research-first
19-step flow: it lacks the new research plan, source register, five-track synthesis, and
step-5 human direction evidence. Keep it as a runnable visual/behavior fixture and a
regression case for what must be migrated, not as proof that the harness passed.

It includes synthetic claim fixtures for completeness findings, conflicts, unreadable
documents, next-action suggestions, and reviewer corrections. The `prototype/` directory
contains the resulting responsive visual claims-operations workspace.
