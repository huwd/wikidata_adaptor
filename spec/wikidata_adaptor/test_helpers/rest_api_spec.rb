# frozen_string_literal: true

require "wikidata_adaptor/rest_api"
require "wikidata_adaptor/test_helpers/rest_api"
require "spec_helper"

RSpec.describe WikidataAdaptor::TestHelpers::RestApi do
  include described_class

  let(:api_client) { WikidataAdaptor::RestApi.new(WikidataAdaptor::TestHelpers::RestApi::WIKIBASE_REST_ENDPOINT) }

  describe "#stub_rest_api_request" do
    it "returns a Hash body as JSON, keeping keys whose value is nil" do
      stub_rest_api_request(:get, "/v1/entities/items/Q42", response_body: { "id" => "Q42", "description" => nil })

      expect(api_client.get_item("Q42").parsed_content).to eq("id" => "Q42", "description" => nil)
    end

    it "returns an Array body as JSON" do
      stub_rest_api_request(:get, "/v1/entities/items/Q42/aliases/en", response_body: ["Douglas Adams"])

      expect(api_client.get_item_alias("Q42", "en").parsed_content).to eq(["Douglas Adams"])
    end

    it "returns a String body unchanged" do
      stub_rest_api_request(:get, "/v1/entities/items/Q42/labels/en", response_body: '"Douglas Adams"')

      expect(api_client.get_item_label("Q42", "en").raw_response_body).to eq('"Douglas Adams"')
    end

    it "matches only requests that meet the with: criteria" do
      stub_rest_api_request(:post, "/v1/entities/items/Q42/aliases/en", with: { body: { "aliases" => ["DA"] }.to_json },
                                                                        response_body: ["DA"])

      expect(api_client.post_item_aliases("Q42", "en", { "aliases" => ["DA"] }).parsed_content).to eq(["DA"])
      expect { api_client.post_item_aliases("Q42", "en", { "aliases" => ["other"] }) }
        .to raise_error(WebMock::NetConnectNotAllowedError)
    end

    it "takes no session option, which the client has never sent" do
      expect { stub_rest_api_request(:get, "/v1/entities/items/Q42", session: "token") }
        .to raise_error(ArgumentError, /unknown keyword: :session/)
    end
  end
end
