# WikidataAdaptor

[![CI](https://github.com/huwd/wikidata_adaptor/actions/workflows/ci.yml/badge.svg)](https://github.com/huwd/wikidata_adaptor/actions/workflows/ci.yml)
[![Documentation](https://github.com/huwd/wikidata_adaptor/actions/workflows/docs.yml/badge.svg)](https://github.com/huwd/wikidata_adaptor/actions/workflows/docs.yml)

A Ruby gem providing a clean, well-documented interface to the [Wikibase REST API](https://doc.wikimedia.org/Wikibase/master/js/rest-api/). Interact with Wikidata and other Wikibase instances to read and write structured data.

## Features

- **100% API coverage** - All 65 endpoints from Wikibase REST API v1.4
- **Fully documented** - 100% YARD documentation coverage
- **Well-tested** - Comprehensive unit and integration test suites
- **Structured JSON responses** - Consistent response shapes from the API
- **Test helpers included** - WebMock stubs for easy testing in your applications

Supported operations:
- **Items & Properties** - Create, read, update (GET, POST, PATCH)
- **Labels** - Multi-language labels with fallback support (GET, PUT, PATCH, DELETE)
- **Descriptions** - Multi-language descriptions (GET, PUT, PATCH, DELETE)
- **Aliases** - Alternative names in multiple languages (GET, POST, PATCH)
- **Statements** - Claims and references (GET, POST, PUT, PATCH, DELETE)
- **Sitelinks** - Links to related wiki pages (GET, PUT, PATCH, DELETE)
- **Search** - Full-text search and autocomplete suggestions

## Installation

Add this line to your application's Gemfile:

```ruby
gem "wikidata_adaptor"
```

Then execute:

```bash
bundle install
```

Or install directly:

```bash
gem install wikidata_adaptor
```

## Quick Start

```ruby
require "wikidata_adaptor"

# Create a client
client = WikidataAdaptor.rest_api

# Get an item (Douglas Adams - Q42)
item = client.get_item("Q42")
puts item["labels"]["en"]  # => "Douglas Adams"

# Get labels in a specific language
labels = client.get_item_labels("Q42")
puts labels["en"]  # => "Douglas Adams"
puts labels["fr"]  # => "Douglas Adams"

# Search for items
results = client.search_items("Douglas Adams")
results.each do |result|
  puts "#{result['id']}: #{result['label']}"
end
```

## Documentation

- **[API Documentation](https://huwd.github.io/wikidata_adaptor/)** - Full YARD documentation
- **[Wikibase REST API Reference](https://doc.wikimedia.org/Wikibase/master/js/rest-api/)** - Official API docs
- **[CHANGELOG](CHANGELOG.md)** - Version history and changes

## Identifying your application

Every request sends a `User-Agent` that names your application, then
`wikidata_adaptor` and `api_adaptor`:

```text
FamilyTree/3.1.0 (me@example.org) wikidata_adaptor/2.1.0 api_adaptor/2.2.0
```

Wikimedia's [User-Agent policy](https://meta.wikimedia.org/wiki/User-Agent_policy)
asks for this: a descriptive name, a version and a way to contact you,
followed by the library. Wikimedia may block clients with generic user
agents without notice.

Set your application's details once, at startup:

```ruby
ApiAdaptor.configure do |config|
  config.app_name = "FamilyTree"
  config.app_version = "3.1.0"
  config.app_contact = "me@example.org" # an email address or URL
end
```

or in the environment, as `APP_NAME`, `APP_VERSION` and `APP_CONTACT`. Any
detail left unset is left out of the header, and api_adaptor warns once on
stderr. To raise an error instead, set `config.strict_user_agent = true`;
see [api_adaptor's User-Agent
documentation](https://github.com/huwd/api_adaptor#user-agent).

## Usage

### Reading Data

```ruby
# Get an item with all its data
item = client.get_item("Q42")

# Get specific language label
label = client.get_item_label("Q42", "en")

# Get label with language fallback
label = client.get_item_label_with_language_fallback("Q42", "en-gb")

# Get descriptions
desc = client.get_item_description("Q42", "en")

# Get aliases
aliases = client.get_item_aliases("Q42")

# Get statements (claims)
statements = client.get_item_statements("Q42")

# Filter statements by property
statements = client.get_item_statements("Q42", property: "P31")  # instance of
```

### Search

```ruby
# Full-text search
results = client.search_items("Albert Einstein")

# Autocomplete suggestions
suggestions = client.suggest_items("Einst")

# Search properties
properties = client.search_properties("instance of")
```

### Writing Data (requires authentication)

```ruby
# An authenticated REST API client, with a bearer token
client = WikidataAdaptor::RestApi.new(
  "https://www.wikidata.org/w/rest.php/wikibase",
  bearer_token: "your_oauth_token"
)

# Create a new item
new_item = client.post_item({
  item: {
    labels: { en: "My New Item" },
    descriptions: { en: "A test item" }
  },
  comment: "Creating test item"
})

# Update a label
client.put_item_label("Q42", "en", {
  label: "Douglas Noël Adams",
  comment: "Adding middle name"
})

# Add a statement
client.post_item_statement("Q42", {
  statement: {
    property: { id: "P31" },
    value: { content: "Q5", type: "item" }
  },
  comment: "Adding instance of human"
})

# Delete a label
client.delete_item_label("Q42", "en", {
  comment: "Removing English label"
})
```

#### Accounts that can edit through the API

Since 1 December 2026, Wikidata has asked for an hCaptcha on edits made
through the API by accounts without the `skipcaptcha` right
([Wikidata:REST API](https://www.wikidata.org/wiki/Wikidata:REST_API),
[Wikimedia's hCaptcha page](https://www.mediawiki.org/wiki/Product_Safety_and_Integrity/hCaptcha)).
A bearer token is still needed, but it is not enough on its own. Reads
are not affected.

Wikimedia describes the requirement as applying to accounts that are not
autoconfirmed. But two conditions apply "regardless of which user groups
you have", so even an account whose groups grant `skipcaptcha` can be
challenged:

- it has fewer than 10 local edits on Wikidata
- it has made no edits for a long time, which Wikimedia does not
  specify. Making an edit restores the exemption. API edits are the ones
  being challenged, so make that edit through the Wikidata website.

For unattended edits, use a bot account. Accounts with the `bot` right
are currently exempt, including from the edit-count rule; to get it,
see [Wikidata:Requests for permissions/Bot](https://www.wikidata.org/wiki/Wikidata:Requests_for_permissions/Bot).
A bot still on trial should ask for the bot group, or ask stewards for
the global CAPTCHA exemptions group. Questions about the requirement go
to [its talk page](https://www.mediawiki.org/wiki/Talk:Product_Safety_and_Integrity/hCaptcha).

When Wikidata wants a CAPTCHA, the REST API answers a write with HTTP
403 and `code: "captcha-required"`, and every write method raises
`WikidataAdaptor::CaptchaRequired`:

```ruby
begin
  client.post_item(payload)
rescue WikidataAdaptor::CaptchaRequired => e
  logger.warn("Wikidata wants a CAPTCHA (#{e.captcha_error}); pausing edits")
end
```

`captcha_error` is Wikidata's reason, from `context.captcha.error` in
the response, such as `missing-token` or `forceshowcaptcha`; it is
worth logging. `CaptchaRequired` is an `ApiAdaptor::HTTPForbidden`, so
code that already rescues that still catches it, and any other 403 is
raised as before.

Sending the same request again will be refused again. Fix the account
first, by making an edit on the website after a long gap or by editing
from a bot account, and then retry. This gem does not solve or get
around CAPTCHAs. Wikimedia's hCaptcha page explains how tools used
interactively by people can ask them to complete one.

To check an account before a batch of edits, ask Wikidata's Action API
for its rights, sending the same bearer token, and look for
`skipcaptcha` in `query.userinfo.rights`. The rights it lists take the
edit-count and inactivity conditions into account, so this catches an
account that its groups alone would exempt:

```text
https://www.wikidata.org/w/api.php?action=query&meta=userinfo&uiprop=rights&format=json
```

This gem wraps only the REST API, so it does not make that request for
you.

### Using Different Wikibase Instances

By default, the gem connects to Wikidata. To use a different Wikibase instance:

```ruby
ENV["WIKIBASE_REST_ENDPOINT"] = "https://your-wikibase.org/w/rest.php/wikibase"
client = WikidataAdaptor.rest_api
```

### Test Helpers

The gem includes WebMock test helpers for easy testing:

```ruby
require "wikidata_adaptor/test_helpers/rest_api"

RSpec.describe MyClass do
  include WikidataAdaptor::TestHelpers::RestApi

  it "fetches an item" do
    stub_get_item("Q42")  # Stubs the API call

    result = MyClass.fetch_item("Q42")
    expect(result["labels"]["en"]).to eq("Douglas Adams")
  end
end
```

See the [test helpers documentation](https://huwd.github.io/wikidata_adaptor/WikidataAdaptor/TestHelpers/RestApi.html) for all available stubs.

## Development

After checking out the repository:

```bash
# Install dependencies
bundle install

# Run tests
bundle exec rake           # Run all tests + RuboCop
bundle exec rspec          # Run unit tests only
bundle exec rubocop        # Run linter only

# Generate documentation
bundle exec rake yard

# Run integration tests (requires Docker)
./script/integration-up    # Start Wikibase instance
./script/integration-test  # Run integration tests
./script/integration-down  # Stop Wikibase instance
```

### Releasing

A release is a pull request that changes `WikidataAdaptor::VERSION`,
refreshes `Gemfile.lock` and moves the `## [Unreleased]` entries in
`CHANGELOG.md` under a new `## [X.Y.Z] - YYYY-MM-DD` heading. Merging it
starts the release:

1. CI runs every check on the merged commit on `main`. The release check
   then confirms the version changed, that `CHANGELOG.md` has its section,
   and that no `vX.Y.Z` tag exists on another commit.
2. The release job waits for a maintainer to approve it in the `release`
   environment.
3. It builds the gem and attaches it to a draft GitHub Release, with the
   version's changelog section as the notes.
4. It signs that gem with a [Sigstore](https://www.sigstore.dev/)
   attestation and pushes both to RubyGems with Trusted Publishing.
   RubyGems shows the attestation on the version's page, linking it to
   the workflow run that built it. If signing fails, nothing is pushed.
5. It publishes the GitHub Release, which creates the `vX.Y.Z` tag on the
   merged commit.

A merge that does not change the version publishes nothing, unless the
version's release failed before it was tagged. If the job fails, rerun it:
it reuses the draft's gem, skips a push RubyGems already has, and refuses to
continue if RubyGems has a different file for the version. A failure the job
cannot get past, such as a bug in the release script, is fixed in a pull
request as usual. Merging it resumes the release from the existing draft,
which keeps its original commit and gets its tag there. The [Release dry run](https://github.com/huwd/wikidata_adaptor/actions/workflows/release.yml)
workflow builds and checks the gem from any branch without publishing.
[Published versions](https://rubygems.org/gems/wikidata_adaptor/versions)

### Project Structure

```
lib/
├── wikidata_adaptor/
│   ├── rest_api.rb              # Main client class
│   ├── rest_api/                # API endpoint modules
│   │   ├── items.rb
│   │   ├── labels.rb
│   │   ├── statements.rb
│   │   └── ...
│   └── test_helpers/            # WebMock test stubs
│       └── rest_api/
│           ├── items.rb
│           ├── labels.rb
│           └── ...
spec/
├── wikidata_adaptor/rest_api/  # Unit tests
└── integration/                 # Integration tests
```

## Requirements

- Ruby >= 3.3.0
- Bundler

## Contributing

Bug reports and pull requests are welcome on [GitHub](https://github.com/huwd/wikidata_adaptor).

1. Fork the repository
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Make your changes with tests
4. Ensure all tests pass (`bundle exec rake`)
5. Commit following [commit conventions](CLAUDE.md#commit-standards)
6. Push to the branch (`git push origin my-new-feature`)
7. Create a Pull Request

Please read our [Code of Conduct](CODE_OF_CONDUCT.md) before contributing.

See [CLAUDE.md](CLAUDE.md) for detailed development guidelines including:
- Commit standards (Conventional Commits)
- Git workflow (branch/PR process)
- TDD workflow
- Testing conventions

## License

This gem is available as open source under the terms of the [MIT License](LICENSE.txt).

## Code of Conduct

Everyone interacting in the WikidataAdaptor project is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Links

- [Documentation](https://huwd.github.io/wikidata_adaptor/)
- [Source Code](https://github.com/huwd/wikidata_adaptor)
- [Issue Tracker](https://github.com/huwd/wikidata_adaptor/issues)
- [Changelog](CHANGELOG.md)
- [Wikibase REST API](https://doc.wikimedia.org/Wikibase/master/js/rest-api/)
- [Wikidata](https://www.wikidata.org/)
