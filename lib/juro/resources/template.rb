# frozen_string_literal: true

module Juro
  class Template < ApiResource
    extend Juro::ApiOperations::List

    OBJECT_NAME = 'template'
  end
end
