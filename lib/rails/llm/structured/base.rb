# frozen_string_literal: true

module Rails
  module Llm
    module Structured
      class Base
        class << self
          attr_accessor :model_name, :schema_definition, :system_prompt_text
          
          def model(name)
            self.model_name = name
          end
          
          def structured_output(&block)
            self.schema_definition = Schema.new(&block)
          end
          
          def system(prompt)
            self.system_prompt_text = prompt
          end
        end
        
        def initialize(client: nil)
          @client = client || Client.new
        end
        
        def call(prompt, **options)
          raise Error, "No model specified" unless self.class.model_name
          raise Error, "No schema defined" unless self.class.schema_definition
          
          messages = build_messages(prompt)
          
          raw_response = @client.chat(
            model: self.class.model_name,
            messages: messages,
            response_format: self.class.schema_definition.to_json_schema,
            temperature: options[:temperature] || 0.7,
            max_tokens: options[:max_tokens]
          )
          
          Response.new(raw_response, schema: self.class.schema_definition)
        end
        
        private
        
        def build_messages(prompt)
          messages = []
          messages << { role: "system", content: self.class.system_prompt_text } if self.class.system_prompt_text
          messages << { role: "user", content: prompt }
          messages
        end
      end
    end
  end
end
