# GitHub Release

This is a content package. No Python installation is required.

```bash
cd /path/to/harness
git init
git add .
git commit -m "Initial product design reasoning harness"
git branch -M main
git remote add origin https://github.com/YOUR-ORG/kaari-design-harness.git
git push -u origin main
```

Before pushing, review the canonical and runtime-copy diffs, run each skill through the
runtime's skill validator, and run the repository's normal formatting checks. Kaari has no
package script that claims to certify research or design quality.

The package contains no live credentials. Add company-specific Figma, Storybook, or
documentation references only through the consuming project and its secret manager.
