# Implementation Environment — Visual Prototype

- Artifact ID: `insurance-internal-ops-v1-implementation-environment-v1`
- Status: approved for reversible prototype
- Target surface: responsive internal web application
- Existing product or greenfield: isolated prototype inside the Kaari example
- Technical owner: prototype author; production owner not assigned

## Selected environment

- Language: semantic HTML, modern CSS, and browser JavaScript.
- Framework: none for this visual prototype.
- Reason: keeps the artifact portable, inspectable, dependency-free, and easy to run
  directly from the GitHub example. It does not pre-decide the production stack.
- Data: embedded synthetic fixture only; no API or customer data.
- State: local UI state for tabs, filters, dialogs, and reviewer actions.
- Testing: browser interaction and accessibility review against the prototype states.

## Production decision intentionally deferred

React/Next.js, Angular, Vue/Nuxt, Svelte/SvelteKit, or a company-standard framework must
be selected with the consuming team's existing stack, deployment environment, accessibility
tooling, security model, and maintenance capability. The prototype is not evidence that
plain JavaScript is the correct production architecture.

## Browser and responsive targets

- Current Safari, Chrome, Edge, and Firefox.
- Desktop-first operational workspace at 1280px and above.
- Functional tablet layout down to 768px.
- Narrow layouts stack the queue and review dock without hiding information.
