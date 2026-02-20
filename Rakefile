# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

task default: :spec

desc "Run console with gem loaded"
task :console do
  require "irb"
  require "rails/llm/structured"
  ARGV.clear
  IRB.start
end
