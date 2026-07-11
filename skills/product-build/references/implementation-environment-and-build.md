# Step 16 — Environment, production, and verification

Step 16 has two ordered parts so an environment choice cannot masquerade as a build.

## 16a. Environment decision

First determine what is being produced: static channel assets, an interactive prototype,
or a coordinated set of both, and whether it extends an existing system or is greenfield.

For existing work, inspect the actual brand/design system, source files, content workflow,
repository, tooling, export/runtime constraints, and baseline that apply. Preserve evidenced
foundations unless a researched constraint justifies change.

For greenfield work, compare viable environments against the handoff. For static output,
consider authoring, image, typography, collaboration, export, and channel constraints. For
interactive work, also consider language/framework, runtime, accessibility, performance,
testing, hosting, maintainability, and cost. Do not choose a fashionable framework by habit.

Record the options, trade-offs, recommendation, and unresolved risks. Human-gated work
requires the named technical owner's decision. Autonomous work permits only a maker-selected
non-production environment within the recorded authorization.

Do not begin final production before this decision.

## 16b. Production

After the decision:

1. Produce the real requested deliverables, not labelled placeholders or a description of them.
2. Use approved or clearly licensed content and assets; do not fabricate proof, endorsements,
   metrics, production data, permissions, or regulated claims.
3. Preserve the passed visual direction, content voice, accessibility, trust, and meaningful
   variants across every selected channel.
4. For interactive work, implement observable critical behavior, states, errors, responsive
   recomposition, keyboard/focus, reduced motion, and recovery.
5. For static work, export at the intended dimensions and inspect legibility, crop, safe areas,
   sequencing, compression, and the real channel context.

## Verification before step 17

Run checks appropriate to each deliverable and record reproducible results:

- export/render integrity, dimensions, legibility, crop, sequence, and channel preview for
  static assets;
- build/static checks and behavior tests for interactive work;
- operation of relevant loading, empty, error, permission, success, and recovery states;
- wide and narrow layout, realistic content, zoom/reflow, keyboard, focus, and accessibility
  where applicable;
- performance or file-weight constraints against the recorded needs;
- fidelity to the passed design direction; and
- unresolved findings, owners, and consequences.

Do not complete step 16 because files exist or commands returned successfully. Complete it
only when every promised deliverable can be inspected in its intended context, interactive
behavior works where present, verification is honest, and no critical or major defect
remains open. Autonomous mode cannot waive such findings.
