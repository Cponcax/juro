# juro

A lightweight Ruby client for the [Juro](https://juro.com) v3 API — create, update, sign and delete
contracts, list templates, and verify webhook signatures. Works in plain Ruby and auto-configures in Rails.

## Installation

```ruby
# Gemfile
gem 'juro', git: 'https://github.com/Cponcax/juro.git', tag: 'v0.1.0'
```

```bash
bundle install
```

## Configuration

### Rails

The gem ships a Railtie. On boot it sets the API key from, in order:

1. `Rails.application.credentials.juro.secret_key`
2. `ENV['JURO_API_KEY']`

```yaml
# bin/rails credentials:edit
juro:
  secret_key: your-juro-api-key
```

Or set it explicitly in `config/initializers/juro.rb`:

```ruby
Juro.configure do |c|
  c.api_key      = Rails.application.credentials.dig(:juro, :secret_key)
  c.api_base     = 'https://api.juro.com' # default
  c.open_timeout = 30                     # seconds
  c.read_timeout = 80                     # seconds
end
```

### Plain Ruby

```ruby
require 'juro'
Juro.api_key = ENV.fetch('JURO_API_KEY')
```

## Usage

Every call returns a `Juro::JuroResponse` with `data` (JSON parsed with symbol keys), `http_status`,
`http_headers` and `http_body`.

```ruby
# Contracts
resp = Juro::Contract.create(templateId: 'tmpl_123', fields: [{ title: 'Name', value: 'Jane' }])
contract_id = resp.data[:contract][:id]

Juro::Contract.retrieve(contract_id)
Juro::Contract.update(contract_id, fields: [{ title: 'Rate', value: '150' }])
Juro::Contract.sign(contract_id, signatureBase64: base64_png)
Juro::Contract.delete(contract_id)
Juro::Contract.list(limit: 20)

# Templates
Juro::Template.list
```

### Errors

| Error                              | When                                         |
| ---------------------------------- | -------------------------------------------- |
| `Juro::AuthenticationError`        | Missing/invalid API key, HTTP 401/403        |
| `Juro::JuroError`                  | Any other HTTP status >= 400                 |
| `Juro::SignatureVerificationError` | Webhook signature does not match the payload |

```ruby
begin
  Juro::Contract.create(templateId: 'bad')
rescue Juro::JuroError => e
  e.http_status # => 422
  e.message     # => Juro's error message
  e.json_body   # => parsed response body
end
```

## Webhooks

Juro signs each webhook body with HMAC-SHA256. Verify it and get an `OpenStruct` with snake_case keys:

```ruby
class JuroWebhookController < ApplicationController
  skip_before_action :verify_authenticity_token

  def create
    event = Juro::Webhook.construct_event(
      request.body.read,
      request.headers['signature'],
      Rails.application.credentials.dig(:juro, :endpoint_secret)
    )

    case event.event.type
    when 'contract.signed' then ContractSignedJob.perform_later(event.to_h)
    end

    head :ok
  rescue JSON::ParserError, Juro::SignatureVerificationError
    head :bad_request
  end
end
```

## Testing your app

Turn off every Juro HTTP call in your test suite:

```ruby
# spec/rails_helper.rb
require 'juro/test_tools'

RSpec.configure do |config|
  config.before { JuroTestTools.stop_service }
  config.after  { JuroTestTools.restore_service }
end
```

## Development

```bash
bundle install
bundle exec rspec
gem build juro.gemspec
```

## License

MIT — see [LICENSE](LICENSE).
