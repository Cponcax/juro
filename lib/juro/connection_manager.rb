# frozen_string_literal: true

module Juro
  class ConnectionManager
    attr_reader :config

    def initialize(config = Juro.config)
      @config = config
      @active_connections = {}
    end

    def connection_for(uri)
      u = URI.parse(uri)
      @active_connections[[u.host, u.port]] ||= create_connection(u)
    end

    def execute_request(method, uri, body: nil, headers: nil, query: nil)
      raise ArgumentError, 'method should be a symbol' unless method.is_a?(Symbol)
      raise ArgumentError, 'uri should be a string' unless uri.is_a?(String)
      raise ArgumentError, 'body should be a string' if body && !body.is_a?(String)
      raise ArgumentError, 'headers should be a hash' if headers && !headers.is_a?(Hash)
      raise ArgumentError, 'query should be a string' if query && !query.is_a?(String)

      connection = connection_for(uri)
      u = URI.parse(uri)
      path = query ? "#{u.path}?#{query}" : u.path

      method_name = method.to_s.upcase
      request = Net::HTTPGenericRequest.new(
        method_name,
        !body.nil?,
        method_name != 'HEAD',
        path,
        headers
      )

      connection.request(request, body)
    end

    private def create_connection(uri)
      connection = Net::HTTP.new(uri.host, uri.port)
      connection.keep_alive_timeout = 30
      connection.open_timeout = config.open_timeout
      connection.read_timeout = config.read_timeout
      connection.use_ssl = uri.scheme == 'https'
      connection.verify_mode = OpenSSL::SSL::VERIFY_PEER
      connection
    end
  end
end
