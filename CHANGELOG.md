# Changelog

## 0.1.0 — 2026-12-21

- Initial release: `Juro::Contract` (create, retrieve, update, sign, delete, list), `Juro::Template` (list).
- Webhook HMAC-SHA256 signature verification (`Juro::Webhook.construct_event`).
- Rails Railtie: auto-configures the API key from credentials (`juro.secret_key`) or `JURO_API_KEY`.
- `Juro.configure` block with `api_key`, `api_base`, `open_timeout`, `read_timeout`.
- TLS certificate verification enabled (`VERIFY_PEER`).
- No ActiveSupport dependency.
- `juro/test_tools` to disable HTTP calls in test suites.
