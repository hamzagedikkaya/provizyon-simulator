source "https://rubygems.org"

ruby file: ".ruby-version"

gem "rails", "~> 8.1.4"

gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "propshaft"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "tailwindcss-rails"
gem "solid_queue"
gem "rails-i18n"
gem "bootsnap", require: false

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "rspec-rails"
  gem "i18n-tasks", require: false
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "eager_eye", require: false
  gem "rubocop-rails-omakase", require: false
end
