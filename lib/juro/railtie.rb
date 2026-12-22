# frozen_string_literal: true

module Juro
  class Railtie < Rails::Railtie
    initializer 'juro.configure' do |app|
      next if Juro.api_key

      credentials = app.respond_to?(:credentials) ? app.credentials : nil
      Juro.api_key = credentials&.dig(:juro, :secret_key) || ENV['JURO_API_KEY']
    end
  end
end
