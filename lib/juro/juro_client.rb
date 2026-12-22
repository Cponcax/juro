# frozen_string_literal: true

module Juro
  class JuroClient
    attr_reader :config

    def initialize(config_arg = Juro.config)
      raise ArgumentError, "Can't handle argument: #{config_arg}" unless config_arg.is_a?(Juro::JuroConfiguration)

      @config = config_arg
    end

    def self.active_client
      JuroClient.new(Juro.config)
    end

    def execute_request(method, path, api_base: nil, api_key: nil, headers: {}, params: {})
      http_resp = execute_request_internal(method, path, api_base, api_key, headers, params)
      JuroResponse.from_net_http(http_resp)
    end

    private def execute_request_internal(method, path, api_base, api_key, headers, params)
      raise ArgumentError, 'method should be a symbol' unless method.is_a?(Symbol)
      raise ArgumentError, 'path should be a string' unless path.is_a?(String)

      api_base ||= config.api_base
      api_key ||= config.api_key
      params = Util.objects_to_ids(params)

      check_api_key!(api_key)

      query_params, body_params = %i[get head delete].include?(method) ? [params, nil] : [nil, params]

      headers = request_headers(api_key).update(Util.normalize_headers(headers))
      url = api_base + path
      query = query_params ? encode_query(query_params) : nil
      body = body_params ? Util.encode_parameters(body_params) : nil

      execute_request_with_rescues do
        Juro::ConnectionManager.new(config)
                               .execute_request(method, url, body: body, headers: headers, query: query)
      end
    end

    private def encode_query(params)
      return nil if Util.blank?(params)

      URI.encode_www_form(params)
    end

    private def check_api_key!(api_key)
      unless api_key
        raise AuthenticationError, 'No API key provided. ' \
                                   'Set your API key using "Juro.api_key = <API-KEY>". ' \
                                   'You can generate API keys from the Juro web interface.'
      end

      return unless /\s/.match?(api_key)

      raise AuthenticationError, 'Your API key is invalid, as it contains whitespace. ' \
                                 '(HINT: You can double-check your API key from the Juro web interface.)'
    end

    private def execute_request_with_rescues
      resp = yield
      http_status = resp.code.to_i
      return resp if http_status < 400

      juro_resp = JuroResponse.from_net_http(resp)
      error_class = case http_status
                    when 401, 403 then AuthenticationError
                    else JuroError
                    end

      error = error_class.new(
        juro_resp.data[:message] || "Juro API request failed with status #{http_status}",
        http_status: http_status,
        http_body: juro_resp.http_body,
        json_body: juro_resp.data,
        http_headers: juro_resp.http_headers
      )
      error.response = juro_resp
      raise error
    end

    private def request_headers(api_key)
      {
        'x-api-key' => api_key.to_s,
        'content-type' => 'application/json',
        'user-agent' => "juro-ruby/#{Juro::VERSION}"
      }
    end
  end
end
