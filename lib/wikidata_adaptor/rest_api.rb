# frozen_string_literal: true

require "erb"

# Adapter for the wikibase REST API
#
# @see https://doc.wikimedia.org/Wikibase/master/js/rest-api/
module WikidataAdaptor
  # Wikidata REST API class
  class RestApi < ApiAdaptor::Base
    require_relative "rest_api/open_api_document"
    require_relative "rest_api/items"
    require_relative "rest_api/sitelinks"
    require_relative "rest_api/properties"
    require_relative "rest_api/labels"
    require_relative "rest_api/descriptions"
    require_relative "rest_api/aliases"
    require_relative "rest_api/statements"
    require_relative "rest_api/property_data_types"
    require_relative "rest_api/search_item"
    require_relative "rest_api/search_property"
    include WikidataAdaptor::RestApi::OpenApiDocument
    include WikidataAdaptor::RestApi::Items
    include WikidataAdaptor::RestApi::Sitelinks
    include WikidataAdaptor::RestApi::Properties
    include WikidataAdaptor::RestApi::Labels
    include WikidataAdaptor::RestApi::Descriptions
    include WikidataAdaptor::RestApi::Aliases
    include WikidataAdaptor::RestApi::Statements
    include WikidataAdaptor::RestApi::PropertyDataTypes
    include WikidataAdaptor::RestApi::SearchItem
    include WikidataAdaptor::RestApi::SearchProperty

    private

    # Escapes value for use as one segment of a URL path, so that a
    # language code or statement ID from user input cannot add segments
    # or a query and reach another resource. "." and ".." cannot be
    # escaped away, so they are refused, as is an empty segment.
    #
    # @raise [ArgumentError] for "", "." or ".."
    def path_segment(value)
      segment = value.to_s
      raise ArgumentError, "#{segment.inspect} is not a valid path segment" if ["", ".", ".."].include?(segment)

      ERB::Util.url_encode(segment)
    end
  end
end
