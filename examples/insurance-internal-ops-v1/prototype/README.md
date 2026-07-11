# Alder Claims Desk Prototype

This is a visual, interactive application of Kaari: Design Harness to the isolated
synthetic insurance claims-operations example.

It predates the current research-first architecture and is not evidence that all 19
current steps passed. Use it as a runnable product-quality fixture only.

![Alder Claims Desk completeness review](preview.png)

## Run locally

Open `index.html` directly or serve this directory with any static file server. No build,
package manager, API, credentials, or customer data are required.

## Demonstrated behaviour

- claims queue search and filtering;
- one complete synthetic case review;
- review, documents, and activity tabs;
- evidence-source previews;
- missing, conflicting, and unreadable findings;
- reviewer disposition dialog;
- guarded next-action confirmation;
- desktop and tablet responsive layouts;
- visible focus, semantic regions, keyboard-operable controls, and reduced-motion support.

Queue cases other than `SYN-CLM-00042` are visual context only. The application announces
that boundary instead of showing mismatched evidence.

## Boundaries

This prototype does not determine coverage, liability, fraud, medical validity, claim
value, or settlement. It does not send a real email or change a real case.
