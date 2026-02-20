# frozen_string_literal: true

require 'json'

module Rails
  module Llm
    module Structured
      class Response
        attr_reader :raw, :data, :metadata
        
        def initialize(raw_response, schema:)
          @raw = raw_response
          @schema = schema
          @data = parse_response(raw_response)
          @metadata = extract_metadata(raw_response)
        end
        
        def method_missing(method, *args)
          if @data.respond_to?(method)
            @data.public_send(method, *args)
          else
            super
          end
        end
        
        def respond_to_missing?(method, include_private = false)
          @data.respond_to?(method) || super
        end
        
        def to_h
          @data.to_h
        end
        
        def valid?
          @schema.validate!(@data.to_h)
          true
        rescue
          false
        end
        
        private
        
        def parse_response(raw)
          content = extract_content(raw)
          json = JSON.parse(content)
          @schema.validate!(json)
        end
        
        def extract_content(raw)
          # OpenAI response format
          if raw.dig("choices", 0, "message", "content")
            raw.dig("choices", 0, "message", "content")
          else
            raise Error, "Unknown response format"
          end
        end
        
        def extract_metadata(raw)
          {
            model: raw["model"],
            tokens: raw.dig("usage", "total_tokens"),
            prompt_tokens: raw.dig("usage", "prompt_tokens"),
            completion_tokens: raw.dig("usage", "completion_tokens"),
            created_at: raw["created"] ? Time.at(raw["created"]) : Time.now
          }
        end
      end
    end
  end
end
