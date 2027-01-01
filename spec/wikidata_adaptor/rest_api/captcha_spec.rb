# frozen_string_literal: true

require "wikidata_adaptor/rest_api"
require "spec_helper"

RSpec.describe WikidataAdaptor::RestApi::Captcha do
  let(:endpoint) { "https://test.test/w/rest.php/wikibase" }
  let(:api_client) { WikidataAdaptor::RestApi.new(endpoint) }
  let(:url) { "#{endpoint}/v1/entities/items" }
  let(:captcha_body) do
    { code: "captcha-required",
      message: "A valid CAPTCHA solution is required to perform this edit",
      context: { captcha: { type: "hcaptcha", error: "missing-token" } } }
  end

  # The error a call raises, or nil.
  def error_from
    yield
    nil
  rescue StandardError => e
    e
  end

  shared_examples "a write that may need a CAPTCHA" do |method, verb|
    it "raises CaptchaRequired, with Wikidata's reason, when Wikidata asks for a CAPTCHA" do
      stub_request(verb, url).to_return(status: 403, body: captcha_body.to_json)

      expect(error_from { api_client.public_send(method, url, {}) })
        .to be_a(WikidataAdaptor::CaptchaRequired).and have_attributes(code: 403, captcha_error: "missing-token")
    end

    it "keeps the HTTPForbidden it replaces as the cause" do
      stub_request(verb, url).to_return(status: 403, body: captcha_body.to_json)

      expect(error_from { api_client.public_send(method, url, {}) }.cause).to be_a(ApiAdaptor::HTTPForbidden)
    end

    it "raises any other 403 unchanged" do
      stub_request(verb, url).to_return(status: 403, body: { code: "permission-denied" }.to_json)

      expect(error_from { api_client.public_send(method, url, {}) }.class).to be(ApiAdaptor::HTTPForbidden)
    end

    it "sends the request as given and returns its response" do
      stub_request(verb, url).with(body: { "a" => 1 }.to_json, headers: { "X-Edit" => "yes" })
                             .to_return(status: 200, body: { id: "Q1" }.to_json)

      expect(api_client.public_send(method, url, { a: 1 }, { "X-Edit" => "yes" }).parsed_content).to eq("id" => "Q1")
    end
  end

  describe "#post_json" do
    it_behaves_like "a write that may need a CAPTCHA", :post_json, :post
  end

  describe "#put_json" do
    it_behaves_like "a write that may need a CAPTCHA", :put_json, :put
  end

  describe "#patch_json" do
    it_behaves_like "a write that may need a CAPTCHA", :patch_json, :patch
  end

  describe "#delete_json" do
    it_behaves_like "a write that may need a CAPTCHA", :delete_json, :delete
  end
end
