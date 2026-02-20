#!/usr/bin/env ruby
# Quick test script - requires OPENAI_API_KEY environment variable
#
# Usage:
#   export OPENAI_API_KEY='your-key-here'
#   ruby examples/quick_test.rb

require_relative '../lib/rails/llm/structured'

# Define a simple sentiment analyzer
class SentimentAnalyzer < Rails::Llm::Structured::Base
  model "gpt-4o-mini"
  
  system "You are a sentiment analysis expert. Analyze text objectively."
  
  structured_output do
    field :sentiment, type: :enum, values: [:positive, :negative, :neutral]
    field :confidence, type: :number, min: 0.0, max: 1.0
    field :score, type: :integer, min: 0, max: 10
    field :reasoning, type: :string
  end
  
  def analyze(text)
    call("Analyze sentiment: #{text}")
  end
end

# Test it
puts "=" * 60
puts "Rails::Llm::Structured - Quick Test"
puts "=" * 60
puts

test_texts = [
  "This is the best product I've ever used! Absolutely love it!",
  "It's okay, nothing special. Works as expected.",
  "Terrible quality. Broke after one day. Very disappointed."
]

test_texts.each_with_index do |text, i|
  puts "Test #{i + 1}:"
  puts "Text: \"#{text}\""
  puts
  
  begin
    analyzer = SentimentAnalyzer.new
    result = analyzer.analyze(text)
    
    puts "✅ Results:"
    puts "  Sentiment: #{result.sentiment}"
    puts "  Confidence: #{result.confidence}"
    puts "  Score: #{result.score}/10"
    puts "  Reasoning: #{result.reasoning}"
    puts
    puts "  Metadata:"
    puts "    Model: #{result.metadata[:model]}"
    puts "    Tokens: #{result.metadata[:tokens]}"
    puts
  rescue Rails::Llm::Structured::Error => e
    puts "❌ Error: #{e.message}"
    puts
  end
  
  puts "-" * 60
  puts
end

puts "✅ All tests completed!"
