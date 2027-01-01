# frozen_string_literal: true

require "erb"
require_relative "version"
require_relative "captcha_required"

# Adapter for the wikibase REST API
#
# @see https://doc.wikimedia.org/Wikibase/master/js/rest-api/
module WikidataAdaptor
  # Wikidata REST API class
  class RestApi < ApiAdaptor::Base
    # Names this gem in every request's User-Agent, after the
    # application's details and before api_adaptor's.
    user_agent_product "wikidata_adaptor", VERSION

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
    require_relative "rest_api/captcha"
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
    include WikidataAdaptor::RestApi::Captcha

    private

    # The URL of an API path, with each value escaped as one segment, so
    # a caller's ID or language code cannot add segments or a query.
    #
    # @param template [String] the path, with %s where each value goes
    # @param values [Array<#to_s>] the segments, in order
    # @raise [ArgumentError] for a value of "", "." or ".."
    # @example
    #   api_url("/v1/entities/items/%s/labels/%s", "Q42", "en")
    def api_url(template, *values)
      "#{endpoint}#{format(template, *values.map { |value| path_segment(value) })}"
    end

    # Escapes value for use as one segment of a URL path, so that an ID
    # or language code from user input cannot add segments or a query and
    # reach another resource. "." and ".." cannot be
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
