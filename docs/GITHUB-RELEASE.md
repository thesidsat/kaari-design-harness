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

Before pushing:

```bash
sh scripts/sync-runtimes.sh
sh scripts/check-package.sh
git diff --check
```

The package contains no live credentials. Add company-specific Figma, Storybook, or
documentation references only through the consuming project and its secret manager.
