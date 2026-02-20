# frozen_string_literal: true

module Rails
  module Llm
    module Structured
      class Schema
        attr_reader :fields
        
        def initialize(&block)
          @fields = {}
          instance_eval(&block) if block_given?
        end
        
        def field(name, type:, **options)
          @fields[name] = Field.new(name, type, options)
        end
        
        def to_json_schema
          {
            type: "json_schema",
            json_schema: {
              name: "response",
              strict: true,
              schema: {
                type: "object",
                properties: fields_to_properties,
                required: required_fields,
                additionalProperties: false
              }
            }
          }
        end
        
        def validate!(data)
          @fields.each do |name, field|
            value = data[name.to_s] || data[name.to_sym]
            field.validate!(value)
          end
          
          # Create struct with validated data
          struct_class = Struct.new(*@fields.keys)
          values = @fields.keys.map { |key| data[key.to_s] || data[key.to_sym] }
          struct_class.new(*values)
        end
        
        private
        
        def fields_to_properties
          @fields.transform_values(&:to_json_schema)
        end
        
        def required_fields
          @fields.select { |_, f| f.required? }.keys.map(&:to_s)
        end
      end
      
      class Field
        attr_reader :name, :type, :options
        
        def initialize(name, type, options = {})
          @name = name
          @type = type
          @options = options
        end
        
        def required?
          !@options[:optional]
        end
        
        def to_json_schema
          case @type
          when :string
            { type: "string", description: @options[:description] }.compact
          when :integer
            schema = { type: "integer" }
            schema[:minimum] = @options[:min] if @options[:min]
            schema[:maximum] = @options[:max] if @options[:max]
            schema
          when :number
            schema = { type: "number" }
            schema[:minimum] = @options[:min] if @options[:min]
            schema[:maximum] = @options[:max] if @options[:max]
            schema
          when :boolean
            { type: "boolean" }
          when :enum
            { type: "string", enum: @options[:values].map(&:to_s) }
          when :array
            {
              type: "array",
              items: item_schema,
              minItems: @options[:min_items],
              maxItems: @options[:max_items]
            }.compact
          else
            raise Error, "Unknown field type: #{@type}"
          end
        end
        
        def validate!(value)
          return if @options[:optional] && value.nil?
          
          raise Error, "Field #{@name} is required" if value.nil? && !@options[:optional]
          
          case @type
          when :string
            raise Error, "Field #{@name} must be a string" unless value.is_a?(String)
          when :integer
            raise Error, "Field #{@name} must be an integer" unless value.is_a?(Integer)
            raise Error, "Field #{@name} must be >= #{@options[:min]}" if @options[:min] && value < @options[:min]
            raise Error, "Field #{@name} must be <= #{@options[:max]}" if @options[:max] && value > @options[:max]
          when :number
            raise Error, "Field #{@name} must be a number" unless value.is_a?(Numeric)
          when :boolean
            raise Error, "Field #{@name} must be a boolean" unless [true, false].include?(value)
          when :enum
            unless @options[:values].map(&:to_s).include?(value.to_s)
              raise Error, "Field #{@name} must be one of #{@options[:values].join(', ')}"
            end
          when :array
            raise Error, "Field #{@name} must be an array" unless value.is_a?(Array)
          end
        end
        
        private
        
        def item_schema
          case @options[:items]
          when :string then { type: "string" }
          when :integer then { type: "integer" }
          when :number then { type: "number" }
          when :boolean then { type: "boolean" }
          else
            { type: "string" }
          end
        end
      end
    end
  end
end
