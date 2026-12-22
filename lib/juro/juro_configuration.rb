# frozen_string_literal: true

module Juro
  class JuroConfiguration
    DEFAULT_API_BASE = 'https://api.juro.com'

    attr_accessor :api_key, :api_base, :open_timeout, :read_timeout

    def self.setup
      new.tap do |instance|
        yield(instance) if block_given?
      end
    end

    def initialize
      @api_base = DEFAULT_API_BASE
      @open_timeout = 30
      @read_timeout = 80
    end

    def key
      instance_variables
        .collect { |variable| instance_variable_get(variable) }
        .join
    end
  end
end
