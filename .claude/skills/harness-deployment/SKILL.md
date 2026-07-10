---
name: harness-deployment
description: Plan environments, hosting, CI/CD, configuration, secrets, migrations, observability, security, rollout, rollback, and operational ownership. Use after the implementation environment is approved and before release.
---

# Deployment Planning

Deployment is part of product behavior. Do not reduce it to “push to hosting.”
This skill produces planning and readiness evidence only. It must not deploy, authorize
deployment, or describe its artifact as a release approval.

## Determine

- hosting/runtime target and region requirements;
- development, preview, staging, and production environments;
- build command, artifact, infrastructure, and CI/CD workflow;
- environment variables, secrets, key rotation, and access ownership;
- domains, TLS, CDN, caching, storage, databases, queues, and third-party services;
- schema/data migrations, backwards compatibility, backups, and restore testing;
- health checks, logs, metrics, traces, alerts, audit events, and analytics validation;
- feature flags, phased rollout, smoke tests, rollback trigger, and rollback procedure;
- privacy, retention, residency, accessibility, and security checks;
- incident owner, support owner, runbook, and post-release verification.

## Provider neutrality

Ask whether the team uses Vercel, Netlify, Cloudflare, AWS, Azure, GCP, Kubernetes,
mobile stores, or another approved platform. Do not select a provider without product,
technical, security, cost, and organizational context.

## Output

Write `artifacts/deployment-plan.md` and `evaluations/deployment-readiness.md`. A named
human release owner approves production deployment.
