# Contribute a QRKuest example

Examples should help a developer complete a real task with one clear starting point. A smaller working example, a corrected field name or a clearer error message is welcome.

## Before you change code

- Check the [example index](examples/README.md) for a similar workflow. Keep the existing command names when improving a client.
- Use synthetic data and reserved example domains. Use artwork you own and have permission to share.
- Keep keys in the server environment. Do not include a populated environment file, an exported account, real credentials or a screenshot of a subscriber console. Follow the [security guide](SECURITY.md) for sensitive reports.

## Check the change

1. Describe the language, version, command and expected result. Name any dependencies. State the number of API calls and the minimum plan needed.
2. Start with an offline check. For example, run `node --check examples/javascript/qrkuest.mjs`, `php -l examples/php/qrkuest.php` or `bash -n examples/curl/qrkuest.sh`. These commands do not contact the API.
3. For a client change, check a successful response, an invalid request, a rate limit and a missing key using local fixtures where possible. Reject redirects and avoid automatic retries. Keep errors free of request bodies and response contents.
4. Check any linked files and rendered Markdown. Review your changes for unwanted images, generated files, credentials and personal data before submission.

A live subscription is optional for contributions. Only make authorized calls within your own quota and transfer allowance. Never send a burst or exhaust a subscription to demonstrate an error.

## Submit a focused change

Include what you tested, what remains untested and any costs a reader should expect. Use a pull request for code or a public issue for a reproducible documentation problem. Keep security reports private. Contribute only example code you can share under the repository's [MIT terms](LICENSE).
