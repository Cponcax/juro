# frozen_string_literal: true

module Juro
  class JuroResponseHeaders
    def self.from_net_http(resp)
      new(resp.to_hash)
    end

    def initialize(hash)
      if !hash.is_a?(Hash) ||
         !hash.keys.all? { |n| n.is_a?(String) } ||
         !hash.values.all? { |a| a.is_a?(Array) } ||
         !hash.values.all? { |a| a.all? { |v| v.is_a?(String) } }
        raise ArgumentError,
              'expect hash to be a map of string header names to arrays of header values'
      end

      @hash = {}
      hash.each { |k, v| @hash[k.downcase] = v }
    end

    def [](name)
      values = @hash[name.downcase]
      warn("Duplicate header values for `#{name}`; returning only first") if values && values.count > 1
      values&.first
    end
  end

  module JuroResponseBase
    attr_accessor :http_headers, :http_status

    def self.populate_for_net_http(resp, http_resp)
      resp.http_headers = JuroResponseHeaders.from_net_http(http_resp)
      resp.http_status = http_resp.code.to_i
    end
  end

  class JuroResponse
    include JuroResponseBase

    attr_accessor :data, :http_body

    def self.from_net_http(http_resp)
      resp = JuroResponse.new
      resp.http_body = http_resp.body
      resp.data = parse_body(http_resp.body)
      JuroResponseBase.populate_for_net_http(resp, http_resp)
      resp
    end

    def self.parse_body(body)
      return {} if body.nil? || body.strip.empty?

      JSON.parse(body, symbolize_names: true)
    rescue JSON::ParserError
      { message: body }
    end
  end

  JuroResponse::Headers = JuroResponseHeaders
end
