# frozen_string_literal: true

require_relative 'lib/juro/version'

Gem::Specification.new do |spec|
  spec.name          = 'juro'
  spec.version       = Juro::VERSION
  spec.authors       = ['Cponcax']
  spec.email         = ['gponcax@gmail.com']

  spec.summary       = 'Ruby client for the Juro contract management API, with Rails integration.'
  spec.description   = 'A lightweight Ruby client for the Juro v3 API: contracts, templates, ' \
                       'signing and webhook signature verification. Auto-configures in Rails.'
  spec.homepage      = 'https://github.com/Cponcax/juro'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 2.7'

  spec.metadata['homepage_uri']    = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri']   = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files         = Dir['lib/**/*.rb', 'README.md', 'LICENSE', 'CHANGELOG.md']
  spec.require_paths = ['lib']

  spec.add_dependency 'ostruct'

  spec.add_development_dependency 'rake', '~> 13.0'
  spec.add_development_dependency 'rspec', '~> 3.12'
  spec.add_development_dependency 'webmock', '~> 3.18'
end
