# frozen_string_literal: true

module Juro
  class ApiResource < JuroObject
    include Juro::ApiOperations::Request

    attr_accessor :save_with_parent

    def self.class_name
      name.split('::')[-1]
    end

    def self.resource_url
      if self == ApiResource
        raise NotImplementedError,
              'APIResource is an abstract class. You should perform actions ' \
              'on its subclasses (Contract, Template, etc.)'
      end
      "/v3/#{self::OBJECT_NAME.downcase.tr('.', '/')}s"
    end

    def resource_url
      unless (id = self['id'])
        raise InvalidRequestError.new(
          "Could not determine which URL to request: #{self.class} instance " \
          "has invalid ID: #{id.inspect}",
          'id'
        )
      end
      "#{self.class.resource_url}/#{CGI.escape(id.to_s)}"
    end

    def refresh
      execute_resource_request(:get, resource_url, @retrieve_params)
    end

    def self.retrieve(id)
      new(id).refresh
    end
  end
end
