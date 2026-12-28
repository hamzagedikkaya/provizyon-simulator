class ApplicationJob < ActiveJob::Base
  # The queue lives in the application database, so a job commits or rolls back together with the state that caused it.
  self.enqueue_after_transaction_commit = false

  retry_on ActiveRecord::Deadlocked, attempts: 5, wait: 1.second
  discard_on ActiveJob::DeserializationError

  INTERRUPTIONS = %w[ ProcessPrunedError ProcessMissingError ThreadTerminatedError ].map { |name| "SolidQueue::Processes::#{name}" }.freeze

  # Solid Queue fails the jobs of a process or a thread that died. Every job here can run twice, so they start again.
  def self.resume_interrupted
    SolidQueue::FailedExecution.find_each { |failure| failure.retry if INTERRUPTIONS.include?(failure.exception_class) }
  end
end
