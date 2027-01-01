require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "action_cable/engine"

Bundler.require(*Rails.groups)

module ProvizyonSimulator
  class Application < Rails::Application
    config.load_defaults 8.1

    config.active_record.schema_format = :sql

    config.active_job.queue_adapter = :solid_queue
    # By default the jobs of a killed process would wait for five minutes.
    config.solid_queue.process_heartbeat_interval = 10.seconds
    config.solid_queue.process_alive_threshold = 1.minute

    config.i18n.available_locales = %i[ en tr ]
    config.i18n.default_locale = :en
  end
end
