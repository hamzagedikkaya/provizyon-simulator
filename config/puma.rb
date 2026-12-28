threads_count = ENV.fetch("RAILS_MAX_THREADS", 16)
threads threads_count, threads_count

bind "tcp://#{ENV.fetch("BINDING", "127.0.0.1")}:#{ENV.fetch("PORT", 3000)}"

plugin :tmp_restart

plugin :solid_queue
solid_queue_mode :async

pidfile ENV["PIDFILE"] if ENV["PIDFILE"]
