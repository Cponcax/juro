# frozen_string_literal: true

module Juro
  class Contract < ApiResource
    extend Juro::ApiOperations::Create
    extend Juro::ApiOperations::List
    include Juro::ApiOperations::Delete
    include Juro::ApiOperations::Update

    OBJECT_NAME = 'contract'

    def self.sign(id, params = {})
      execute_resource_request(:post, "#{resource_url}/#{id}/sign", params)
    end
  end
end
