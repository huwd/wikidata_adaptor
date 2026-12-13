# frozen_string_literal: true

require "spec_helper"
require "support/property_helper"

# Described with a string rather than a class, so that mutant, which picks
# specs by the class or method they describe, keeps using the example
# specs; these properties are slower, and draw new cases with each seed.
#
# Rantly runs each property_of block on its own generator object, where
# these helper methods cannot be seen. So each example takes the procs it
# needs into locals first, and the block runs them with call(...).
RSpec.describe "Property: request URL building", :property do
  let(:endpoint) { "https://test.test/w/rest.php/wikibase" }
  let(:api) { WikidataAdaptor::RestApi.new(endpoint) }

  # Characters that need escaping, or are easy to mishandle, in a URL,
  # alongside plain ones.
  def tricky_text(min_length)
    tricky = ["Q", "4", "a", " ", "&", "=", "?", "#", "/", "\\", ".", "%", "+", ";", ":", "@", "~", "é", "漢", "🙂"]
    proc { array(range(min_length, 8)) { choose(*tricky) }.join }
  end

  # The URL get_json would have been called with.
  def requested_url
    url = nil
    allow(api).to receive(:get_json) { |requested| url = requested }
    yield
    url
  end

  it "puts any ID in exactly one path segment, which decodes back to it" do
    text = tricky_text(1)
    property_of { call(text) }.check do |id|
      next if [".", ".."].include?(id)

      uri = URI.parse(requested_url { api.get_item_labels(id) })
      segments = uri.path.delete_prefix(URI.parse(endpoint).path).split("/", -1)

      expect(segments.length).to eq(6)
      expect(URI.decode_uri_component(segments[4])).to eq(id)
      expect([uri.query, uri.fragment]).to eq([nil, nil])
    end
  end

  it "refuses an ID only when it is empty, \".\" or \"..\"" do
    text = tricky_text(0)

    property_of { call(text) }.check do |id|
      call = -> { requested_url { api.get_item_labels(id) } }

      if ["", ".", ".."].include?(id)
        expect(&call).to raise_error(ArgumentError)
      else
        expect(&call).not_to raise_error
      end
    end
  end

  it "sends search text and language as given, whatever they contain" do
    text = tricky_text(0)

    property_of { [call(text), call(text), range(1, 50), range(0, 500)] }.check do |query, lang, limit, offset|
      uri = URI.parse(requested_url { api.search_items(query, lang, limit: limit, offset: offset) })

      expect(uri.path).to end_with("/v0/search/items")
      expect(URI.decode_www_form(uri.query))
        .to eq([["q", query], ["lang", lang], ["limit", limit.to_s], ["offset", offset.to_s]])
    end
  end

  it "sends a statement property filter as given, whatever it contains" do
    text = tricky_text(0)

    property_of { call(text) }.check do |property|
      uri = URI.parse(requested_url { api.get_item_statements("Q42", property: property) })

      expect(uri.path).to end_with("/items/Q42/statements")
      expect(URI.decode_www_form(uri.query)).to eq([["property", property]])
    end
  end
end
