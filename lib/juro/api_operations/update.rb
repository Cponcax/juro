# frozen_string_literal: true

module Juro
  module ApiOperations
    module Update
      module ClassMethods
        def update(id, params = {})
          execute_resource_request(:patch, "#{resource_url}/#{id}", params)
        end
      end

      def self.included(base)
        base.extend(ClassMethods)
      end
    end
  end
end
