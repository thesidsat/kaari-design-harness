# Start a Kaari run

Create a clean work root, then copy:

```sh
cp skills/kaari/assets/KAARI-RUN.yaml <work-root>/KAARI-RUN.yaml
cp skills/kaari/assets/PRODUCT.md <work-root>/PRODUCT.md
cp skills/kaari/assets/REVIEW.md <work-root>/REVIEW.md
cp skills/product-research/assets/RESEARCH.md <work-root>/RESEARCH.md
cp skills/product-research/assets/SOURCES.yaml <work-root>/SOURCES.yaml
```

Start with the `kaari` skill. Work only on the first incomplete step and inspect that
step's evidence before moving on. Update `KAARI-RUN.yaml` as a plain progress record; it
is not a machine certification.

Product code may live in the same repository or at the implementation path recorded in
`PRODUCT.md`. Do not duplicate these templates under `templates/work-item/`; the skill
assets are the canonical copies.
