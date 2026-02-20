# frozen_string_literal: true

require_relative "lib/rails/llm/structured/version"

Gem::Specification.new do |spec|
  spec.name = "rails-llm-structured"
  spec.version = Rails::Llm::Structured::VERSION
  spec.authors = ["Volodymyr Kuzmych"]
  spec.email = ["44097750+vvkuzmych@users.noreply.github.com"]

  spec.summary = "Rails DSL for LLM structured outputs"
  spec.description = "Simple and powerful way to work with LLM structured outputs in Rails. Supports OpenAI and Anthropic with automatic validation, caching, and Rails integration."
  spec.homepage = "https://github.com/vvkuzmych/rails-llm-structured"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/vvkuzmych/rails-llm-structured"
  spec.metadata["changelog_uri"] = "https://github.com/vvkuzmych/rails-llm-structured/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Runtime dependencies
  spec.add_dependency "ruby-openai", "~> 6.0"
  spec.add_dependency "activesupport", ">= 6.0"
  
  # Development dependencies
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "vcr", "~> 6.0"
  spec.add_development_dependency "webmock", "~> 3.0"
  spec.add_development_dependency "rake", "~> 13.0"
end
