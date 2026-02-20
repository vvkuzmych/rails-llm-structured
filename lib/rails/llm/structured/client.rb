# frozen_string_literal: true

require 'openai'

module Rails
  module Llm
    module Structured
      class Client
        def initialize(api_key: nil)
          @api_key = api_key || ENV['OPENAI_API_KEY']
          raise Error, "OpenAI API key not found. Set OPENAI_API_KEY environment variable." unless @api_key
          
          @client = OpenAI::Client.new(access_token: @api_key)
        end
        
        def chat(model:, messages:, response_format:, **options)
          parameters = {
            model: model,
            messages: messages,
            response_format: response_format
          }
          
          parameters[:temperature] = options[:temperature] if options[:temperature]
          parameters[:max_tokens] = options[:max_tokens] if options[:max_tokens]
          
          @client.chat(parameters: parameters)
        end
      end
    end
  end
end
