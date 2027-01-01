# frozen_string_literal: true

# mutant loads this file to run each mutation's specs. Coverage of those
# partial runs means nothing, and with CI set the gates below would fail
# the mutant job, so SimpleCov stays off when mutant is running.
unless defined?(Mutant)
  require "simplecov"
  SimpleCov.start do
    enable_coverage :branch
    skip %r{^/spec/}
    # SimpleCov skips hidden directories by default, which would leave
    # .github/scripts/release.rb out of the gates its specs are held to.
    remove_filter(/\A\..*/)

    # CI providers set CI to "true"; any value turns the gates on. lib has
    # few branches (8 when the gates were set), so one untested branch
    # moves the total by over 10 points: the branch gate stays at 100%.
    if ENV["CI"]
      coverage(:line) do
        minimum 99
        minimum 95, per: :file
      end
      coverage(:branch) do
        minimum 100
      end
    end
  end
end

require "wikidata_adaptor"
require "webmock/rspec"
require "uri"

if ENV["INTEGRATION"] == "1"
  # Allow connections to localhost and the host specified in WIKIBASE_REST_ENDPOINT
  allowed_hosts = ["localhost", "127.0.0.1"]
  if ENV["WIKIBASE_REST_ENDPOINT"]
    begin
      uri = URI.parse(ENV["WIKIBASE_REST_ENDPOINT"])
      allowed_hosts << uri.host if uri.host
    rescue URI::InvalidURIError
      # If the URL is invalid, just allow localhost
      warn "Warning: WIKIBASE_REST_ENDPOINT is not a valid URI: #{ENV["WIKIBASE_REST_ENDPOINT"]}"
    end
  end
  WebMock.disable_net_connect!(allow: allowed_hosts.uniq)
else
  WebMock.disable_net_connect!
end

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  # Every request names the application in its User-Agent. Fixed
  # details keep the header the same whatever APP_* the environment has,
  # and api_adaptor does not warn that they are unset.
  config.before do
    ApiAdaptor.reset_configuration!
    ApiAdaptor.configure do |c|
      c.app_name = "WikidataSpecs"
      c.app_version = "1.0"
      c.app_contact = "specs@example.com"
    end
  end

  # Exclude integration tests by default unless INTEGRATION=1 is set
  config.filter_run_excluding integration: true unless ENV["INTEGRATION"] == "1"
end
