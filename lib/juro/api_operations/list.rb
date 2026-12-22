# frozen_string_literal: true

module Juro
  module ApiOperations
    module List
      def list(filters = {}, id = nil)
        url = Util.blank?(id) ? resource_url : "#{resource_url}/#{id}"
        execute_resource_request(:get, url, filters)
      end
    end
  end
end
