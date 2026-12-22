# frozen_string_literal: true

module Juro
  module Util
    def self.secure_compare(str_a, str_b)
      return false unless str_a.bytesize == str_b.bytesize

      l = str_a.unpack "C#{str_a.bytesize}"

      res = 0
      str_b.each_byte { |byte| res |= byte ^ l.shift }
      res.zero?
    end

    def self.underscore(word)
      word.to_s
          .gsub('::', '/')
          .gsub(/([A-Z\d]+)([A-Z][a-z])/, '\1_\2')
          .gsub(/([a-z\d])([A-Z])/, '\1_\2')
          .tr('-', '_')
          .downcase
    end

    def self.blank?(value)
      value.nil? || (value.respond_to?(:empty?) && value.empty?)
    end

    def self.symbolize_names(object)
      case object
      when Hash
        object.each_with_object({}) do |(key, value), new_hash|
          new_hash[underscore(key).to_sym] = symbolize_names(value)
        end
      when Array
        object.map { |value| symbolize_names(value) }
      else
        object
      end
    end

    def self.check_api_key!(key)
      raise TypeError, 'api_key must be a string' unless key.is_a?(String)

      key
    end

    def self.encode_parameters(params)
      blank?(params) ? nil : JSON.generate(params)
    end

    def self.url_encode(key)
      CGI.escape(key.to_s).gsub('%5B', '[').gsub('%5D', ']')
    end

    def self.objects_to_ids(obj)
      case obj
      when ApiResource
        obj.id
      when Hash
        obj.each_with_object({}) { |(k, v), res| res[k] = objects_to_ids(v) unless v.nil? }
      when Array
        obj.map { |v| objects_to_ids(v) }
      else
        obj
      end
    end

    def self.normalize_headers(headers)
      headers.each_with_object({}) do |(k, v), new_headers|
        k = k.to_s.tr('_', '-') if k.is_a?(Symbol)
        k = k.split('-').reject(&:empty?).map(&:capitalize).join('-')

        new_headers[k] = v
      end
    end

    def self.normalize_id(id)
      if id.is_a?(Hash)
        params_hash = id.dup
        id = params_hash.delete(:id)
      else
        params_hash = {}
      end
      [id, params_hash]
    end
  end
end
