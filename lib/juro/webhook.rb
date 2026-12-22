# frozen_string_literal: true

module Juro
  module Webhook
    def self.construct_event(payload, sig_header, secret)
      Signature.verify_header(payload, sig_header, secret)

      hash_payload = JSON.parse(payload)
      sym_payload = Juro::Util.symbolize_names(hash_payload)
      data = JSON.parse(JSON.generate(sym_payload), object_class: OpenStruct)
      data.id = Signature.get_signature(sig_header)
      data
    end

    module Signature
      def self.compute_signature(payload, secret)
        raise ArgumentError, 'payload should be a string' unless payload.is_a?(String)
        raise ArgumentError, 'secret should be a string' unless secret.is_a?(String)

        OpenSSL::HMAC.hexdigest(OpenSSL::Digest.new('sha256'), secret, payload)
      end

      def self.get_signature(header)
        header.split(' ').last
      end

      def self.verify_header(payload, header, secret)
        begin
          signature = get_signature(header)
        rescue StandardError
          raise SignatureVerificationError.new(
            'Unable to extract timestamp and signatures from header',
            header, http_body: payload
          )
        end

        if signature.nil?
          raise SignatureVerificationError.new(
            'No signature found',
            header, http_body: payload
          )
        end

        expected_sig = compute_signature(payload, secret)
        unless Util.secure_compare(expected_sig, signature)
          raise SignatureVerificationError.new(
            'No signatures found matching the expected signature for payload',
            header, http_body: payload
          )
        end

        true
      end
    end
  end
end
