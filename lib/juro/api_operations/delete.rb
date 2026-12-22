# frozen_string_literal: true

module Juro
  module ApiOperations
    module Delete
      module ClassMethods
        def delete(id, params = {})
          execute_resource_request(:delete, "#{resource_url}/#{id}", params)
        end
      end

      def self.included(base)
        base.extend(ClassMethods)
      end
    end
  end
end
