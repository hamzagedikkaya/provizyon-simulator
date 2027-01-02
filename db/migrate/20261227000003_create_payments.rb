class CreatePayments < ActiveRecord::Migration[8.1]
  STATES = %w[ pending authenticating authenticated captured failed partially_refunded refunded cancelled ]
  CHARGED_STATES = %w[ captured partially_refunded refunded cancelled ]

  def change
    create_table :payments do |t|
      t.references :merchant, null: false, foreign_key: true, index: false
      t.uuid :correlation_id, null: false, default: -> { "gen_random_uuid()" }
      t.string :flow, null: false
      t.string :state, null: false, default: "pending"
      t.string :token, null: false
      t.string :reference
      t.string :basket_reference
      t.string :currency, null: false, limit: 3
      t.bigint :requested_minor, null: false
      t.bigint :price_minor, null: false
      t.bigint :paid_minor, null: false
      t.bigint :refunded_minor, null: false, default: 0
      t.integer :installments, null: false, default: 1
      t.string :success_url
      t.string :failure_url
      t.string :locale, null: false, default: "tr"
      t.string :card_bin
      t.string :card_last_four
      t.string :decline_code
      t.string :failure_code
      t.integer :md_status
      t.string :auth_code
      t.integer :clock_speed, null: false, default: 1
      t.datetime :clock_real_anchor, null: false
      t.datetime :clock_simulated_anchor, null: false
      t.datetime :captured_at
      t.datetime :expires_at
      t.datetime :shop_ready_at, null: false
      t.datetime :customer_came_at
      t.datetime :customer_returns_at
      t.datetime :customer_returned_at
      t.datetime :customer_sent_at, comment: "Real time. The two columns before follow the simulated clock."
      t.timestamps

      t.index :token, unique: true
      t.index %i[ merchant_id reference ]
      t.index %i[ merchant_id reference ], unique: true, where: "flow = 'iframe'", name: "index_payments_on_unique_merchant_oid"

      t.check_constraint "state IN (#{quoted(STATES)})", name: "payments_state_known"
      t.check_constraint "(state IN (#{quoted(CHARGED_STATES)})) = (captured_at IS NOT NULL)", name: "payments_captured_at_matches_state"
      t.check_constraint "price_minor > 0 AND paid_minor > 0 AND requested_minor > 0", name: "payments_amounts_positive"
      t.check_constraint "refunded_minor BETWEEN 0 AND paid_minor", name: "payments_refund_within_paid"
      t.check_constraint <<~SQL.squish, name: "payments_refund_matches_state"
        CASE state
        WHEN 'partially_refunded' THEN refunded_minor > 0 AND refunded_minor < paid_minor
        WHEN 'refunded' THEN refunded_minor = paid_minor
        WHEN 'cancelled' THEN refunded_minor = paid_minor
        ELSE refunded_minor = 0 END
      SQL
      t.check_constraint "clock_speed > 0", name: "payments_clock_moves_forward"
      t.check_constraint "card_bin ~ '^[0-9]{6}$'", name: "payments_card_bin_only"
      t.check_constraint "card_last_four ~ '^[0-9]{4}$'", name: "payments_card_last_four_only"
    end

    create_table :payment_items do |t|
      t.references :payment, null: false, foreign_key: true, index: false
      t.integer :position, null: false
      t.string :item_reference, null: false
      t.bigint :price_minor, null: false
      t.bigint :paid_minor, null: false
      t.bigint :refunded_minor, null: false, default: 0

      t.index %i[ payment_id position ], unique: true
      t.check_constraint "price_minor > 0 AND paid_minor >= 0", name: "payment_items_amounts_valid"
      t.check_constraint "refunded_minor BETWEEN 0 AND paid_minor", name: "payment_items_refund_within_paid"
    end

    # A shop that sends the id of a payment where the id of an item belongs must not hit an item by chance.
    up_only { execute "ALTER SEQUENCE payment_items_id_seq START WITH 5000001 RESTART" }
  end

  private
    def quoted(values) = values.map { |value| "'#{value}'" }.join(", ")
end
