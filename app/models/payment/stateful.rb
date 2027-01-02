module Payment::Stateful
  extend ActiveSupport::Concern

  InvalidTransition = Class.new(StandardError)

  TRANSITIONS = {
    "pending" => %w[ authenticating captured failed ],
    "authenticating" => %w[ authenticated captured failed ],
    "authenticated" => %w[ captured failed ],
    "captured" => [],
    "failed" => []
  }.freeze

  included do
    # Without the enum's own methods, because captured! would skip the transitions and the lock.
    enum :state, TRANSITIONS.keys.index_by(&:itself), instance_methods: false, scopes: false, validate: true
  end

  TRANSITIONS.each_key do |name|
    define_method(:"#{name}?") { state == name }
  end

  private
    def transition_to!(new_state, at: clock.now, **attributes)
      raise InvalidTransition, "#{state} -> #{new_state}" unless TRANSITIONS.fetch(state).include?(new_state)

      previous = state
      update!(state: new_state, **attributes)
      record("state_changed", at:, from: previous, to: new_state)
    end
end
