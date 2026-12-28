ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)

# There is no login. Listening on other interfaces has to be a deliberate choice.
ENV["BINDING"] ||= "127.0.0.1"

require "bundler/setup"
require "bootsnap/setup"
