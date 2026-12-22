# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Juro do
  it 'exposes configuration through Juro.configure' do
    described_class.configure { |c| c.api_key = 'from_block' }
    expect(described_class.api_key).to eq('from_block')
  end

  it 'verifies TLS certificates' do
    connection = Juro::ConnectionManager.new.connection_for('https://api.juro.com/v3/contracts')
    expect(connection.verify_mode).to eq(OpenSSL::SSL::VERIFY_PEER)
    expect(connection.use_ssl?).to eq(true)
  end

  it 'has a version' do
    expect(Juro::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
  end
end

RSpec.describe 'JuroTestTools' do
  before { require 'juro/test_tools' }
  after { JuroTestTools.restore_service }

  it 'stubs out every request until restored' do
    JuroTestTools.stop_service
    expect(Juro::Contract.create(templateId: 't')).to be_nil

    JuroTestTools.restore_service
    stub_request(:post, 'https://api.juro.com/v3/contracts').to_return(status: 200, body: '{}')
    expect(Juro::Contract.create(templateId: 't')).to be_a(Juro::JuroResponse)
  end
end
