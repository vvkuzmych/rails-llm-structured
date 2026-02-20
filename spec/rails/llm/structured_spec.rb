# frozen_string_literal: true

RSpec.describe Rails::Llm::Structured do
  it "has a version number" do
    expect(Rails::Llm::Structured::VERSION).not_to be nil
  end
  
  it "defines Error class" do
    expect(Rails::Llm::Structured::Error).to be < StandardError
  end
  
  it "defines Base class" do
    expect(Rails::Llm::Structured::Base).to be_a(Class)
  end
  
  it "defines Schema class" do
    expect(Rails::Llm::Structured::Schema).to be_a(Class)
  end
end
