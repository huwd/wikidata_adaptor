# frozen_string_literal: true

require "spec_helper"

RSpec.describe WikidataAdaptor::CaptchaRequired do
  let(:body) do
    {
      "code" => "captcha-required",
      "message" => "A valid CAPTCHA solution is required to perform this edit",
      "context" => { "captcha" => { "type" => "hcaptcha", "error" => "missing-token" } }
    }
  end
  let(:forbidden) { ApiAdaptor::HTTPForbidden.new(403, "URL: https://test.test", body, body.to_json) }

  it "is a 403, so code that rescues HTTPForbidden still catches it" do
    expect(described_class.ancestors).to include(ApiAdaptor::HTTPForbidden)
  end

  describe ".raised_for?" do
    it "is true for a 403 whose body has code captcha-required" do
      expect(described_class.raised_for?(forbidden)).to be(true)
    end

    it "is false for a 403 with another code" do
      other = ApiAdaptor::HTTPForbidden.new(403, nil, { "code" => "permission-denied" })
      expect(described_class.raised_for?(other)).to be(false)
    end

    it "is false for a 403 whose body has no code" do
      expect(described_class.raised_for?(ApiAdaptor::HTTPForbidden.new(403, nil, {}))).to be(false)
    end

    it "is false for a 403 whose body was not JSON" do
      expect(described_class.raised_for?(ApiAdaptor::HTTPForbidden.new(403, nil, nil, "Forbidden"))).to be(false)
    end

    it "is false for a 403 whose body is JSON but not an object" do
      expect(described_class.raised_for?(ApiAdaptor::HTTPForbidden.new(403, nil, ["captcha-required"]))).to be(false)
    end
  end

  describe ".from" do
    subject(:error) { described_class.from(forbidden) }

    it "keeps the status, message, parsed body and raw body" do
      expect([error.code, error.message, error.error_details, error.http_body])
        .to eq([403, "URL: https://test.test", body, body.to_json])
    end
  end

  describe "#captcha_error" do
    def error_with(context)
      described_class.new(403, nil, { "code" => "captcha-required", "context" => context })
    end

    it "is the reason Wikidata gives in context.captcha.error" do
      expect(described_class.from(forbidden).captcha_error).to eq("missing-token")
    end

    it "is nil when the body gives no context" do
      expect(described_class.new(403, nil, { "code" => "captcha-required" }).captcha_error).to be_nil
    end

    it "is nil when the context has no captcha, or the captcha no error" do
      expect([error_with({}), error_with({ "captcha" => {} })].map(&:captcha_error)).to eq([nil, nil])
    end

    it "is nil when the context or captcha is not an object" do
      expect([error_with("text"), error_with({ "captcha" => "hcaptcha" })].map(&:captcha_error)).to eq([nil, nil])
    end
  end
end
