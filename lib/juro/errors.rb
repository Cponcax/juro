# frozen_string_literal: true

module Juro
  class JuroError < StandardError
    attr_accessor :response

    attr_reader :message, :code, :error, :http_body, :http_headers, :http_status, :json_body

    def initialize(message = nil, http_status: nil, http_body: nil,
                   json_body: nil, http_headers: nil, code: nil)
      super(message)
      @message = message
      @http_status = http_status
      @http_body = http_body
      @http_headers = http_headers || {}
      @json_body = json_body
      @code = code
      @error = construct_error_object
    end

    def construct_error_object
      return nil unless @json_body.is_a?(Hash) && @json_body.key?(:error)

      raw = @json_body[:error]
      raw = JSON.generate(raw) unless raw.is_a?(String)
      JSON.parse(raw, object_class: OpenStruct)
    rescue JSON::ParserError
      nil
    end

    def to_s
      status_string = @http_status.nil? ? '' : "(Status #{@http_status}) "
      "#{status_string}#{@message}"
    end
  end

  class AuthenticationError < JuroError
  end

  class APIError < JuroError
  end

  class InvalidRequestError < JuroError
    attr_accessor :param

    def initialize(message, param, http_status: nil, http_body: nil,
                   json_body: nil, http_headers: nil, code: nil)
      super(message, http_status: http_status, http_body: http_body,
                     json_body: json_body, http_headers: http_headers,
                     code: code)
      @param = param
    end
  end

  class SignatureVerificationError < JuroError
    attr_accessor :sig_header

    def initialize(message, sig_header, http_body: nil)
      super(message, http_body: http_body)
      @sig_header = sig_header
    end
  end
end
