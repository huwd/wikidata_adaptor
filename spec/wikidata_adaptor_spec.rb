# frozen_string_literal: true

RSpec.describe WikidataAdaptor do
  it "has a version number" do
    expect(WikidataAdaptor::VERSION).not_to be_nil
  end

  describe ".rest_endpoint" do
    around do |example|
      original = ENV.fetch("WIKIBASE_REST_ENDPOINT", nil)
      example.run
    ensure
      ENV["WIKIBASE_REST_ENDPOINT"] = original
    end

    it "defaults to Wikidata's REST API" do
      ENV.delete("WIKIBASE_REST_ENDPOINT")
      expect(described_class.rest_endpoint).to eq("https://www.wikidata.org/w/rest.php/wikibase")
    end

    it "reads WIKIBASE_REST_ENDPOINT when it is set" do
      ENV["WIKIBASE_REST_ENDPOINT"] = "https://wikibase.example/w/rest.php/wikibase"
      expect(described_class.rest_endpoint).to eq("https://wikibase.example/w/rest.php/wikibase")
    end
  end

  describe ".rest_api" do
    it "returns a client for the configured endpoint" do
      allow(described_class).to receive(:rest_endpoint).and_return("https://wikibase.example/w/rest.php/wikibase")
      stub_request(:get, "https://wikibase.example/w/rest.php/wikibase/v1/entities/items/Q42").to_return(body: "{}")

      expect(described_class.rest_api).to be_a(WikidataAdaptor::RestApi)
      expect(described_class.rest_api.get_item("Q42").parsed_content).to eq({})
    end
  end
end
