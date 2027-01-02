module Payment::Chargeable
  AUTHENTICATED = 1
  AUTHENTICATION_REJECTED = 0

  def begin_authentication(card, decline_code: nil)
    with_lock do
      raise Payment::Stateful::InvalidTransition, "#{state} payment has a card already" unless pending?

      remember_card(card, decline_code)
      if card.three_ds_available
        transition_to!("authenticating")
      else
        fail_with!(adapter.authentication_failure_code)
      end
    end
  end

  def complete_authentication(otp)
    with_lock do
      raise Payment::Stateful::InvalidTransition, "#{state} payment cannot be authenticated" unless authenticating?

      self.md_status = otp == adapter.otp ? test_card.md_status : AUTHENTICATION_REJECTED
      if md_status != AUTHENTICATED
        fail_with!(adapter.authentication_failure_code)
      elsif hosted?
        settle_with_bank
      else
        transition_to!("authenticated")
      end
    end
  end

  def charge_directly(card)
    with_lock do
      remember_card(card)
      settle_with_bank
    end
  end

  def charge_authenticated
    with_lock do
      raise Payment::Stateful::InvalidTransition, "#{state} payment is not authenticated" unless authenticated?

      settle_with_bank
    end
  end

  def test_card
    # eager_eye:disable-next-line LoopAssociation -- test cards are plain values, not records
    adapter.test_cards.find { |card| card.bin == card_bin && card.last_four == card_last_four }
  end

  private
    def remember_card(card, decline_code = nil)
      update!(card_bin: card.bin, card_last_four: card.last_four, decline_code: decline_code || card.failure)
      record("card_submitted")
    end

    def settle_with_bank
      return fail_with!(decline_code) if decline_code

      paid_at = clock.now
      transition_to!("captured", at: paid_at, captured_at: paid_at, auth_code: format("%06d", SecureRandom.random_number(1_000_000)))
    end

    def fail_with!(code)
      transition_to!("failed", failure_code: code)
    end
end
