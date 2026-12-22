# frozen_string_literal: true

require 'cgi'
require 'json'
require 'net/http'
require 'openssl'
require 'ostruct'
require 'set'
require 'uri'
require 'forwardable'

require_relative 'juro/version'
require_relative 'juro/api_operations/request'
require_relative 'juro/api_operations/create'
require_relative 'juro/api_operations/delete'
require_relative 'juro/api_operations/list'
require_relative 'juro/api_operations/update'
require_relative 'juro/juro_configuration'
require_relative 'juro/connection_manager'
require_relative 'juro/util'
require_relative 'juro/juro_response'
require_relative 'juro/errors'
require_relative 'juro/juro_client'
require_relative 'juro/juro_object'
require_relative 'juro/api_resource'
require_relative 'juro/webhook'
require_relative 'juro/resources'

module Juro
  @config = Juro::JuroConfiguration.setup

  class << self
    extend Forwardable

    attr_reader :config

    def_delegators :@config, :api_key, :api_key=, :api_base, :api_base=,
                   :open_timeout, :open_timeout=, :read_timeout, :read_timeout=

    def configure
      yield config
    end
  end
end

require_relative 'juro/railtie' if defined?(Rails::Railtie)
