# frozen_string_literal: true

module Juro
  class JuroObject
    include Enumerable

    @@permanent_attributes = Set.new([:id]) # rubocop:disable Style/ClassVars

    undef :id if method_defined?(:id)

    RESERVED_FIELD_NAMES = [:class].freeze

    def initialize(id = nil)
      id, @retrieve_params = Util.normalize_id(id)
      @original_values = {}
      @values = {}
      @unsaved_values = Set.new
      @transient_values = Set.new
      @values[:id] = id if id
    end

    def ==(other)
      other.is_a?(JuroObject) &&
        @values == other.instance_variable_get(:@values)
    end

    def eql?(other)
      self == other
    end

    def hash
      @values.hash
    end

    def deleted?
      @values.fetch(:deleted, false)
    end

    def to_s(*_args)
      JSON.pretty_generate(to_hash)
    end

    def inspect
      id_string = @values[:id].nil? ? '' : " id=#{@values[:id]}"
      "#<#{self.class}:0x#{object_id.to_s(16)}#{id_string}> JSON: " +
        JSON.pretty_generate(@values)
    end

    def [](key)
      @values[key.to_sym]
    end

    def []=(key, value)
      @unsaved_values.add(key.to_sym)
      @values[key.to_sym] = value
    end

    def keys
      @values.keys
    end

    def values
      @values.values
    end

    def to_json(*_opts)
      JSON.generate(@values)
    end

    def as_json(*_opts)
      JSON.parse(to_json)
    end

    def to_hash
      maybe_to_hash = lambda do |value|
        return nil if value.nil?

        value.respond_to?(:to_hash) ? value.to_hash : value
      end

      @values.each_with_object({}) do |(key, value), acc|
        acc[key] = value.is_a?(Array) ? value.map(&maybe_to_hash) : maybe_to_hash.call(value)
      end
    end

    def each(&blk)
      @values.each(&blk)
    end

    def self.protected_fields
      []
    end

    def method_missing(name, *args)
      if name.to_s.end_with?('=')
        attr = name.to_s[0...-1].to_sym
        if @@permanent_attributes.include?(attr) || RESERVED_FIELD_NAMES.include?(attr)
          raise NoMethodError,
                "Cannot set #{attr} on this object. HINT: you can't set: " \
                "#{@@permanent_attributes.to_a.join(', ')}"
        end

        self[attr] = args.first
        return args.first
      elsif @values.key?(name)
        return @values[name]
      end

      super
    end

    def respond_to_missing?(symbol, include_private = false)
      (@values && @values.key?(symbol)) || super
    end
  end
end
