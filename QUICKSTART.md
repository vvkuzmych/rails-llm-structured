# Quick Start Guide 🚀

Get started with `rails-llm-structured` in 5 minutes.

## Step 1: Installation

```bash
cd /Users/vkuzm/RubymineProjects/rails-llm-structured
bundle install
```

## Step 2: Set API Key

```bash
export OPENAI_API_KEY='your-openai-api-key-here'
```

Get your API key from: https://platform.openai.com/api-keys

## Step 3: Run Example

```bash
ruby examples/quick_test.rb
```

Expected output:
```
Test 1:
Text: "This is the best product I've ever used! Absolutely love it!"

✅ Results:
  Sentiment: positive
  Confidence: 0.95
  Score: 10/10
  Reasoning: Enthusiastic language with strong positive indicators
  
  Metadata:
    Model: gpt-4o-mini
    Tokens: 85
```

## Step 4: Create Your Own

```ruby
# my_analyzer.rb
require 'rails/llm/structured'

class EmailClassifier < Rails::Llm::Structured::Base
  model "gpt-4o-mini"
  
  structured_output do
    field :category, type: :enum, values: [:spam, :important, :general]
    field :priority, type: :integer, min: 1, max: 5
    field :requires_action, type: :boolean
  end
  
  def classify(email_text)
    call("Classify this email: #{email_text}")
  end
end

# Use it
classifier = EmailClassifier.new
result = classifier.classify("URGENT: Your account will be suspended...")

puts result.category          # => :spam
puts result.priority          # => 1
puts result.requires_action   # => false
```

## Step 5: Run Tests

```bash
bundle exec rspec
```

All tests should pass ✅

## Next Steps

- Read full [README.md](README.md)
- Check [examples/](examples/) directory
- Integrate into your Rails app
- Build something awesome! 🚀

## Common Issues

### "OpenAI API key not found"
```bash
# Make sure you set the environment variable
export OPENAI_API_KEY='sk-...'

# Or pass it directly
client = Rails::Llm::Structured::Client.new(api_key: 'sk-...')
```

### "No model specified"
```ruby
# Make sure to call .model in your class
class MyAnalyzer < Rails::Llm::Structured::Base
  model "gpt-4o-mini"  # ← Add this!
  # ...
end
```

### "No schema defined"
```ruby
# Make sure to define structured_output
class MyAnalyzer < Rails::Llm::Structured::Base
  model "gpt-4o-mini"
  
  structured_output do  # ← Add this!
    field :result, type: :string
  end
end
```

## Support

- GitHub Issues: https://github.com/vvkuzmych/rails-llm-structured/issues
- Documentation: [README.md](README.md)

Happy coding! 💎
