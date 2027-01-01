# frozen_string_literal: true

module WikidataAdaptor
  class RestApi
    # Makes every write raise CaptchaRequired, rather than a plain
    # ApiAdaptor::HTTPForbidden, when Wikidata refuses the edit until a
    # CAPTCHA is solved. Any other error is raised unchanged.
    module Captcha
      # Performs a POST request with a JSON body.
      #
      # @see ApiAdaptor::JSONClient#post_json
      # @raise [CaptchaRequired] when Wikidata asks for a CAPTCHA
      # @return [ApiAdaptor::Response]
      def post_json(*args)
        refusing_captchas { super }
      end

      # Performs a PUT request with a JSON body.
      #
      # @see ApiAdaptor::JSONClient#put_json
      # @raise [CaptchaRequired] when Wikidata asks for a CAPTCHA
      # @return [ApiAdaptor::Response]
      def put_json(*args)
        refusing_captchas { super }
      end

      # Performs a PATCH request with a JSON body.
      #
      # @see ApiAdaptor::JSONClient#patch_json
      # @raise [CaptchaRequired] when Wikidata asks for a CAPTCHA
      # @return [ApiAdaptor::Response]
      def patch_json(*args)
        refusing_captchas { super }
      end

      # Performs a DELETE request with a JSON body.
      #
      # @see ApiAdaptor::JSONClient#delete_json
      # @raise [CaptchaRequired] when Wikidata asks for a CAPTCHA
      # @return [ApiAdaptor::Response]
      def delete_json(*args)
        refusing_captchas { super }
      end

      private

      def refusing_captchas
        yield
      rescue ApiAdaptor::HTTPForbidden => e
        raise unless CaptchaRequired.raised_for?(e)

        raise CaptchaRequired.from(e)
      end
    end
  end
end
