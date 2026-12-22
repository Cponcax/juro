# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Juro::Webhook do
  let(:payload) { %({"id": "evt_test_webhook", "object": "event", "event": {"type": "contract.signed"}}) }
  let(:secret) { 'whsec_test_secret' }

  def header_for(body = payload, key = secret)
    "sha256 #{Juro::Webhook::Signature.compute_signature(body, key)}"
  end

  describe '.construct_event' do
    it 'returns an OpenStruct with snake_case keys and the signature as id' do
      header = header_for
      event = described_class.construct_event(payload, header, secret)

      expect(event).to be_an_instance_of(OpenStruct)
      expect(event.event.type).to eq('contract.signed')
      expect(event.id).to eq(header.split(' ').last)
    end

    it 'raises JSON::ParserError for an invalid JSON payload' do
      body = 'this is not valid JSON'
      expect { described_class.construct_event(body, header_for(body), secret) }
        .to raise_error(JSON::ParserError)
    end

    it 'raises SignatureVerificationError for a bad signature header' do
      expect { described_class.construct_event(payload, 'bad_header', secret) }
        .to raise_error(Juro::SignatureVerificationError)
    end
  end

  describe Juro::Webhook::Signature do
    it 'rejects a header with the wrong signature' do
      expect { described_class.verify_header(payload, 'sha256 bad_signature', secret) }
        .to raise_error(Juro::SignatureVerificationError,
                        'No signatures found matching the expected signature for payload')
    end

    it 'rejects a signature computed with another secret' do
      expect { described_class.verify_header(payload, header_for(payload, 'other'), secret) }
        .to raise_error(Juro::SignatureVerificationError)
    end

    it 'returns true for a valid signature' do
      expect(described_class.verify_header(payload, header_for, secret)).to eq(true)
    end
  end
end
