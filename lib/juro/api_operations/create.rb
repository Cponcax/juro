# frozen_string_literal: true

module Juro
  module ApiOperations
    module Create
      def create(params = {})
        execute_resource_request(:post, resource_url, params)
      end
    end
  end
end
