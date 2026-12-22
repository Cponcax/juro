# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Juro::Contract do
  let(:base) { 'https://api.juro.com/v3/contracts' }
  let(:json) { { 'Content-Type' => 'application/json' } }

  it 'creates a contract with a JSON body and the api key header' do
    stub = stub_request(:post, base)
           .with(body: { templateId: 't_1' }.to_json,
                 headers: { 'x-api-key' => 'test_api_key', 'Content-Type' => 'application/json' })
           .to_return(status: 200, body: { contract: { id: 'c_1' } }.to_json, headers: json)

    resp = described_class.create(templateId: 't_1')

    expect(stub).to have_been_requested
    expect(resp).to be_a(Juro::JuroResponse)
    expect(resp.http_status).to eq(200)
    expect(resp.data[:contract][:id]).to eq('c_1')
  end

  it 'updates a contract with PATCH' do
    stub = stub_request(:patch, "#{base}/c_1").to_return(status: 200, body: '{}', headers: json)
    described_class.update('c_1', fields: [])
    expect(stub).to have_been_requested
  end

  it 'signs a contract' do
    stub = stub_request(:post, "#{base}/c_1/sign")
           .with(body: { signatureBase64: 'abc' }.to_json)
           .to_return(status: 200, body: '{}', headers: json)
    described_class.sign('c_1', signatureBase64: 'abc')
    expect(stub).to have_been_requested
  end

  it 'deletes a contract and tolerates an empty body' do
    stub_request(:delete, "#{base}/c_1").to_return(status: 204, body: '')
    resp = described_class.delete('c_1')
    expect(resp.data).to eq({})
  end

  it 'retrieves a contract by id' do
    stub = stub_request(:get, "#{base}/c_1").to_return(status: 200, body: '{"id":"c_1"}', headers: json)
    expect(described_class.retrieve('c_1').data[:id]).to eq('c_1')
    expect(stub).to have_been_requested
  end

  it 'lists contracts with form-encoded filters' do
    stub = stub_request(:get, base).with(query: { limit: '10' })
                                   .to_return(status: 200, body: '[]', headers: json)
    described_class.list(limit: 10)
    expect(stub).to have_been_requested
  end

  it 'raises JuroError carrying status and message on 4xx' do
    stub_request(:post, base).to_return(status: 422, body: { message: 'Invalid template' }.to_json, headers: json)

    expect { described_class.create(templateId: 'bad') }.to raise_error(Juro::JuroError) { |e|
      expect(e.http_status).to eq(422)
      expect(e.message).to eq('Invalid template')
    }
  end

  it 'raises AuthenticationError on 401' do
    stub_request(:post, base).to_return(status: 401, body: { message: 'Unauthorized' }.to_json)
    expect { described_class.create }.to raise_error(Juro::AuthenticationError)
  end

  it 'raises AuthenticationError when no api key is configured' do
    Juro.api_key = nil
    expect { described_class.create }.to raise_error(Juro::AuthenticationError, /No API key provided/)
  end

  it 'honours a custom api_base' do
    Juro.api_base = 'https://sandbox.example.test'
    stub = stub_request(:get, 'https://sandbox.example.test/v3/contracts/c_1').to_return(status: 200, body: '{}')
    described_class.retrieve('c_1')
    expect(stub).to have_been_requested
  end
end

RSpec.describe Juro::Template do
  it 'lists templates' do
    stub = stub_request(:get, 'https://api.juro.com/v3/templates').to_return(status: 200, body: '[]')
    Juro::Template.list
    expect(stub).to have_been_requested
  end
end
