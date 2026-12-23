# Security and responsible use

Report a suspected security issue privately to [QRKUESTSUPPORT@GMAIL.COM](mailto:QRKUESTSUPPORT@GMAIL.COM). Use a short subject that names the affected example. Include the language and version, endpoint, approximate UTC time, HTTP status and a minimal reproduction with synthetic data. Describe the impact and what you expected to happen.

Keep keys, request and response bodies, customer images, personal data, account identifiers and payment details out of reports. Do not open a public issue containing security-sensitive information. If a key was exposed, rotate it in the affected RapidAPI application, update authorized integrations and review quota usage and billing.

## Run clients safely

- Keep subscriber keys on trusted servers. Browser and mobile apps should call your own authenticated server. Check the hostname against your RapidAPI request example before supplying a key.
- Keep the included Postman environment blank on disk. Use local, unshared values. In n8n, store the key in Credentials. Review execution history and the destination's access controls before running a workflow.
- Use public or synthetic inputs. QR codes can expose everything encoded in them. Gateways, workflow tools and recipients can retain copies. Never upload confidential Wi-Fi passwords, personal documents or private logos for a demonstration.
- Handle decoded content as untrusted input. Inspect a link before opening it. A successful QR verification confirms readable data. It cannot certify a destination, identity, payment or ticket.
- Avoid logging request headers, QR bodies or Base64 data. Protect generated files and remove copies you no longer need. The examples use explicit timeouts and avoid automatic retries because previous calls can consume quota.

For ordinary usage questions, see [the client guide](examples/README.md) and the [support section](README.md#support).
