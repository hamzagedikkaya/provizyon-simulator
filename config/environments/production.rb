require "active_support/core_ext/integer/time"

# Used by the Docker image. The simulator is a local tool: it is served over plain HTTP on 127.0.0.1.
Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false

  config.public_file_server.headers = { "cache-control" => "public, max-age=#{1.year.to_i}" }

  config.log_tags = [ :request_id ]
  config.logger = ActiveSupport::TaggedLogging.logger(STDOUT)
  config.log_level = :info
  config.silence_healthcheck_path = "/up"

  config.active_support.report_deprecations = false
  config.i18n.fallbacks = true
  config.active_record.dump_schema_after_migration = false
  config.active_record.attributes_for_inspect = [ :id ]

  config.hosts.push("localhost", "127.0.0.1", "[::1]")

  # The image is only used on the computer it was built on, so a key that lives as long as the container is enough.
  secret = Rails.root.join("tmp/local_secret.txt")
  secret.write(SecureRandom.hex(64)) unless ENV["SECRET_KEY_BASE"].present? || secret.exist?
  config.secret_key_base = ENV["SECRET_KEY_BASE"].presence || secret.read
end
