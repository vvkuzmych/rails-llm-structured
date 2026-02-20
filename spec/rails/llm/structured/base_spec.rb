# frozen_string_literal: true

RSpec.describe Rails::Llm::Structured::Base do
  let(:test_class) do
    Class.new(described_class) do
      model "gpt-4o-mini"
      
      structured_output do
        field :sentiment, type: :enum, values: [:positive, :negative]
        field :score, type: :integer, min: 0, max: 10
      end
    end
  end
  
  describe ".model" do
    it "sets model name" do
      expect(test_class.model_name).to eq("gpt-4o-mini")
    end
  end
  
  describe ".structured_output" do
    it "creates schema" do
      expect(test_class.schema_definition).to be_a(Rails::Llm::Structured::Schema)
      expect(test_class.schema_definition.fields).to have_key(:sentiment)
      expect(test_class.schema_definition.fields).to have_key(:score)
    end
  end
  
  describe ".system" do
    it "sets system prompt" do
      test_class.system("You are helpful assistant")
      expect(test_class.system_prompt_text).to eq("You are helpful assistant")
    end
  end
  
  describe "#call" do
    let(:mock_client) { instance_double(Rails::Llm::Structured::Client) }
    
    before do
      allow(Rails::Llm::Structured::Client).to receive(:new).and_return(mock_client)
    end
    
    it "raises error if model not specified" do
      klass = Class.new(described_class)
      instance = klass.new
      
      expect { instance.call("test") }.to raise_error(Rails::Llm::Structured::Error, /No model/)
    end
    
    it "raises error if schema not defined" do
      klass = Class.new(described_class) do
        model "gpt-4o-mini"
      end
      instance = klass.new
      
      expect { instance.call("test") }.to raise_error(Rails::Llm::Structured::Error, /No schema/)
    end
  end
end
