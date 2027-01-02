# Threads need to see each other's data, so these specs commit and clean up afterwards.
module CommittedData
  KEPT = %w[ schema_migrations ar_internal_metadata solid_queue_processes ].freeze

  # A worker may be in the middle of a job. Waiting for it could end in a deadlock, which the worker would not survive.
  def self.clear
    connection = ActiveRecord::Base.connection
    tables = (connection.tables - KEPT).map { |name| connection.quote_table_name(name) }.join(", ")
    connection.transaction do
      connection.execute("LOCK TABLE #{tables} IN ACCESS EXCLUSIVE MODE NOWAIT")
      connection.execute("TRUNCATE #{tables}")
    end
  rescue ActiveRecord::LockWaitTimeout
    sleep 0.01
    retry
  end
end

RSpec.configure do |config|
  config.define_derived_metadata(file_path: %r{/spec/concurrency/}) { |metadata| metadata[:commits_data] = true }
  config.define_derived_metadata(file_path: %r{/spec/concurrency/}) { |metadata| metadata[:type] = :concurrency }

  config.before(:context, :commits_data) { self.use_transactional_tests = false if respond_to?(:use_transactional_tests=) }
  config.after(:context, :commits_data) { CommittedData.clear }
end
