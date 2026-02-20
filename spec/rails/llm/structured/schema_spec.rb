# frozen_string_literal: true

RSpec.describe Rails::Llm::Structured::Schema do
  describe "#initialize" do
    it "creates schema with fields" do
      schema = described_class.new do
        field :name, type: :string
        field :age, type: :integer
      end
      
      expect(schema.fields).to have_key(:name)
      expect(schema.fields).to have_key(:age)
    end
  end
  
  describe "#to_json_schema" do
    it "converts to OpenAI JSON schema format" do
      schema = described_class.new do
        field :summary, type: :string
        field :score, type: :integer, min: 0, max: 10
      end
      
      json_schema = schema.to_json_schema
      
      expect(json_schema[:type]).to eq("json_schema")
      expect(json_schema[:json_schema][:schema][:type]).to eq("object")
      expect(json_schema[:json_schema][:schema][:properties]).to have_key(:summary)
      expect(json_schema[:json_schema][:schema][:properties]).to have_key(:score)
    end
  end
  
  describe "#validate!" do
    let(:schema) do
      described_class.new do
        field :name, type: :string
        field :age, type: :integer, min: 0, max: 120
        field :status, type: :enum, values: [:active, :inactive]
      end
    end
    
    it "validates correct data" do
      data = { "name" => "John", "age" => 30, "status" => "active" }
      
      expect { schema.validate!(data) }.not_to raise_error
    end
    
    it "raises error for invalid type" do
      data = { "name" => 123, "age" => 30, "status" => "active" }
      
      expect { schema.validate!(data) }.to raise_error(Rails::Llm::Structured::Error)
    end
    
    it "raises error for out of range value" do
      data = { "name" => "John", "age" => 150, "status" => "active" }
      
      expect { schema.validate!(data) }.to raise_error(Rails::Llm::Structured::Error)
    end
    
    it "raises error for invalid enum value" do
      data = { "name" => "John", "age" => 30, "status" => "unknown" }
      
      expect { schema.validate!(data) }.to raise_error(Rails::Llm::Structured::Error)
    end
  end
end
