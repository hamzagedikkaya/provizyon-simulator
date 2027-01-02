module Races
  # Starts every thread at the same moment and returns what each one returned or raised. With a record, nobody gets past
  # its lock before all of them wait there. Code that does not take the lock has then read the old state.
  def race(count, over: nil)
    gate = Thread::Queue.new
    threads = Array.new(count) { |index| in_thread { gate.pop; yield index } }
    sleep 0.05 until threads.all?(&:stop?)
    over ? over.with_lock { gate.close; wait_until_blocked(count) } : gate.close
    threads.map(&:value)
  end

  # Somebody who comes while this connection holds a lock, and waits for it.
  def latecomer(&)
    in_thread(&).tap { wait_until_blocked }
  end

  # Returns as soon as that many other connections wait for a lock. Every waiting one holds a lock in its own database.
  def wait_until_blocked(count = 1)
    waiting = <<~SQL
      SELECT count(DISTINCT waiting.pid) FROM pg_locks waiting JOIN pg_locks held USING (pid)
      WHERE NOT waiting.granted AND held.database = (SELECT oid FROM pg_database WHERE datname = current_database())
    SQL
    ActiveRecord::Base.uncached do
      Timeout.timeout(10) { sleep 0.01 until ActiveRecord::Base.connection.select_value(waiting) >= count }
    end
  end

  private
    def in_thread
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection { yield }
      rescue StandardError => error
        error
      end
    end
end
