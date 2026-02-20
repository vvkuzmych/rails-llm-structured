# frozen_string_literal: true

require_relative "structured/version"
require_relative "structured/schema"
require_relative "structured/client"
require_relative "structured/response"
require_relative "structured/base"

module Rails
  module Llm
    module Structured
      class Error < StandardError; end
    end
  end
end
