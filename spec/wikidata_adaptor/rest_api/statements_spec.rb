# frozen_string_literal: true

require "wikidata_adaptor/rest_api"
require "wikidata_adaptor/test_helpers/rest_api"
require "spec_helper"

RSpec.describe WikidataAdaptor::RestApi::Statements do
  include WikidataAdaptor::TestHelpers::RestApi

  let(:endpoint) { "https://test.test/w/rest.php/wikibase" }
  let(:api_client) { WikidataAdaptor::RestApi.new(endpoint) }
  let(:item_id) { "Q42" }
  let(:property_id) { "P31" }
  let(:statement_id) { "Q42$F078E5B3-F9A8-480E-B7AC-D97778CBBEF9" }

  describe "#get_item_statements" do
    it "filters by property, escaping it in the query" do
      stub_request(:get, "#{endpoint}/v1/entities/items/Q42/statements?property=P31%26x").to_return(body: "{}")

      expect(api_client.get_item_statements(item_id, property: "P31&x").parsed_content).to eq({})
    end

    it "gets all the statements related to an item identified by item_id" do
      stub_get_item_statements(item_id)
      expect(api_client.get_item_statements(item_id).parsed_content.keys)
        .to eq(
          %w[additionalProp1]
        )
    end

    it "has a test helper that allows you to submit your own response to test" do
      stub_get_item_statements(item_id, { "foo" => "bar" })
      expect(api_client.get_item_statements(item_id).parsed_content)
        .to eq({
                 "foo" => "bar"
               })
    end
  end

  describe "#get_item_statement" do
    it "returns a specific statement by item_id and statement_id" do
      stub_get_item_statement(item_id, statement_id)
      expect(api_client.get_item_statement(item_id, statement_id).parsed_content)
        .to eq({
                 "id" => statement_id.to_s,
                 "rank" => "normal",
                 "property" => {
                   "id" => "P92",
                   "data-type" => "string"
                 },
                 "value" => {
                   "content" => "I am a goat",
                   "type" => "value"
                 },
                 "qualifiers" => [],
                 "references" => []
               })
    end
  end

  describe "#post_item_statement" do
    let(:payload) do
      {
        "statement" => {
          "property" => { "id" => "P92" },
          "value" => { "type" => "value", "content" => "I am a goat" }
        },
        "comment" => "Add statement"
      }
    end

    it "creates a new statement on an item" do
      stub_post_item_statement(item_id, payload)
      response = api_client.post_item_statement(item_id, payload).parsed_content
      expect(response).to include(
        "id" => "Q42$6403c562-401a-2b26-85cc-8327801145e1",
        "rank" => "normal"
      )
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_post_item_statement_unexpected_error(item_id, payload)
      expect { api_client.post_item_statement(item_id, payload) }.to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end

  describe "#get_statement" do
    it "returns a specific statement by statement_id" do
      stub_get_statement(statement_id)
      expect(api_client.get_statement(statement_id).parsed_content)
        .to eq({
                 "id" => statement_id.to_s,
                 "rank" => "normal",
                 "property" => {
                   "id" => "P92",
                   "data-type" => "string"
                 },
                 "value" => {
                   "content" => "I am a goat",
                   "type" => "value"
                 },
                 "qualifiers" => [],
                 "references" => []
               })
    end
  end

  describe "#get_property_statements" do
    it "gets all the statements related to a property identified by property_id" do
      stub_get_property_statements(property_id, { "P31" => [] })
      expect(api_client.get_property_statements(property_id).parsed_content)
        .to eq({ "P31" => [] })
    end
  end

  describe "#get_property_statement" do
    let(:property_statement_id) { "P31$11111111-2222-3333-4444-555555555555" }

    it "returns a specific statement by property_id and statement_id" do
      stub_get_property_statement(property_id, property_statement_id)
      expect(api_client.get_property_statement(property_id, property_statement_id).parsed_content)
        .to eq({
                 "id" => property_statement_id.to_s,
                 "rank" => "normal",
                 "property" => {
                   "id" => property_id.to_s,
                   "data-type" => "wikibase-item"
                 },
                 "value" => {
                   "content" => "Q5",
                   "type" => "value"
                 },
                 "qualifiers" => [],
                 "references" => []
               })
    end
  end

  describe "#post_property_statement" do
    let(:payload) do
      {
        "statement" => {
          "property" => { "id" => property_id },
          "value" => { "type" => "value", "content" => "Q5" }
        },
        "comment" => "Add statement"
      }
    end

    it "creates a new statement on a property" do
      stub_post_property_statement(property_id, payload)
      response = api_client.post_property_statement(property_id, payload).parsed_content
      expect(response).to include(
        "id" => "P31$11111111-2222-3333-4444-555555555555",
        "rank" => "normal"
      )
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_post_property_statement_unexpected_error(property_id, payload)
      expect { api_client.post_property_statement(property_id, payload) }.to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end

  describe "#put_item_statement" do
    let(:payload) do
      {
        "statement" => {
          "property" => { "id" => "P92" },
          "value" => { "type" => "value", "content" => "Updated goat" }
        },
        "comment" => "Replace statement"
      }
    end

    it "replaces a statement on an item" do
      stub_put_item_statement(item_id, statement_id, payload)
      response = api_client.put_item_statement(item_id, statement_id, payload).parsed_content
      expect(response).to include("id" => statement_id, "rank" => "normal")
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_put_item_statement_unexpected_error(item_id, statement_id, payload)
      expect { api_client.put_item_statement(item_id, statement_id, payload) }
        .to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end

  describe "#put_property_statement" do
    let(:property_statement_id) { "P31$11111111-2222-3333-4444-555555555555" }
    let(:payload) do
      {
        "statement" => {
          "property" => { "id" => property_id },
          "value" => { "type" => "value", "content" => "Q42" }
        },
        "comment" => "Replace statement"
      }
    end

    it "replaces a statement on a property" do
      stub_put_property_statement(property_id, property_statement_id, payload)
      response = api_client.put_property_statement(property_id, property_statement_id, payload).parsed_content
      expect(response).to include("id" => property_statement_id, "rank" => "normal")
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_put_property_statement_unexpected_error(property_id, property_statement_id, payload)
      expect { api_client.put_property_statement(property_id, property_statement_id, payload) }
        .to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end

  describe "#put_statement" do
    let(:payload) do
      {
        "statement" => {
          "property" => { "id" => "P92" },
          "value" => { "type" => "value", "content" => "Updated goat" }
        },
        "comment" => "Replace statement"
      }
    end

    it "replaces a statement by statement_id" do
      stub_put_statement(statement_id, payload)
      response = api_client.put_statement(statement_id, payload).parsed_content
      expect(response).to include("id" => statement_id, "rank" => "normal")
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_put_statement_unexpected_error(statement_id, payload)
      expect { api_client.put_statement(statement_id, payload) }
        .to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end

  describe "#patch_item_statement" do
    let(:payload) do
      {
        "patch" => [{ "op" => "replace", "path" => "/value/content", "value" => "Patched goat" }],
        "comment" => "Patch statement"
      }
    end

    it "patches a statement on an item" do
      stub_patch_item_statement(item_id, statement_id, payload)
      response = api_client.patch_item_statement(item_id, statement_id, payload).parsed_content
      expect(response).to include("id" => statement_id, "rank" => "normal")
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_patch_item_statement_unexpected_error(item_id, statement_id, payload)
      expect { api_client.patch_item_statement(item_id, statement_id, payload) }
        .to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end

  describe "#patch_property_statement" do
    let(:property_statement_id) { "P31$11111111-2222-3333-4444-555555555555" }
    let(:payload) do
      {
        "patch" => [{ "op" => "replace", "path" => "/value/content", "value" => "Q99" }],
        "comment" => "Patch statement"
      }
    end

    it "patches a statement on a property" do
      stub_patch_property_statement(property_id, property_statement_id, payload)
      response = api_client.patch_property_statement(property_id, property_statement_id, payload).parsed_content
      expect(response).to include("id" => property_statement_id, "rank" => "normal")
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_patch_property_statement_unexpected_error(property_id, property_statement_id, payload)
      expect { api_client.patch_property_statement(property_id, property_statement_id, payload) }
        .to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end

  describe "#patch_statement" do
    let(:payload) do
      {
        "patch" => [{ "op" => "replace", "path" => "/value/content", "value" => "Patched goat" }],
        "comment" => "Patch statement"
      }
    end

    it "patches a statement by statement_id" do
      stub_patch_statement(statement_id, payload)
      response = api_client.patch_statement(statement_id, payload).parsed_content
      expect(response).to include("id" => statement_id, "rank" => "normal")
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_patch_statement_unexpected_error(statement_id, payload)
      expect { api_client.patch_statement(statement_id, payload) }
        .to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end

  describe "#delete_item_statement" do
    let(:payload) { { "comment" => "Delete statement" } }

    it "deletes a statement on an item" do
      stub_delete_item_statement(item_id, statement_id, payload)
      expect(api_client.delete_item_statement(item_id, statement_id, payload).raw_response_body)
        .to eq("Statement deleted")
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_delete_item_statement_unexpected_error(item_id, statement_id, payload)
      expect { api_client.delete_item_statement(item_id, statement_id, payload) }
        .to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end

  describe "#delete_property_statement" do
    let(:property_statement_id) { "P31$11111111-2222-3333-4444-555555555555" }
    let(:payload) { { "comment" => "Delete statement" } }

    it "deletes a statement on a property" do
      stub_delete_property_statement(property_id, property_statement_id, payload)
      expect(api_client.delete_property_statement(property_id, property_statement_id, payload).raw_response_body)
        .to eq("Statement deleted")
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_delete_property_statement_unexpected_error(property_id, property_statement_id, payload)
      expect { api_client.delete_property_statement(property_id, property_statement_id, payload) }
        .to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end

  describe "#delete_statement" do
    let(:payload) { { "comment" => "Delete statement" } }

    it "deletes a statement by statement_id" do
      stub_delete_statement(statement_id, payload)
      expect(api_client.delete_statement(statement_id, payload).raw_response_body)
        .to eq("Statement deleted")
    end

    it "raises a 500 response status if there's an unexpected error" do
      stub_delete_statement_unexpected_error(statement_id, payload)
      expect { api_client.delete_statement(statement_id, payload) }
        .to raise_error(ApiAdaptor::HTTPInternalServerError)
    end
  end
end
