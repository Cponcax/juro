# frozen_string_literal: true

require 'juro'
require 'webmock/rspec'

WebMock.disable_net_connect!

RSpec.configure do |config|
  config.expect_with(:rspec) { |c| c.syntax = :expect }
  config.disable_monkey_patching!
  config.order = :random

  config.before do
    Juro.api_key = 'test_api_key'
    Juro.api_base = Juro::JuroConfiguration::DEFAULT_API_BASE
  end
end
