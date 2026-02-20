# Example: Document Analyzer
# 
# This example shows how to analyze documents and extract structured information

require 'rails/llm/structured'

class DocumentAnalyzer < Rails::Llm::Structured::Base
  model "gpt-4o-mini"
  
  system "You are an expert document analyzer. Extract key information accurately."
  
  structured_output do
    field :summary, type: :string
    field :sentiment, type: :enum, values: [:positive, :negative, :neutral]
    field :score, type: :integer, min: 0, max: 10
    field :topics, type: :array, items: :string
    field :key_points, type: :array, items: :string
  end
  
  def analyze(text)
    prompt = <<~PROMPT
      Analyze the following text and provide structured output:
      
      #{text}
      
      Please extract:
      - A brief summary
      - Overall sentiment
      - Quality score (0-10)
      - Main topics discussed
      - Key points or takeaways
    PROMPT
    
    call(prompt, temperature: 0.3)
  end
end

# Usage example (requires OPENAI_API_KEY environment variable)
if __FILE__ == $0
  unless ENV['OPENAI_API_KEY']
    puts "Error: OPENAI_API_KEY environment variable not set"
    exit 1
  end
  
  sample_text = <<~TEXT
    This new smartphone is absolutely amazing! The camera quality is outstanding,
    especially in low light conditions. The battery lasts all day, and the 
    performance is incredibly smooth. The only minor downside is the price,
    which might be a bit steep for some users. Overall, I highly recommend it
    to anyone looking for a premium device.
  TEXT
  
  puts "Analyzing document..."
  puts "-" * 60
  
  analyzer = DocumentAnalyzer.new
  result = analyzer.analyze(sample_text)
  
  puts "Summary: #{result.summary}"
  puts "Sentiment: #{result.sentiment}"
  puts "Score: #{result.score}/10"
  puts "\nTopics:"
  result.topics.each { |topic| puts "  - #{topic}" }
  puts "\nKey Points:"
  result.key_points.each { |point| puts "  - #{point}" }
  
  puts "\nMetadata:"
  puts "  Model: #{result.metadata[:model]}"
  puts "  Tokens: #{result.metadata[:tokens]}"
end
