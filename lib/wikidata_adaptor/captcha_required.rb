# frozen_string_literal: true

module WikidataAdaptor
  # Raised when Wikidata refuses an edit until a CAPTCHA is solved. Since
  # 1 December 2026, Wikidata asks for an hCaptcha on API edits from
  # accounts without the +skipcaptcha+ right, and answers with a 403
  # whose body has the code +captcha-required+.
  #
  # Sending the same request again will be refused again. Fix the
  # account first: an account with few local edits, or none for a long
  # time, can be challenged whatever its groups, and one edit through the
  # website restores the exemption after a long gap. For unattended edits,
  # use a bot account. See the README. This gem does not try to solve or
  # get around the CAPTCHA.
  #
  # It is a subclass of ApiAdaptor::HTTPForbidden, so code that rescues
  # that still catches it. The original error is its +cause+.
  #
  # @example
  #   begin
  #     client.post_item(payload)
  #   rescue WikidataAdaptor::CaptchaRequired => e
  #     logger.warn("Wikidata wants a CAPTCHA (#{e.captcha_error}); pausing edits")
  #   end
  class CaptchaRequired < ApiAdaptor::HTTPForbidden
    # The error code of Wikidata's refusal.
    CODE = "captcha-required"

    # Whether a 403 is Wikidata asking for a CAPTCHA.
    #
    # @param error [ApiAdaptor::HTTPForbidden]
    # @return [Boolean]
    def self.raised_for?(error)
      # error_details is nil when the body was not JSON, and need not be
      # an object when it was.
      Hash.try_convert(error.error_details)&.[]("code") == CODE
    end

    # A CaptchaRequired with the status, message and bodies of error.
    #
    # @param error [ApiAdaptor::HTTPForbidden]
    # @return [CaptchaRequired]
    # mutant:disable - passing error itself as the message is equivalent:
    # an exception made from another takes that one's to_s as its message.
    def self.from(error)
      new(error.code, error.message, error.error_details, error.http_body)
    end

    # Why Wikidata asked for a CAPTCHA, from +context.captcha.error+ in the
    # response, such as "missing-token" or "forceshowcaptcha". Worth
    # logging.
    #
    # @return [String, nil] nil when the response does not say
    def captcha_error
      error_details.dig("context", "captcha", "error")
    rescue TypeError
      # A context or captcha that is not an object has no reason in it.
      nil
    end
  end
end
