# frozen_string_literal: true

module Juro
  module ApiOperations
    module Request
      module ClassMethods
        def execute_resource_request(method, url, params = {})
          JuroClient.active_client.execute_request(method, url, params: params || {})
        end

        alias request execute_resource_request
      end

      def self.included(base)
        base.extend(ClassMethods)
      end

      protected def execute_resource_request(method, url, params = {})
        self.class.execute_resource_request(method, url, params)
      end

      alias request execute_resource_request
    end
  end
end
