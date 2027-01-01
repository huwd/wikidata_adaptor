# frozen_string_literal: true

require "wikidata_adaptor/rest_api"
require "spec_helper"

RSpec.describe WikidataAdaptor::RestApi do
  let(:endpoint) { "https://test.test/w/rest.php/wikibase" }
  let(:api_client) { described_class.new(endpoint) }

  before { stub_request(:any, /test\.test/).to_return(body: "{}") }

  describe "User-Agent" do
    let(:product) { "wikidata_adaptor/#{WikidataAdaptor::VERSION}" }
    let(:user_agent) { %r{\AWikidataSpecs/1\.0 \(specs@example\.com\) #{Regexp.escape(product)} api_adaptor/} }

    it "names wikidata_adaptor after the application and before api_adaptor" do
      expect(described_class.user_agent_products).to eq([product])
    end

    it "sends it on requests" do
      stub = stub_request(:get, "#{endpoint}/v1/entities/items/Q42")
             .with(headers: { "User-Agent" => user_agent })
             .to_return(status: 200, body: "{}")

      api_client.get_item("Q42")

      expect(stub).to have_been_requested
    end
  end

  describe "path segments" do
    it "escapes a language code, so it cannot reach another resource" do
      api_client.get_item_label("Q1", "../../Q2/labels/en")

      expect(a_request(:get, "#{endpoint}/v1/entities/items/Q1/labels/..%2F..%2FQ2%2Flabels%2Fen")).to have_been_made
    end

    it "escapes a statement ID, so it cannot reach another resource" do
      api_client.delete_statement("../entities/items/Q2/statements/x", {})

      expect(a_request(:delete, "#{endpoint}/v1/statements/..%2Fentities%2Fitems%2FQ2%2Fstatements%2Fx")).to have_been_made
    end

    it "escapes an item ID the same way, so it cannot reach another item" do
      api_client.get_item_label("Q1/../Q2 x", "en")

      expect(a_request(:get, "#{endpoint}/v1/entities/items/Q1%2F..%2FQ2%20x/labels/en")).to have_been_made
    end

    it "refuses an item ID of \"..\"" do
      expect { api_client.get_item("..") }.to raise_error(ArgumentError, /path segment/)
    end

    it "escapes spaces as %20, not +" do
      api_client.get_item_label("Q1", "en gb")

      expect(a_request(:get, "#{endpoint}/v1/entities/items/Q1/labels/en%20gb")).to have_been_made
    end

    [".", "..", ""].each do |segment|
      it "refuses #{segment.inspect}, which would change the path" do
        expect { api_client.get_item_label("Q1", segment) }
          .to raise_error(ArgumentError, "#{segment.inspect} is not a valid path segment")
        expect(a_request(:any, /test\.test/)).not_to have_been_made
      end
    end

    it "refuses \"..\" given as a Symbol, as it would as a String" do
      expect { api_client.get_item_label("Q1", :"..") }
        .to raise_error(ArgumentError, '".." is not a valid path segment')
    end

    it "accepts an ID that is not a String" do
      api_client.get_item(42)

      expect(a_request(:get, "#{endpoint}/v1/entities/items/42")).to have_been_made
    end
  end

  describe "search query strings" do
    it "puts the query in the URL, where the log records it" do
      log = StringIO.new
      client = described_class.new(endpoint, logger: Logger.new(log))

      client.search_items("a b&c", "en")

      expect(a_request(:get, "#{endpoint}/v0/search/items?q=a+b%26c&lang=en&limit=10&offset=0")).to have_been_made
      expect(log.string).to include("q=a+b%26c")
    end
  end
end
