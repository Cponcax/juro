# frozen_string_literal: true

require 'juro'

module JuroTestTools
  @original_execute_request_method = Juro::JuroClient.instance_method(:execute_request)

  def self.stop_service
    Juro::JuroClient.send(:define_method, :execute_request) { |*_args, **_keyword_args| }
  end

  def self.restore_service
    Juro::JuroClient.send(:define_method, :execute_request, @original_execute_request_method)
  end
end
