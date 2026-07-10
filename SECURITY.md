# Security Policy

## Scope

Report vulnerabilities in the harness runtime, connectors, artifact handling, secret
scanning, or example packaging. Do not include private customer data or live tokens in
an issue.

## Safe defaults

- Use read-only and least-privilege connector credentials.
- Keep tokens in environment variables or a secret manager, never artifacts.
- Review external references and skills before enabling them.
- Redact sensitive source content from traces.
- Treat generated code, prompts, connectors, and domain guidance as untrusted input.

## Reporting

Open a private report through the hosting platform's security reporting flow or contact
the maintainers configured in the project settings. Do not publicly disclose an
exploitable issue before a fix is available.
