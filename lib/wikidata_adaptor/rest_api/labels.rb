# frozen_string_literal: true

module WikidataAdaptor
  class RestApi
    # https://doc.wikimedia.org/Wikibase/master/js/rest-api/#/labels
    module Labels
      # Retrieve an Item's labels.
      #
      # @param [String] item_id The ID of the required Item.
      #
      # @return [Hash] Item's labels by language.
      def get_item_labels(item_id)
        get_json(api_url("/v1/entities/items/%s/labels", item_id))
      end

      # Retrieve an Item's label in a specific language.
      #
      # @param [String] item_id The ID of the required Item.
      # @param [String] lang_code The requested resource language.
      #
      # @return [String] Item's label in a specific language.
      def get_item_label(item_id, lang_code)
        get_json(api_url("/v1/entities/items/%s/labels/%s", item_id, lang_code))
      end

      # Retrieve an Item's label in a specific language, using Wikibase language fallback.
      #
      # NOTE: The OpenAPI spec documents that this endpoint may respond with a redirect
      # (e.g. 307/308) and a Location header. api_adaptor v0.1.0+ follows these
      # redirects.
      #
      # @param [String] item_id The ID of the required Item.
      # @param [String] lang_code The requested resource language.
      #
      # @return [String] Item's label in a specific language.
      def get_item_label_with_language_fallback(item_id, lang_code)
        get_json(api_url("/v1/entities/items/%s/labels_with_language_fallback/%s", item_id, lang_code))
      end

      # Retrieve a Property's labels.
      #
      # @param [String] property_id The ID of the required Property.
      #
      # @return [Hash] Property's labels by language.
      def get_property_labels(property_id)
        get_json(api_url("/v1/entities/properties/%s/labels", property_id))
      end

      # Retrieve a Property's label in a specific language.
      #
      # @param [String] property_id The ID of the required Property.
      # @param [String] lang_code The requested resource language.
      #
      # @return [String] Property's label in a specific language.
      def get_property_label(property_id, lang_code)
        get_json(api_url("/v1/entities/properties/%s/labels/%s", property_id, lang_code))
      end

      # Retrieve a Property's label in a specific language, using Wikibase language fallback.
      #
      # NOTE: The OpenAPI spec documents that this endpoint may respond with a redirect
      # (e.g. 307/308) and a Location header. api_adaptor v0.1.0+ follows these
      # redirects.
      #
      # @param [String] property_id The ID of the required Property.
      # @param [String] lang_code The requested resource language.
      #
      # @return [String] Property's label in a specific language.
      def get_property_label_with_language_fallback(property_id, lang_code)
        get_json(api_url("/v1/entities/properties/%s/labels_with_language_fallback/%s", property_id, lang_code))
      end

      # Replace an Item's label in a specific language.
      #
      # @param [String] item_id The ID of the Item.
      # @param [String] lang_code The language code.
      # @param [Hash] payload Label value and edit metadata.
      #
      # @return [String] The new label value.
      def put_item_label(item_id, lang_code, payload)
        put_json(api_url("/v1/entities/items/%s/labels/%s", item_id, lang_code), payload)
      end

      # Replace a Property's label in a specific language.
      #
      # @param [String] property_id The ID of the Property.
      # @param [String] lang_code The language code.
      # @param [Hash] payload Label value and edit metadata.
      #
      # @return [String] The new label value.
      def put_property_label(property_id, lang_code, payload)
        put_json(api_url("/v1/entities/properties/%s/labels/%s", property_id, lang_code), payload)
      end

      # Apply JSON Patch operations to an Item's labels.
      #
      # @param [String] item_id The ID of the Item.
      # @param [Hash] payload JSON Patch operations and edit metadata.
      #
      # @return [Hash] The updated labels.
      def patch_item_labels(item_id, payload)
        patch_json(api_url("/v1/entities/items/%s/labels", item_id), payload)
      end

      # Apply JSON Patch operations to a Property's labels.
      #
      # @param [String] property_id The ID of the Property.
      # @param [Hash] payload JSON Patch operations and edit metadata.
      #
      # @return [Hash] The updated labels.
      def patch_property_labels(property_id, payload)
        patch_json(api_url("/v1/entities/properties/%s/labels", property_id), payload)
      end

      # Delete an Item's label in a specific language.
      #
      # @param [String] item_id The ID of the Item.
      # @param [String] lang_code The language code.
      # @param [Hash] payload Edit metadata (comment).
      #
      # @return [String] Confirmation message.
      def delete_item_label(item_id, lang_code, payload)
        delete_json(api_url("/v1/entities/items/%s/labels/%s", item_id, lang_code), payload)
      end

      # Delete a Property's label in a specific language.
      #
      # @param [String] property_id The ID of the Property.
      # @param [String] lang_code The language code.
      # @param [Hash] payload Edit metadata (comment).
      #
      # @return [String] Confirmation message.
      def delete_property_label(property_id, lang_code, payload)
        delete_json(api_url("/v1/entities/properties/%s/labels/%s", property_id, lang_code), payload)
      end
    end
  end
end
